import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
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
import '../../config/app_spacing.dart';
import '../../config/app_text_styles.dart';
import '../../utils/responsive.dart';
import '../../widgets/aangan/aangan.dart';
import 'group_info_screen.dart';
import 'group_control_panel_screen.dart';
import 'full_screen_media_viewer.dart';

class GroupChatScreen extends StatefulWidget {
  final String groupId;
  final String? groupName;

  const GroupChatScreen({
    super.key,
    required this.groupId,
    this.groupName,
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
  final List<StreamSubscription> _subscriptions = [];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadMessages();
      _loadGroupInfo();
      _subscribeToPermissions();
    });
  }

  void _onScroll() {
    if (_scrollController.hasClients &&
        _scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200) {
      context.read<ChatProvider>().loadMoreMessages();
    }
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  void _subscribeToPermissions() {
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    _subscriptions.clear();
    try {
      final userId = context.read<AuthProvider>().currentUser?.id;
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
      if (authProvider.currentUser == null) return;
      final userId = authProvider.currentUser!.id;
      final results = await Future.wait([
        _groupService.getGroupById(widget.groupId),
        _groupService.isUserGroupAdmin(groupId: widget.groupId, userId: userId),
        _groupService.canUserSendContent(
          groupId: widget.groupId,
          userId: userId,
          contentType: 'messages',
        ),
        _groupService.canUserSendContent(
          groupId: widget.groupId,
          userId: userId,
          contentType: 'video',
        ),
        _groupService.canUserSendContent(
          groupId: widget.groupId,
          userId: userId,
          contentType: 'files',
        ),
        _groupService.canUserSendContent(
          groupId: widget.groupId,
          userId: userId,
          contentType: 'media',
        ),
      ]);
      if (mounted) {
        setState(() {
          _group = results[0] as GroupModel?;
          _isAdmin = results[1] as bool;
          _canSendMessages = results[2] as bool;
          _canSendVideo = results[3] as bool;
          _canSendFiles = results[4] as bool;
          _canSendImages = results[5] as bool;
          _isLoadingPermissions = false;
        });
      }
    } catch (e) {
      debugPrint('GroupChatScreen: Permission loading error: $e');
      if (mounted) {
        setState(() {
          _canSendMessages = true;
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
      if (mounted) _showError('You do not have permission to send messages.');
      return;
    }
    final authProvider = context.read<AuthProvider>();
    final chatProvider = context.read<ChatProvider>();
    final senderId = authProvider.currentUser?.id;
    if (senderId == null) return;
    _messageController.clear();
    final ok = await chatProvider.sendTextMessage(
      groupId: widget.groupId,
      senderId: senderId,
      messageText: text,
      senderName: authProvider.currentUser?.fullName,
    );
    if (!ok && mounted && chatProvider.error != null) {
      _showError(chatProvider.error!);
    }
    if (ok && _scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: 400.ms,
        curve: Curves.easeOutQuart,
      );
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
      backgroundColor: context.clrParchment,
      appBar: AppBar(
        backgroundColor: context.clrParchment,
        foregroundColor: context.clrInk,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 18,
            color: context.clrInk,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'સંદેશ',
              style: AppTextStyles.gujarati(
                AppColors.saffron600,
                size: 9,
              ).copyWith(fontWeight: FontWeight.w700),
            ),
            Text(
              _group?.name ?? widget.groupName ?? 'Group',
              style: AppTextStyles.title(
                context.clrInk,
              ).copyWith(fontWeight: FontWeight.w700, fontSize: 17),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: context.clrBorder),
        ),
        actions: [
          const GamThemeToggle(),
          if (_isAdmin && _group != null)
            IconButton(
              icon: const Icon(
                Icons.tune_rounded,
                color: AppColors.saffron600,
                size: 20,
              ),
              tooltip: 'Control Panel',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => GroupControlPanelScreen(group: _group!),
                ),
              ).then((_) => _loadGroupInfo()),
            ),
          IconButton(
            icon: Icon(
              Icons.info_outline_rounded,
              color: context.clrInk3,
              size: 20,
            ),
            onPressed: () {
              if (_group != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => GroupInfoScreen(group: _group!),
                  ),
                ).then((_) => _loadGroupInfo());
              }
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: Responsive.isDesktop(context) ? 860 : double.infinity,
          ),
          child: Column(
            children: [
              if (!_canSendMessages && !_isLoadingPermissions)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s4,
                    vertical: 6,
                  ),
                  color: context.clrSand50,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.lock_outline_rounded,
                        size: 13,
                        color: context.clrInk4,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Messaging is disabled for this group',
                        style: AppTextStyles.bodySmall(context.clrInk4),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: Consumer<ChatProvider>(
                  builder: (context, chatProvider, _) {
                    if (chatProvider.isLoading &&
                        chatProvider.messages.isEmpty) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      );
                    }
                    if (chatProvider.messages.isEmpty) {
                      return _buildEmptyState();
                    }
                    return ListView.builder(
                      controller: _scrollController,
                      reverse: true,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s4,
                        vertical: AppSpacing.s5,
                      ),
                      itemCount:
                          chatProvider.messages.length +
                          (chatProvider.isLoadingMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == chatProvider.messages.length) {
                          return const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: AppColors.primary,
                                strokeWidth: 2,
                              ),
                            ),
                          );
                        }
                        final message = chatProvider.messages[index];
                        final showSeparator =
                            index == chatProvider.messages.length - 1 ||
                            !_isSameDay(
                              message.createdAt,
                              chatProvider.messages[index + 1].createdAt,
                            );

                        Widget bubble;
                        if (message.type == 'system') {
                          bubble = _SystemMessageBubble(
                            content: message.content ?? '',
                          ).animate().fadeIn(duration: 400.ms);
                        } else {
                          final isMe =
                              message.userId ==
                              context.read<AuthProvider>().currentUser?.id;
                          bubble =
                              _MessageBubble(
                                    message: message,
                                    isMe: isMe,
                                    onLongPress: () =>
                                        _handleMessageLongPress(message, isMe),
                                    onDoubleTapReply: () {
                                      context.read<ChatProvider>().setReplyingTo(message);
                                      _focusNode.requestFocus();
                                    },
                                  )
                                  .animate()
                                  .fadeIn(duration: 300.ms)
                                  .slideY(
                                    begin: 0.06,
                                    end: 0,
                                    curve: Curves.easeOutQuad,
                                  );
                        }

                        if (showSeparator) {
                          return Column(
                            children: [
                              _DateSeparator(date: message.createdAt),
                              bubble,
                            ],
                          );
                        }
                        return bubble;
                      },
                    );
                  },
                ),
              ),
              _buildReplyPreview(),
              Consumer<FileUploadProvider>(
                builder: (context, uploadProvider, _) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (uploadProvider.isUploading)
                        LinearProgressIndicator(
                          value: uploadProvider.uploadProgress > 0
                              ? uploadProvider.uploadProgress
                              : null,
                          backgroundColor: context.clrSand50,
                          color: AppColors.primary,
                          minHeight: 2,
                        ),
                      _buildInputBar(isUploading: uploadProvider.isUploading),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.s6),
              decoration: BoxDecoration(
                color: AppColors.saffron50,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.saffron200),
              ),
              child: const Icon(
                Icons.chat_bubble_outline_rounded,
                size: 48,
                color: AppColors.saffron400,
              ),
            ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),
            const SizedBox(height: AppSpacing.s6),
            Text(
              'No messages yet',
              style: AppTextStyles.headline(context.clrInk),
            ),
            const SizedBox(height: AppSpacing.s2),
            Text(
              'Be the first to start the conversation in ${_group?.name ?? widget.groupName ?? 'this group'}!',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium(context.clrInk3),
            ),
          ],
        ),
      ),
    ).animate().fadeIn();
  }

  Widget _buildReplyPreview() {
    return Consumer<ChatProvider>(
      builder: (context, chatProvider, _) {
        if (chatProvider.replyingToModel == null) {
          return const SizedBox.shrink();
        }
        return Container(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s4,
            AppSpacing.s2,
            AppSpacing.s2,
            AppSpacing.s2,
          ),
          decoration: BoxDecoration(
            color: context.clrPaper,
            border: Border(top: BorderSide(color: context.clrBorder)),
          ),
          child: Row(
            children: [
              Container(
                width: 3,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Replying to ${chatProvider.replyingToModel!.senderName ?? 'User'}',
                      style: AppTextStyles.bodySmall(
                        AppColors.saffron600,
                      ).copyWith(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      chatProvider.replyingToModel!.content ?? 'Attachment',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall(context.clrInk3),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: context.clrInk4,
                ),
                onPressed: () => chatProvider.setReplyingTo(null),
              ),
            ],
          ),
        ).animate().slideY(begin: 1.0, end: 0);
      },
    );
  }

  Widget _buildInputBar({bool isUploading = false}) {
    final blocked = isUploading || !_canSendMessages || _isLoadingPermissions;
    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.s4,
        AppSpacing.s2,
        AppSpacing.s4,
        AppSpacing.s2 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: context.clrPaper,
        border: Border(top: BorderSide(color: context.clrBorder)),
      ),
      child: Row(
        children: [
          if (_canSendImages || _canSendVideo || _canSendFiles)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.s2),
              child: Material(
                color: context.clrSand50,
                borderRadius: AppRadii.chip,
                child: InkWell(
                  borderRadius: AppRadii.chip,
                  onTap: isUploading ? null : _showAttachmentSheet,
                  child: Padding(
                    padding: EdgeInsets.all(8),
                    child: Icon(
                      Icons.add_rounded,
                      size: 20,
                      color: context.clrInk3,
                    ),
                  ),
                ),
              ),
            ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s4,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: context.clrSand50,
                borderRadius: AppRadii.chip,
                border: Border.all(color: context.clrBorder),
              ),
              child: TextField(
                controller: _messageController,
                focusNode: _focusNode,
                enabled: !blocked,
                maxLines: 4,
                minLines: 1,
                style: AppTextStyles.bodyLarge(context.clrInk),
                decoration: InputDecoration(
                  hintText: isUploading
                      ? 'Uploading…'
                      : _isLoadingPermissions
                      ? 'Checking access…'
                      : _canSendMessages
                      ? 'Message community…'
                      : 'Chat disabled',
                  hintStyle: AppTextStyles.bodyMedium(context.clrInk4),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 6),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.s2),
          GestureDetector(
            onTap: blocked ? null : _sendMessage,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: blocked ? context.clrSand100 : AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: isUploading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Icon(
                      Icons.send_rounded,
                      color: blocked ? context.clrInk4 : Colors.white,
                      size: 18,
                    ),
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
        margin: const EdgeInsets.all(AppSpacing.s4),
        padding: const EdgeInsets.all(AppSpacing.s6),
        decoration: BoxDecoration(
          color: context.clrPaper,
          borderRadius: AppRadii.hero,
          border: Border.all(color: context.clrBorder),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 3,
              decoration: BoxDecoration(
                color: context.clrBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: AppSpacing.s6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                if (_canSendImages)
                  _buildAttachOption(
                    Icons.image_rounded,
                    'Gallery',
                    AppColors.saffron700,
                    () {
                      Navigator.pop(context);
                      _pickAndSendMedia(ImageSource.gallery);
                    },
                  ),
                if (_canSendImages)
                  _buildAttachOption(
                    Icons.camera_alt_rounded,
                    'Camera',
                    AppColors.sindoor,
                    () {
                      Navigator.pop(context);
                      _pickAndSendMedia(ImageSource.camera);
                    },
                  ),
                if (_canSendVideo)
                  _buildAttachOption(
                    Icons.videocam_rounded,
                    'Video',
                    AppColors.saffron600,
                    () {
                      Navigator.pop(context);
                      _pickAndSendMedia(ImageSource.gallery, isVideo: true);
                    },
                  ),
                if (_canSendFiles)
                  _buildAttachOption(
                    Icons.insert_drive_file_rounded,
                    'File',
                    AppColors.haldi,
                    () {
                      Navigator.pop(context);
                      _pickAndSendFile();
                    },
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.s4),
          ],
        ),
      ),
    );
  }

  Widget _buildAttachOption(
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.card,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s2),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.s4),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(height: AppSpacing.s2),
            Text(
              label,
              style: AppTextStyles.bodySmall(
                context.clrInk,
              ).copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAndSendMedia(
    ImageSource source, {
    bool isVideo = false,
  }) async {
    final authProvider = context.read<AuthProvider>();
    final chatProvider = context.read<ChatProvider>();
    final fileUploadProvider = context.read<FileUploadProvider>();
    XFile? file = isVideo
        ? await _picker.pickVideo(source: source)
        : await _picker.pickImage(source: source, imageQuality: 70);
    if (file == null) return;
    final bytes = await file.readAsBytes();
    int? width, height;
    if (!isVideo) {
      final codec = await ui.instantiateImageCodec(bytes);
      final frameInfo = await codec.getNextFrame();
      width = frameInfo.image.width;
      height = frameInfo.image.height;
    }
    final String? url;
    if (isVideo) {
      url = await fileUploadProvider.uploadChatVideo(
        userId: authProvider.currentUser!.id,
        fileBytes: bytes,
        fileName: file.name,
      );
    } else {
      url = await fileUploadProvider.uploadChatImage(
        userId: authProvider.currentUser!.id,
        fileBytes: bytes,
        fileName: file.name,
      );
    }
    if (url != null && mounted) {
      final bool ok;
      if (isVideo) {
        ok = await chatProvider.sendFileMessage(
          groupId: widget.groupId,
          senderId: authProvider.currentUser!.id,
          fileUrl: url,
          type: 'video',
          content: 'Video',
          metadata: {'filename': file.name},
          senderName: authProvider.currentUser?.fullName,
        );
      } else {
        ok = await chatProvider.sendImageMessage(
          groupId: widget.groupId,
          senderId: authProvider.currentUser!.id,
          imageUrl: url,
          width: width,
          height: height,
          senderName: authProvider.currentUser?.fullName,
        );
      }
      if (!ok && mounted && chatProvider.error != null) {
        _showError(chatProvider.error!);
      }
    }
  }

  Future<void> _pickAndSendFile() async {
    final authProvider = context.read<AuthProvider>();
    final chatProvider = context.read<ChatProvider>();
    final fileUploadProvider = context.read<FileUploadProvider>();
    // withData: true ensures bytes are available on both mobile and web
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      withData: true,
    );
    if (result != null) {
      final platformFile = result.files.single;
      final bytes = platformFile.bytes;
      if (bytes == null || !mounted) return;
      final url = await fileUploadProvider.uploadChatFile(
        userId: authProvider.currentUser!.id,
        fileBytes: bytes,
        fileName: platformFile.name,
      );
      if (url != null && mounted) {
        final ok = await chatProvider.sendFileMessage(
          groupId: widget.groupId,
          senderId: authProvider.currentUser!.id,
          fileUrl: url,
          type: 'file',
          content: platformFile.name,
          metadata: {'size': platformFile.size},
          senderName: authProvider.currentUser?.fullName,
        );
        if (!ok && mounted && chatProvider.error != null) {
          _showError(chatProvider.error!);
        }
      }
    }
  }

  void _handleMessageLongPress(MessageModel message, bool isMe) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        margin: const EdgeInsets.all(AppSpacing.s4),
        decoration: BoxDecoration(
          color: context.clrPaper,
          borderRadius: AppRadii.hero,
          border: Border.all(color: context.clrBorder),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.s4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: ['👍', '❤️', '😂', '😮', '😢', '🔥']
                    .map(
                      (e) => GestureDetector(
                        onTap: () {
                          context.read<ChatProvider>().addReaction(
                            message.id,
                            context.read<AuthProvider>().currentUser!.id,
                            e,
                          );
                          Navigator.pop(context);
                        },
                        child: Text(e, style: const TextStyle(fontSize: 24)),
                      ),
                    )
                    .toList(),
              ),
            ),
            Divider(height: 1, color: context.clrBorder),
            ListTile(
              leading: Icon(
                Icons.reply_rounded,
                size: 20,
                color: context.clrInk3,
              ),
              title: Text(
                'Reply',
                style: AppTextStyles.bodyLarge(context.clrInk),
              ),
              onTap: () {
                Navigator.pop(context);
                context.read<ChatProvider>().setReplyingTo(message);
                _focusNode.requestFocus();
              },
            ),
            if (isMe)
              ListTile(
                leading: const Icon(
                  Icons.delete_outline_rounded,
                  size: 20,
                  color: AppColors.error,
                ),
                title: Text(
                  'Delete',
                  style: AppTextStyles.bodyLarge(AppColors.error),
                ),
                onTap: () {
                  Navigator.pop(context);
                  context.read<ChatProvider>().deleteMessage(message.id);
                },
              ),
            const SizedBox(height: AppSpacing.s2),
          ],
        ),
      ),
    );
  }
}

