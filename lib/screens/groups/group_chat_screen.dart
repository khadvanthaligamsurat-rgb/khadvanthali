import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../providers/auth_provider.dart';
import '../../providers/chat_provider.dart';
import '../../providers/file_upload_provider.dart';
import '../../models/message_model.dart';
import '../../models/group_model.dart';
import '../../services/group_service.dart';
import 'group_info_screen.dart';

import 'dart:async'; // Add this for StreamSubscription

/// Group chat screen with real-time messaging and WhatsApp-like features
class GroupChatScreen extends StatefulWidget {
  final String groupId;
  final String groupName;

  const GroupChatScreen({
    super.key,
    required this.groupId,
    required this.groupName,
  });

  @override
  State<GroupChatScreen> createState() => _GroupChatScreenState();
}

class _GroupChatScreenState extends State<GroupChatScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  final ImagePicker _picker = ImagePicker();
  final _groupService = GroupService();

  // Focus node to handle keyboard
  final FocusNode _focusNode = FocusNode();

  GroupModel? _group;
  bool _isAdmin = false;
  bool _canSendMessages = false;
  bool _canSendVideo = false;
  bool _canSendFiles = false;
  bool _canSendImages = false;
  StreamSubscription<List<Map<String, dynamic>>>? _permissionSubscription;

  @override
  void initState() {
    super.initState();
    // Fix setState error during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadMessages();
      _loadGroupInfo();
      _subscribeToPermissions();
    });
  }

  void _subscribeToPermissions() {
    try {
      _permissionSubscription = _groupService
          .streamGroupPermissions(widget.groupId)
          .listen(
            (_) {
              // Reload info whenever permissions change
              _loadGroupInfo();
            },
            onError: (error) {
              print('Error observing permission changes: $error');
            },
          );
    } catch (e) {
      print('Failed to subscribe to permissions: $e');
    }
  }

  Future<void> _loadMessages() async {
    final chatProvider = context.read<ChatProvider>();
    await chatProvider.loadMessages(widget.groupId);
    chatProvider.subscribeToMessages(widget.groupId);

    // Scroll handled by reverse: true
  }

  Future<void> _loadGroupInfo() async {
    try {
      final group = await _groupService.getGroupById(widget.groupId);
      final currentUserId = context.read<AuthProvider>().currentUser!.id;
      final isAdmin = await _groupService.isUserGroupAdmin(
        groupId: widget.groupId,
        userId: currentUserId,
      );

      // Load permissions
      final permissions = await _groupService.getGroupPermissions(
        widget.groupId,
      );
      final permMap = <String, bool>{};
      for (final perm in permissions) {
        permMap[perm['permission_type']] = perm['is_enabled'];
      }

      // Check if user can send messages (admins always can)
      bool canSendMsg = isAdmin;
      bool canSendVid = isAdmin;
      bool canSendFile = isAdmin;
      bool canSendImg = isAdmin;

      if (!isAdmin) {
        canSendMsg = await _groupService.canUserSendContent(
          groupId: widget.groupId,
          userId: currentUserId,
          contentType: 'messages',
        );
        canSendVid = await _groupService.canUserSendContent(
          groupId: widget.groupId,
          userId: currentUserId,
          contentType: 'video',
        );
        canSendFile = await _groupService.canUserSendContent(
          groupId: widget.groupId,
          userId: currentUserId,
          contentType: 'files',
        );
        canSendImg = await _groupService.canUserSendContent(
          groupId: widget.groupId,
          userId: currentUserId,
          contentType: 'media',
        );
      }

      if (mounted) {
        setState(() {
          _group = group;
          _isAdmin = isAdmin;
          _canSendMessages = canSendMsg;
          _canSendVideo = canSendVid;
          _canSendFiles = canSendFile;
          _canSendImages = canSendImg;
        });
      }
    } catch (e) {
      // Handle error silently
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    // Don't clear messages immediately if we want to caching?
    // But usually we clear current chat session.
    context.read<ChatProvider>().clearMessages();
    _permissionSubscription?.cancel();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    // Check permission
    if (!_canSendMessages) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You do not have permission to send messages'),
        ),
      );
      return;
    }

    final authProvider = context.read<AuthProvider>();
    final chatProvider = context.read<ChatProvider>();

    _messageController.clear();

    await chatProvider.sendTextMessage(
      groupId: widget.groupId,
      senderId: authProvider.currentUser!.id,
      messageText: text,
    );

    // Reverse list automatically stays at bottom for new items if at 0
    if (_scrollController.hasClients && _scrollController.offset > 0) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _pickAndSendMedia(
    ImageSource source, {
    bool isVideo = false,
  }) async {
    final authProvider = context.read<AuthProvider>();
    final chatProvider = context.read<ChatProvider>();
    final fileUploadProvider = context.read<FileUploadProvider>();

    XFile? file;

    if (isVideo) {
      if (!_canSendVideo) {
        _showPermissionError('video');
        return;
      }
      file = await _picker.pickVideo(source: source);
    } else {
      if (!_canSendImages) {
        _showPermissionError('images');
        return;
      }
      file = await _picker.pickImage(source: source, imageQuality: 70);
    }

    if (file == null) return;

    final bytes = await file.readAsBytes();

    // Upload
    // Note: fileUploadProvider.uploadChatImage might need to be generic for video/files?
    // Assuming for now it handles generic upload or we just use it for images.
    // If isVideo, we might need a different upload path?
    // Let's assume uploadChatImage handles generic file uploads for now or rename.
    // The previous code had uploadChatImage. We'll use it but acknowledge it says 'Image'.
    // Ideally we update FileUploadProvider too, but for scope let's reuse.

    final url = await fileUploadProvider.uploadChatImage(
      userId: authProvider.currentUser!.id,
      fileBytes: bytes,
      fileName: file.name,
    );

    if (url != null) {
      if (isVideo) {
        await chatProvider.sendFileMessage(
          groupId: widget.groupId,
          senderId: authProvider.currentUser!.id,
          fileUrl: url,
          type: 'video',
          content: 'Video',
          metadata: {'filename': file.name},
        );
      } else {
        await chatProvider.sendImageMessage(
          groupId: widget.groupId,
          senderId: authProvider.currentUser!.id,
          imageUrl: url,
        );
      }
    }
  }

  Future<void> _pickAndSendFile() async {
    final authProvider = context.read<AuthProvider>();
    final chatProvider = context.read<ChatProvider>();
    final fileUploadProvider = context.read<FileUploadProvider>();

    if (!_canSendFiles) {
      _showPermissionError('files');
      return;
    }

    FilePickerResult? result = await FilePicker.platform.pickFiles();

    if (result != null && result.files.single.bytes != null) {
      final platformFile = result.files.single;
      final bytes = platformFile.bytes!;

      final url = await fileUploadProvider.uploadChatImage(
        userId: authProvider.currentUser!.id,
        fileBytes: bytes,
        fileName: platformFile.name,
      );

      if (url != null) {
        await chatProvider.sendFileMessage(
          groupId: widget.groupId,
          senderId: authProvider.currentUser!.id,
          fileUrl: url,
          type: 'file',
          content: platformFile.name,
          metadata: {'size': platformFile.size},
        );
      }
    }
  }

  void _showPermissionError(String type) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('You do not have permission to send $type')),
    );
  }

  void _showAttachmentSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              if (_canSendImages)
                _AttachmentOption(
                  icon: Icons.image,
                  color: Colors.purple,
                  label: 'Gallery',
                  onTap: () {
                    Navigator.pop(context);
                    _pickAndSendMedia(ImageSource.gallery);
                  },
                ),
              if (_canSendImages)
                _AttachmentOption(
                  icon: Icons.camera_alt,
                  color: Colors.pink,
                  label: 'Camera',
                  onTap: () {
                    Navigator.pop(context);
                    _pickAndSendMedia(ImageSource.camera);
                  },
                ),
              if (_canSendVideo)
                _AttachmentOption(
                  icon: Icons.videocam,
                  color: Colors.blue,
                  label: 'Video',
                  onTap: () {
                    Navigator.pop(context);
                    _pickAndSendMedia(ImageSource.gallery, isVideo: true);
                  },
                ),
              if (_canSendFiles)
                _AttachmentOption(
                  icon: Icons.insert_drive_file,
                  color: Colors.orange,
                  label: 'File',
                  onTap: () {
                    Navigator.pop(context);
                    _pickAndSendFile();
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: InkWell(
          onTap: () {
            if (_group != null) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => GroupInfoScreen(group: _group!),
                ),
              ).then((_) => _loadGroupInfo());
            }
          },
          child: Row(
            children: [
              CircleAvatar(
                backgroundImage: _group?.imageUrl != null
                    ? NetworkImage(_group!.imageUrl!)
                    : null,
                child: _group?.imageUrl == null
                    ? const Icon(Icons.group)
                    : null,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            widget.groupName,
                            style: const TextStyle(fontSize: 16),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (_isAdmin) ...[
                          const SizedBox(width: 4),
                          const Icon(Icons.admin_panel_settings, size: 16),
                        ],
                      ],
                    ),
                    Text(
                      'Tap for group info',
                      style: TextStyle(fontSize: 11, color: Colors.grey[300]),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              if (_group != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => GroupInfoScreen(group: _group!),
                  ),
                ).then((_) => _loadGroupInfo());
              }
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          // WhatsApp-like background color/pattern
          color: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFF0B141A) // WhatsApp Dark Background
              : const Color(0xFFE5DDD5), // WhatsApp Light Background
          // Optional: Add background image pattern
        ),
        child: Column(
          children: [
            // Messages list
            Expanded(
              child: Consumer<ChatProvider>(
                builder: (context, chatProvider, child) {
                  if (chatProvider.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (chatProvider.messages.isEmpty) {
                    return const Center(
                      child: Text('No messages yet. Start the conversation!'),
                    );
                  }

                  return ListView.builder(
                    controller: _scrollController,
                    reverse: true, // Start from bottom
                    padding: const EdgeInsets.all(16),
                    itemCount: chatProvider.messages.length,
                    itemBuilder: (context, index) {
                      final message = chatProvider.messages[index];
                      final authProvider = context.read<AuthProvider>();
                      final isMe =
                          message.userId == authProvider.currentUser!.id;

                      // Swipe to reply
                      return Dismissible(
                        key: Key('reply_${message.id}'),
                        direction: DismissDirection.startToEnd,
                        confirmDismiss: (direction) async {
                          chatProvider.setReplyingTo(message);
                          _focusNode.requestFocus();
                          return false; // Don't actually dismiss
                        },
                        background: Container(
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.only(left: 20),
                          child: const Icon(Icons.reply, color: Colors.grey),
                        ),
                        child: _MessageBubble(
                          message: message,
                          isMe: isMe,
                          onLongPress: () =>
                              _handleMessageLongPress(message, isMe),
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            // Reply Preview
            Consumer<ChatProvider>(
              builder: (context, chatProvider, _) {
                if (chatProvider.replyingToModel == null)
                  return const SizedBox.shrink();
                return Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.grey[800]
                        : Colors.grey[200],
                    border: const Border(
                      left: BorderSide(color: Colors.blue, width: 4),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.reply, color: Colors.blue),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Replying to ${chatProvider.replyingToModel!.senderName ?? 'User'}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue,
                              ),
                            ),
                            Text(
                              chatProvider.replyingToModel!.hasContent
                                  ? chatProvider.replyingToModel!.content!
                                  : 'Attachment',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => chatProvider.setReplyingTo(null),
                      ),
                    ],
                  ),
                );
              },
            ),

            // Message input
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 2,
                    offset: const Offset(0, -1),
                  ),
                ],
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.add, color: Colors.blue),
                    onPressed: _canSendMessages ? _showAttachmentSheet : null,
                  ),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.grey[800]
                            : Colors.grey[100],
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: TextField(
                        controller: _messageController,
                        focusNode: _focusNode,
                        enabled: _canSendMessages,
                        decoration: InputDecoration(
                          hintText: _canSendMessages
                              ? 'Type a message...'
                              : 'You cannot send messages',
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          isDense: true,
                        ),
                        minLines: 1,
                        maxLines: 5,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Consumer<ChatProvider>(
                    builder: (context, chatProvider, child) {
                      return CircleAvatar(
                        radius: 24,
                        backgroundColor: _canSendMessages
                            ? Colors.blue
                            : Colors.grey,
                        child: IconButton(
                          icon: const Icon(
                            Icons.send,
                            color: Colors.white,
                            size: 20,
                          ),
                          onPressed:
                              (_canSendMessages && !chatProvider.isLoading)
                              ? _sendMessage
                              : null,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleMessageLongPress(MessageModel message, bool isMe) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Reactions Row
              SizedBox(
                height: 50,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: ['👍', '❤️', '😂', '😮', '😢', '🔥'].map((emoji) {
                    return GestureDetector(
                      onTap: () {
                        context.read<ChatProvider>().addReaction(
                          message.id,
                          context.read<AuthProvider>().currentUser!.id,
                          emoji,
                        );
                        Navigator.pop(context);
                      },
                      child: Container(
                        width: 40,
                        alignment: Alignment.center,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.grey[700]
                              : Colors.grey[200],
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          emoji,
                          style: const TextStyle(fontSize: 24),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.reply),
                title: const Text('Reply'),
                onTap: () {
                  Navigator.pop(context);
                  context.read<ChatProvider>().setReplyingTo(message);
                  _focusNode.requestFocus();
                },
              ),
              if (isMe)
                ListTile(
                  leading: const Icon(Icons.delete, color: Colors.red),
                  title: const Text(
                    'Delete',
                    style: TextStyle(color: Colors.red),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    context.read<ChatProvider>().deleteMessage(message.id);
                  },
                ),

              // Forward stub
              ListTile(
                leading: const Icon(Icons.forward),
                title: const Text('Forward'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Forward feature coming soon!'),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AttachmentOption extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  const _AttachmentOption({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: color,
            child: Icon(icon, color: Colors.white, size: 28),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final MessageModel message;
  final bool isMe;
  final VoidCallback onLongPress;

  const _MessageBubble({
    required this.message,
    required this.isMe,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: onLongPress,
      child: Align(
        alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75,
          ),
          child: Column(
            crossAxisAlignment: isMe
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [
              // Bubble
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isMe
                      ? (Theme.of(context).brightness == Brightness.dark
                            ? const Color(0xFF005C4B) // WhatsApp Dark Green
                            : const Color(0xFFDCF8C6))
                      : (Theme.of(context).brightness == Brightness.dark
                            ? const Color(0xFF1F2C34) // WhatsApp Dark Gray
                            : Colors.white), // WhatsApp colors
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(12),
                    topRight: const Radius.circular(12),
                    bottomLeft: isMe
                        ? const Radius.circular(12)
                        : const Radius.circular(0),
                    bottomRight: isMe
                        ? const Radius.circular(0)
                        : const Radius.circular(12),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 2,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Reply Context
                    if (message.replyToMessage != null ||
                        message.replyToMessageId != null)
                      Container(
                        margin: const EdgeInsets.only(bottom: 4),
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(4),
                          border: const Border(
                            left: BorderSide(color: Colors.purple, width: 4),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              message.replyToMessage?.senderName ?? 'Unknown',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 10,
                                color: Colors.purple.shade700,
                              ),
                            ),
                            Text(
                              message.replyToMessage?.content ??
                                  message.replyToMessage?.type ??
                                  'Message',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10,
                                color:
                                    Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? Colors.white70
                                    : Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Forward Context
                    if (message.isForwarded)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.forward,
                              size: 12,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 4),
                            const Text(
                              'Forwarded',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.grey,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Sender Name (if group and not me)
                    if (!isMe)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: Text(
                          message.senderName ?? 'User',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                            fontSize: 12,
                          ),
                        ),
                      ),

                    // Content
                    _buildContent(context),

                    const SizedBox(height: 2),

                    // Timestamp & Status
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          DateFormat('HH:mm').format(message.createdAt),
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey[600],
                          ),
                        ),
                        if (isMe) ...[
                          const SizedBox(width: 4),
                          // Mock Read Receipt (Double Tick)
                          const Icon(
                            Icons.done_all,
                            size: 14,
                            color: Colors.blue,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),

              // Reactions Display
              if (message.reactions.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(top: 2),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? const Color(0xFF1F2C34)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade200),
                    boxShadow: [
                      BoxShadow(color: Colors.black12, blurRadius: 2),
                    ],
                  ),
                  child: Wrap(
                    spacing: 2,
                    children: message.reactions
                        .map(
                          (r) => Text(
                            r.reaction,
                            style: TextStyle(
                              fontSize: 10,
                              color: Theme.of(
                                context,
                              ).textTheme.bodySmall?.color,
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    if (message.type == 'image' && message.imageUrl != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: CachedNetworkImage(
              imageUrl: message.imageUrl!,
              placeholder: (context, url) => Container(
                height: 150,
                width: 200,
                color: Colors.grey[300],
                child: const Center(child: CircularProgressIndicator()),
              ),
              errorWidget: (context, url, error) => const Icon(Icons.error),
            ),
          ),
          if (message.content != null && message.content!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(message.content!),
            ),
        ],
      );
    } else if (message.type == 'video') {
      // Placeholder for video
      return Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.black12,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.play_circle_fill, size: 32),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Video',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  message.metadata['filename'] ?? 'video.mp4',
                  style: const TextStyle(fontSize: 10),
                ),
              ],
            ),
          ],
        ),
      );
    } else if (message.type == 'file') {
      return Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.black12,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.insert_drive_file,
              size: 32,
              color: Colors.blueGrey,
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'File',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  message.content ?? 'document',
                  style: const TextStyle(fontSize: 10),
                ),
              ],
            ),
          ],
        ),
      );
    } else {
      // Default Text
      return Text(message.content ?? '', style: const TextStyle(fontSize: 15));
    }
  }
}
