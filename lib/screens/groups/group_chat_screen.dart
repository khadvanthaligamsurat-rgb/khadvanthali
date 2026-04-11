import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:async';
import 'dart:ui' as ui;

import '../../providers/auth_provider.dart';
import '../../providers/chat_provider.dart';
import '../../providers/file_upload_provider.dart';
import '../../models/message_model.dart';
import '../../models/group_model.dart';
import '../../services/group_service.dart';
import '../../config/app_colors.dart';
import '../../widgets/custom/app_loading.dart';
import 'group_info_screen.dart';
import 'full_screen_media_viewer.dart';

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
  final FocusNode _focusNode = FocusNode();

  GroupModel? _group;
  bool _isAdmin = false;
  bool _canSendMessages = false;
  bool _canSendVideo = false;
  bool _canSendFiles = false;
  bool _canSendImages = false;
  bool _isLoadingPermissions = true;
  String _permissionStatus = 'Checking...';
  final List<StreamSubscription> _subscriptions = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadMessages();
      _loadGroupInfo();
      _subscribeToPermissions();
    });
  }

  void _subscribeToPermissions() {
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    _subscriptions.clear();

    try {
      final authProvider = context.read<AuthProvider>();
      final userId = authProvider.currentUser?.id;

      _subscriptions.add(
        _groupService
            .streamGroupPermissions(widget.groupId)
            .listen(
              (_) => _loadGroupInfo(),
              onError: (e) => debugPrint('Permission error: $e'),
            ),
      );

      if (userId != null) {
        _subscriptions.add(
          _groupService
              .streamMemberRole(groupId: widget.groupId, userId: userId)
              .listen(
                (_) => _loadGroupInfo(),
                onError: (e) => debugPrint('Role error: $e'),
              ),
        );
      }
    } catch (e) {
      debugPrint('Failed to subscribe: $e');
    }
  }

  Future<void> _loadMessages() async {
    final chatProvider = context.read<ChatProvider>();
    await chatProvider.loadMessages(widget.groupId);
    chatProvider.subscribeToMessages(widget.groupId);
  }

  Future<void> _loadGroupInfo() async {
    try {
      if (mounted) setState(() => _isLoadingPermissions = true);
      
      final authProvider = context.read<AuthProvider>();
      if (authProvider.currentUser == null) {
        debugPrint('GroupChatScreen: No current user found');
        return;
      }

      final userId = authProvider.currentUser!.id;
      final userRole = authProvider.currentUser!.role.value;
      debugPrint('GroupChatScreen: Fetching permissions for group ${widget.groupId}, user $userId ($userRole)');

      // Fetch group details and permissions in parallel
      final results = await Future.wait([
        _groupService.getGroupById(widget.groupId),
        _groupService.isUserGroupAdmin(groupId: widget.groupId, userId: userId),
        _groupService.canUserSendContent(groupId: widget.groupId, userId: userId, contentType: 'messages'),
        _groupService.canUserSendContent(groupId: widget.groupId, userId: userId, contentType: 'video'),
        _groupService.canUserSendContent(groupId: widget.groupId, userId: userId, contentType: 'files'),
        _groupService.canUserSendContent(groupId: widget.groupId, userId: userId, contentType: 'media'),
      ]);

      final GroupModel? group = results[0] as GroupModel?;
      final bool isAdmin = results[1] as bool;
      final bool canSendMsg = results[2] as bool;
      final bool canSendVid = results[3] as bool;
      final bool canSendFile = results[4] as bool;
      final bool canSendImg = results[5] as bool;

      debugPrint('GroupChatScreen: Results -> Msg:$canSendMsg, Vid:$canSendVid, File:$canSendFile, Img:$canSendImg, Admin:$isAdmin');

      if (mounted) {
        setState(() {
          _group = group;
          _isAdmin = isAdmin;
          _canSendMessages = canSendMsg;
          _canSendVideo = canSendVid;
          _canSendFiles = canSendFile;
          _canSendImages = canSendImg;
          _permissionStatus = isAdmin ? 'Admin' : (canSendMsg ? 'Common Member' : 'Restricted');
          _isLoadingPermissions = false;
        });
      }
    } catch (e, stack) {
      debugPrint('GroupChatScreen: Permission loading error: $e');
      debugPrint('Stack trace: $stack');
      if (mounted) {
        setState(() {
          _permissionStatus = 'Error verified';
          _canSendMessages = true; // Fail-safe
          _isLoadingPermissions = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    if (!_canSendMessages) {
      if (mounted) _showError('Permission denied: You cannot send messages.');
      return;
    }

    final authProvider = context.read<AuthProvider>();
    final chatProvider = context.read<ChatProvider>();

    final senderId = authProvider.currentUser?.id;
    if (senderId == null) return;

    _messageController.clear();
    await chatProvider.sendTextMessage(
      groupId: widget.groupId,
      senderId: senderId,
      messageText: text,
    );

    if (_scrollController.hasClients) {
      _scrollController.animateTo(0, duration: 400.ms, curve: Curves.easeOutQuart);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
          color: AppColors.textPrimary,
        ),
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
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
            child: Row(
              children: [
                Hero(
                  tag: 'group_avatar_${widget.groupId}',
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.primary.withAlpha(40), width: 1.5),
                    ),
                    child: CircleAvatar(
                      backgroundColor: AppColors.primary.withAlpha(20),
                      radius: 20,
                      child: Text(
                        widget.groupName.substring(0, 1).toUpperCase(),
                        style: GoogleFonts.outfit(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.groupName,
                        style: GoogleFonts.outfit(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        _isAdmin ? 'Group Admin • Tap for info' : 'Group Member • Tap for info',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline_rounded, color: AppColors.textPrimary),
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
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Consumer<ChatProvider>(
              builder: (context, chatProvider, child) {
                if (chatProvider.isLoading && chatProvider.messages.isEmpty) {
                  return Center(child: AppLoading.circular());
                }

                if (chatProvider.messages.isEmpty) {
                  return _buildEmptyState();
                }

                return ListView.builder(
                  controller: _scrollController,
                  reverse: true,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                  itemCount: chatProvider.messages.length,
                  itemBuilder: (context, index) {
                    final message = chatProvider.messages[index];
                    final isMe = message.userId == context.read<AuthProvider>().currentUser?.id;

                    return _MessageBubble(
                      message: message,
                      isMe: isMe,
                      onLongPress: () => _handleMessageLongPress(message, isMe),
                    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0, curve: Curves.easeOutQuad);
                  },
                );
              },
            ),
          ),
          _buildReplyPreview(),
          _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha(15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.chat_bubble_outline_rounded,
              size: 64,
              color: AppColors.primary.withAlpha(80),
            ),
          ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),
          const SizedBox(height: 24),
          Text(
            'No messages yet',
            style: GoogleFonts.outfit(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48),
            child: Text(
              'Be the first one to start the conversation in ${widget.groupName}!',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn();
  }

  Widget _buildReplyPreview() {
    return Consumer<ChatProvider>(
      builder: (context, chatProvider, _) {
        if (chatProvider.replyingToModel == null) return const SizedBox.shrink();
        return Container(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(
              top: BorderSide(color: AppColors.border.withAlpha(50)),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Replying to ${chatProvider.replyingToModel!.senderName ?? 'User'}',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: AppColors.primary,
                      ),
                    ),
                    Text(
                      chatProvider.replyingToModel!.content ?? 'Attachment',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded, size: 20, color: AppColors.textMuted),
                onPressed: () => chatProvider.setReplyingTo(null),
              ),
            ],
          ),
        ).animate().slideY(begin: 1.0, end: 0);
      },
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: EdgeInsets.fromLTRB(16, 8, 16, 8 + MediaQuery.of(context).padding.bottom),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(5),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(20),
            ),
            child: IconButton(
              icon: const Icon(Icons.add_rounded, color: AppColors.primary),
              onPressed: (_canSendImages || _canSendVideo || _canSendFiles) ? _showAttachmentSheet : null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.border.withAlpha(40)),
              ),
              child: TextField(
                controller: _messageController,
                focusNode: _focusNode,
                enabled: _canSendMessages && !_isLoadingPermissions,
                maxLines: 4,
                minLines: 1,
                style: GoogleFonts.plusJakartaSans(fontSize: 15),
                decoration: InputDecoration(
                  hintText: _isLoadingPermissions 
                      ? 'Checking access...' 
                      : (_canSendMessages ? 'Message community...' : 'Chat disabled'),
                  hintStyle: GoogleFonts.plusJakartaSans(color: AppColors.textMuted, fontSize: 14),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: _canSendMessages ? _sendMessage : null,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _canSendMessages ? AppColors.primary : AppColors.textMuted.withAlpha(50),
                shape: BoxShape.circle,
                boxShadow: [
                  if (_canSendMessages)
                    BoxShadow(
                      color: AppColors.primary.withAlpha(80),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                ],
              ),
              child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  void _showAttachmentSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border.withAlpha(100),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                if (_canSendImages)
                  _buildAttachOption(Icons.image_rounded, 'Gallery', Colors.purple, () {
                    Navigator.pop(context);
                    _pickAndSendMedia(ImageSource.gallery);
                  }),
                if (_canSendImages)
                  _buildAttachOption(Icons.camera_alt_rounded, 'Camera', Colors.pink, () {
                    Navigator.pop(context);
                    _pickAndSendMedia(ImageSource.camera);
                  }),
                if (_canSendVideo)
                  _buildAttachOption(Icons.videocam_rounded, 'Video', Colors.blue, () {
                    Navigator.pop(context);
                    _pickAndSendMedia(ImageSource.gallery, isVideo: true);
                  }),
                if (_canSendFiles)
                  _buildAttachOption(Icons.insert_drive_file_rounded, 'File', Colors.orange, () {
                    Navigator.pop(context);
                    _pickAndSendFile();
                  }),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildAttachOption(IconData icon, String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withAlpha(20),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }

  Future<void> _pickAndSendMedia(ImageSource source, {bool isVideo = false}) async {
    final authProvider = context.read<AuthProvider>();
    final chatProvider = context.read<ChatProvider>();
    final fileUploadProvider = context.read<FileUploadProvider>();

    XFile? file = isVideo ? await _picker.pickVideo(source: source) : await _picker.pickImage(source: source, imageQuality: 70);
    if (file == null) return;

    final bytes = await file.readAsBytes();
    int? width, height;

    if (!isVideo) {
      final codec = await ui.instantiateImageCodec(bytes);
      final frameInfo = await codec.getNextFrame();
      width = frameInfo.image.width;
      height = frameInfo.image.height;
    }

    final url = await fileUploadProvider.uploadChatImage(
      userId: authProvider.currentUser!.id,
      fileBytes: bytes,
      fileName: file.name,
    );
    if (url != null && mounted) {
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
          width: width,
          height: height,
        );
      }
    }
  }

  Future<void> _pickAndSendFile() async {
    final authProvider = context.read<AuthProvider>();
    final chatProvider = context.read<ChatProvider>();
    final fileUploadProvider = context.read<FileUploadProvider>();
    FilePickerResult? result = await FilePicker.platform.pickFiles();
    if (result != null && result.files.single.bytes != null) {
      final platformFile = result.files.single;
      final url = await fileUploadProvider.uploadChatImage(
        userId: authProvider.currentUser!.id,
        fileBytes: platformFile.bytes!,
        fileName: platformFile.name,
      );
      if (url != null && mounted) {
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

  void _handleMessageLongPress(MessageModel message, bool isMe) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: ['👍', '❤️', '😂', '😮', '😢', '🔥']
                    .map((e) => GestureDetector(
                          onTap: () {
                            context.read<ChatProvider>().addReaction(
                                  message.id,
                                  context.read<AuthProvider>().currentUser!.id,
                                  e,
                                );
                            Navigator.pop(context);
                          },
                          child: Text(e, style: const TextStyle(fontSize: 24)),
                        ))
                    .toList(),
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.reply_rounded),
              title: const Text('Reply'),
              onTap: () {
                Navigator.pop(context);
                context.read<ChatProvider>().setReplyingTo(message);
                _focusNode.requestFocus();
              },
            ),
            if (isMe)
              ListTile(
                leading: const Icon(Icons.delete_outline_rounded, color: Colors.red),
                title: const Text('Delete', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  context.read<ChatProvider>().deleteMessage(message.id);
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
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
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (!isMe) ...[
                  Hero(
                    tag: 'sender_avatar_${message.id}',
                    child: CircleAvatar(
                      radius: 16,
                      backgroundColor: AppColors.primary.withAlpha(25),
                      child: Text(
                        message.senderName?.substring(0, 1).toUpperCase() ?? '?',
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isMe ? AppColors.primary : Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(20),
                        topRight: const Radius.circular(20),
                        bottomLeft: isMe ? const Radius.circular(20) : const Radius.circular(4),
                        bottomRight: isMe ? const Radius.circular(4) : const Radius.circular(20),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(10),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                      border: isMe ? null : Border.all(color: AppColors.border.withAlpha(30)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!isMe)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Text(
                              message.senderName ?? 'User',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        if (message.replyToMessage != null || message.replyToMessageId != null) _buildReplyInBubble(context),
                        if (message.isForwarded)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.forward_rounded, size: 12, color: Colors.grey),
                                const SizedBox(width: 4),
                                Text(
                                  'Forwarded',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 10,
                                    color: Colors.grey,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        _buildContent(context),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              DateFormat('hh:mm a').format(message.createdAt),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 9,
                                color: isMe ? Colors.white.withAlpha(180) : AppColors.textMuted,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            if (isMe) ...[
                              const SizedBox(width: 4),
                              Icon(
                                Icons.done_all_rounded,
                                size: 12,
                                color: Colors.white.withAlpha(180),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (message.reactions.isNotEmpty) _buildReactions(),
          ],
        ),
      ),
    );
  }

  Widget _buildReplyInBubble(BuildContext context) {
    final reply = message.replyToMessage;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: (isMe ? Colors.black : AppColors.primary).withAlpha(15),
        borderRadius: BorderRadius.circular(12),
        border: Border(
          left: BorderSide(
            color: isMe ? Colors.white.withAlpha(100) : AppColors.primary,
            width: 4,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            reply?.senderName ?? 'User',
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.bold,
              fontSize: 11,
              color: isMe ? Colors.white : AppColors.primary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            reply?.content ?? 'Attachment',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              color: isMe ? Colors.white.withAlpha(180) : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReactions() {
    return Container(
      margin: const EdgeInsets.only(top: 4, left: 40, right: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(15),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: AppColors.border.withAlpha(25)),
      ),
      child: Wrap(
        spacing: 6,
        children: message.reactions.map((e) => Text(e.reaction, style: const TextStyle(fontSize: 14))).toList(),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    if (message.type == 'image' && message.imageUrl != null) {
      return GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => FullScreenMediaViewer(url: message.imageUrl!, type: 'image'),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: message.imageUrl!,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(20),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 300,
                      maxHeight: 400,
                    ),
                    child: AspectRatio(
                      aspectRatio: (message.metadata['width'] != null && message.metadata['height'] != null && message.metadata['height'] != 0)
                          ? (message.metadata['width'] as num).toDouble() / (message.metadata['height'] as num).toDouble()
                          : 1.0,
                      child: CachedNetworkImage(
                        imageUrl: message.imageUrl!,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: AppColors.background,
                          child: Center(child: AppLoading.circular()),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: AppColors.background,
                          child: const Icon(
                            Icons.broken_image_rounded,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (message.content != null && message.content!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 10, left: 2, right: 2),
                child: _buildTextWithLinks(context, message.content!),
              ),
          ],
        ),
      );
    } else if (message.type == 'video' || message.type == 'file') {
      final isVideo = message.type == 'video';
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isMe ? Colors.white.withAlpha(30) : AppColors.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isMe ? Colors.white.withAlpha(50) : AppColors.border.withAlpha(50),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isMe ? Colors.white : AppColors.primary.withAlpha(20),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isVideo ? Icons.play_arrow_rounded : Icons.insert_drive_file_rounded,
                color: isMe ? AppColors.primary : AppColors.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message.content ?? (isVideo ? 'Video' : 'File'),
                    style: GoogleFonts.plusJakartaSans(
                      color: isMe ? Colors.white : AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (message.metadata['size'] != null)
                    Text(
                      '${((message.metadata['size'] as int) / 1024 / 1024).toStringAsFixed(1)} MB',
                      style: GoogleFonts.plusJakartaSans(
                        color: isMe ? Colors.white.withAlpha(180) : AppColors.textMuted,
                        fontSize: 11,
                      ),
                    ),
                ],
              ),
            ),
            if (message.fileUrl != null)
              IconButton(
                icon: Icon(
                  Icons.arrow_circle_down_rounded,
                  size: 24,
                  color: isMe ? Colors.white : AppColors.primary,
                ),
                onPressed: () => launchUrl(
                  Uri.parse(message.fileUrl!),
                  mode: LaunchMode.externalApplication,
                ),
              ),
          ],
        ),
      );
    }
    return _buildTextWithLinks(context, message.content ?? '');
  }

  Widget _buildTextWithLinks(BuildContext context, String text) {
    if (text.isEmpty) return const SizedBox.shrink();
    final words = text.split(' ');
    final spans = <InlineSpan>[];

    for (var i = 0; i < words.length; i++) {
      final word = words[i];
      final suffix = i == words.length - 1 ? '' : ' ';
      if (word.startsWith('http://') || word.startsWith('https://')) {
        spans.add(
          WidgetSpan(
            child: GestureDetector(
              onTap: () => launchUrl(
                Uri.parse(word),
                mode: LaunchMode.externalApplication,
              ),
              child: Text(
                '$word$suffix',
                style: GoogleFonts.plusJakartaSans(
                  color: isMe ? Colors.lightBlueAccent : Colors.blue,
                  decoration: TextDecoration.underline,
                  fontSize: 15,
                ),
              ),
            ),
          ),
        );
      } else {
        spans.add(TextSpan(
          text: '$word$suffix',
          style: GoogleFonts.plusJakartaSans(
            color: isMe ? Colors.white : AppColors.textPrimary,
            fontSize: 15,
            height: 1.4,
          ),
        ));
      }
    }

    return RichText(text: TextSpan(children: spans));
  }
}