// ─── Message Bubble ───────────────────────────────────────────────────────────

class _MessageBubble extends StatelessWidget {
  final MessageModel message;
  final bool isMe;
  final VoidCallback onLongPress;
  final VoidCallback onDoubleTapReply;

  const _MessageBubble({
    required this.message,
    required this.isMe,
    required this.onLongPress,
    required this.onDoubleTapReply,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Core adaptive coloring
    final bubbleBg = isMe
        ? (isDark
              ? AppColors.saffron900.withValues(alpha: 0.35)
              : AppColors.saffron50)
        : context.clrPaper;

    final bubbleBorder = isMe
        ? (isDark
              ? AppColors.saffron700.withValues(alpha: 0.4)
              : AppColors.saffron200)
        : context.clrBorder;

    final textColor = isMe
        ? (isDark ? AppColors.saffron100 : AppColors.saffron900)
        : context.clrInk;

    final textMutedColor = isMe
        ? (isDark ? AppColors.saffron300 : AppColors.saffron700)
        : context.clrInk3;

    final textMutedColor4 = isMe
        ? (isDark ? AppColors.saffron400 : AppColors.saffron600)
        : context.clrInk4;

    final bubbleShadow = isMe
        ? null
        : [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.15 : 0.03),
              blurRadius: 3,
              offset: const Offset(0, 1),
            ),
          ];

    return GestureDetector(
      onLongPress: onLongPress,
      onDoubleTap: onDoubleTapReply,
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.s3),
        child: Column(
          crossAxisAlignment: isMe
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: isMe
                  ? MainAxisAlignment.end
                  : MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (!isMe) ...[
                  GamAvatar(
                    name: message.senderName ?? 'User',
                    size: 28,
                    hue: 30,
                  ),
                  const SizedBox(width: AppSpacing.s2),
                ],
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: bubbleBg,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(16),
                        topRight: const Radius.circular(16),
                        bottomLeft: isMe
                            ? const Radius.circular(16)
                            : const Radius.circular(4),
                        bottomRight: isMe
                            ? const Radius.circular(4)
                            : const Radius.circular(16),
                      ),
                      border: Border.all(color: bubbleBorder),
                      boxShadow: bubbleShadow,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!isMe)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              message.senderName ?? 'User',
                              style: AppTextStyles.bodySmall(
                                AppColors.peacock,
                              ).copyWith(fontWeight: FontWeight.w800),
                            ),
                          ),
                        if (message.replyToMessage != null ||
                            message.replyToMessageId != null)
                          _buildReplyInBubble(
                            context,
                            textColor,
                            textMutedColor,
                          ),
                        if (message.isForwarded)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.forward_rounded,
                                  size: 11,
                                  color: textMutedColor,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  'Forwarded',
                                  style: AppTextStyles.bodySmall(
                                    textMutedColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        _buildContent(
                          context,
                          textColor,
                          textMutedColor,
                          bubbleBorder,
                        ),
                        const SizedBox(height: 5),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              DateFormat('hh:mm a').format(message.createdAt),
                              style: AppTextStyles.bodySmall(
                                textMutedColor4,
                              ).copyWith(fontSize: 10),
                            ),
                            if (isMe) ...[
                              const SizedBox(width: 3),
                              if (message.metadata['isSending'] == true)
                                SizedBox(
                                  width: 10,
                                  height: 10,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 1,
                                    color: textMutedColor4,
                                  ),
                                )
                              else
                                Icon(
                                  Icons.done_all_rounded,
                                  size: 11,
                                  color: textMutedColor4,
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
            if (message.reactions.isNotEmpty) _buildReactions(context),
          ],
        ),
      ),
    );
  }

  Widget _buildReplyInBubble(
    BuildContext context,
    Color textColor,
    Color textMutedColor,
  ) {
    MessageModel? reply = message.replyToMessage;
    if (reply == null && message.replyToMessageId != null) {
      try {
        final chatProvider = Provider.of<ChatProvider>(context, listen: false);
        reply = chatProvider.messages.firstWhere(
          (m) => m.id == message.replyToMessageId,
        );
      } catch (_) {}
    }
    final replyBg = textColor.withValues(alpha: 0.06);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final replyNameColor = isMe
        ? (dark ? AppColors.saffron400 : AppColors.saffron700)
        : AppColors.peacock;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: replyBg,
        borderRadius: BorderRadius.circular(8),
        border: Border(
          left: BorderSide(
            color: isMe ? AppColors.saffron500 : AppColors.peacock,
            width: 3,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            reply?.senderName ?? 'User',
            style: AppTextStyles.bodySmall(
              replyNameColor,
            ).copyWith(fontWeight: FontWeight.w800, fontSize: 11),
          ),
          const SizedBox(height: 2),
          Text(
            reply?.content ?? 'Attachment',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodySmall(
              textMutedColor,
            ).copyWith(fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildReactions(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(
        top: 3,
        left: isMe ? 4 : 36,
        right: isMe ? 12 : 4,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: context.clrPaper,
        borderRadius: AppRadii.chip,
        border: Border.all(color: context.clrBorder),
        boxShadow: AppShadows.level1,
      ),
      child: Wrap(
        spacing: 4,
        children: message.reactions
            .map((e) => Text(e.reaction, style: const TextStyle(fontSize: 13)))
            .toList(),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    Color textColor,
    Color textMutedColor,
    Color bubbleBorder,
  ) {
    if (message.type == 'image' && message.imageUrl != null) {
      final heroTag = 'img_${message.id}';
      final aspectRatio =
          (message.metadata['width'] != null &&
              message.metadata['height'] != null &&
              (message.metadata['height'] as num) != 0)
          ? (message.metadata['width'] as num).toDouble() /
                (message.metadata['height'] as num).toDouble()
          : 1.0;
      return GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => FullScreenMediaViewer(
              url: message.imageUrl!,
              type: 'image',
              heroTag: heroTag,
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: heroTag,
              child: ClipRRect(
                borderRadius: AppRadii.card,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 240,
                    maxHeight: 320,
                  ),
                  child: AspectRatio(
                    aspectRatio: aspectRatio,
                    child: CachedNetworkImage(
                      imageUrl: message.imageUrl!,
                      fit: BoxFit.cover,
                      placeholder: (_, _) => Container(
                        color: context.clrSand100,
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                            strokeWidth: 2,
                          ),
                        ),
                      ),
                      errorWidget: (_, _, _) => Container(
                        color: context.clrSand100,
                        child: Icon(
                          Icons.broken_image_rounded,
                          color: context.clrInk4,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (message.content != null && message.content!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: _buildTextWithLinks(
                  context,
                  message.content!,
                  textColor,
                ),
              ),
          ],
        ),
      );
    }

    if (message.type == 'video' && message.fileUrl != null) {
      return GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => FullScreenMediaViewer(
              url: message.fileUrl!,
              type: 'video',
              fileName: message.content,
            ),
          ),
        ),
        child: ClipRRect(
          borderRadius: AppRadii.card,
          child: Container(
            width: 210,
            height: 120,
            decoration: BoxDecoration(
              color: context.clrInk,
              borderRadius: AppRadii.card,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF1F140A), Color(0xFF3A2412)],
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.3),
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
                Positioned(
                  bottom: 8,
                  left: 10,
                  right: 10,
                  child: Row(
                    children: [
                      const Icon(
                        Icons.videocam_rounded,
                        size: 11,
                        color: Colors.white70,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          message.content ?? 'Video',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 10,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (message.type == 'file' && message.fileUrl != null) {
      final fileName =
          message.content ?? message.metadata['filename'] as String? ?? 'File';
      final ext = fileName.contains('.')
          ? fileName.split('.').last.toLowerCase()
          : '';
      final (fileIcon, fileColor) = _fileTypeInfo(context, ext);
      final sizeBytes = message.metadata['size'];
      final sizeLabel = sizeBytes != null
          ? '${((sizeBytes as num) / 1024).toStringAsFixed(0)} KB'
          : null;
      return GestureDetector(
        onTap: () => launchUrl(
          Uri.parse(message.fileUrl!),
          mode: LaunchMode.externalApplication,
        ),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 220),
          padding: const EdgeInsets.all(AppSpacing.s3),
          decoration: BoxDecoration(
            color: textColor.withValues(alpha: 0.05),
            borderRadius: AppRadii.card,
            border: Border.all(color: bubbleBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: fileColor.withValues(alpha: 0.12),
                  borderRadius: AppRadii.card,
                ),
                child: Icon(fileIcon, color: fileColor, size: 20),
              ),
              const SizedBox(width: AppSpacing.s2),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fileName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall(
                        textColor,
                      ).copyWith(fontWeight: FontWeight.w600),
                    ),
                    if (sizeLabel != null)
                      Text(
                        sizeLabel,
                        style: AppTextStyles.bodySmall(textMutedColor),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.s2),
              Icon(
                Icons.download_rounded,
                size: 16,
                color: isMe ? AppColors.saffron500 : AppColors.peacock,
              ),
            ],
          ),
        ),
      );
    }

    return _buildTextWithLinks(context, message.content ?? '', textColor);
  }

  static (IconData, Color) _fileTypeInfo(BuildContext context, String ext) {
    switch (ext) {
      case 'pdf':
        return (Icons.picture_as_pdf_rounded, AppColors.error);
      case 'doc':
      case 'docx':
        return (Icons.description_rounded, AppColors.saffron600);
      case 'xls':
      case 'xlsx':
        return (Icons.table_chart_rounded, AppColors.mehndi);
      case 'ppt':
      case 'pptx':
        return (Icons.slideshow_rounded, AppColors.haldi);
      case 'zip':
      case 'rar':
      case '7z':
        return (Icons.folder_zip_rounded, AppColors.saffron500);
      case 'mp3':
      case 'wav':
      case 'aac':
      case 'm4a':
        return (Icons.audio_file_rounded, AppColors.saffron700);
      case 'txt':
        return (Icons.text_snippet_rounded, context.clrInk3);
      default:
        return (Icons.insert_drive_file_rounded, context.clrInk4);
    }
  }

  Widget _buildTextWithLinks(
    BuildContext context,
    String text,
    Color textColor,
  ) {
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
                style: AppTextStyles.bodyLarge(
                  isMe ? AppColors.saffron600 : AppColors.peacock,
                ).copyWith(decoration: TextDecoration.underline),
              ),
            ),
          ),
        );
      } else {
        spans.add(
          TextSpan(
            text: '$word$suffix',
            style: AppTextStyles.bodyLarge(textColor),
          ),
        );
      }
    }
    return RichText(text: TextSpan(children: spans));
  }
}

// ─── System Message Bubble ────────────────────────────────────────────────────

class _SystemMessageBubble extends StatelessWidget {
  final String content;
  const _SystemMessageBubble({required this.content});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s4,
            vertical: 5,
          ),
          decoration: BoxDecoration(
            color: context.clrSand50,
            borderRadius: AppRadii.chip,
            border: Border.all(color: context.clrBorder),
          ),
          child: Text(
            content,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall(
              context.clrInk4,
            ).copyWith(fontStyle: FontStyle.italic),
          ),
        ),
      ),
    );
  }
}

// ─── Date Separator ───────────────────────────────────────────────────────────

class _DateSeparator extends StatelessWidget {
  final DateTime date;
  const _DateSeparator({required this.date});

  String get _label {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(date.year, date.month, date.day);
    final diff = today.difference(d).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return DateFormat('MMMM d, yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(child: Divider(color: context.clrBorder)),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: context.clrSand50,
              borderRadius: AppRadii.chip,
              border: Border.all(color: context.clrBorder),
            ),
            child: Text(
              _label,
              style: AppTextStyles.bodySmall(
                context.clrInk4,
              ).copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: Divider(color: context.clrBorder)),
        ],
      ),
    );
  }
}
