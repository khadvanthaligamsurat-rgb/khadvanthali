import 'package:flutter/widgets.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/message_model.dart';
import '../services/message_service.dart';

/// Chat and messaging provider with real-time updates
class ChatProvider with ChangeNotifier, WidgetsBindingObserver {
  final MessageService _messageService = MessageService();

  List<MessageModel> _messages = [];
  String? _currentGroupId;
  RealtimeChannel? _subscription;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _error;

  // State for replying
  MessageModel? _replyingToModel;

  ChatProvider() {
    WidgetsBinding.instance.addObserver(this);
  }

  /// Reconnect realtime subscription when app comes back to foreground
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _currentGroupId != null) {
      subscribeToMessages(_currentGroupId!);
    }
  }

  List<MessageModel> get messages => _messages;
  String? get currentGroupId => _currentGroupId;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get error => _error;
  MessageModel? get replyingToModel => _replyingToModel;

  /// Set the message we are replying to
  void setReplyingTo(MessageModel? message) {
    _replyingToModel = message;
    notifyListeners();
  }

  /// Load messages for a group
  Future<void> loadMessages(String groupId, {int limit = 50}) async {
    _isLoading = true;
    _error = null;
    _currentGroupId = groupId;
    notifyListeners();

    try {
      _messages = await _messageService.getGroupMessages(
        groupId: groupId,
        limit: limit,
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load more messages (pagination)
  Future<void> loadMoreMessages({int limit = 50}) async {
    if (_currentGroupId == null || _messages.isEmpty || _isLoadingMore) return;

    _isLoadingMore = true;
    notifyListeners();

    try {
      // Get oldest message timestamp
      final oldestMessage = _messages.last;

      final olderMessages = await _messageService.getGroupMessages(
        groupId: _currentGroupId!,
        limit: limit,
        before: oldestMessage.createdAt,
      );

      // Add to end (since list is Newest -> Oldest)
      _messages.addAll(olderMessages);

      _isLoadingMore = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  /// Send text message
  Future<bool> sendTextMessage({
    required String groupId,
    required String senderId,
    required String messageText,
    String? senderName,
  }) async {
    _error = null;
    final tempId = 'temp_${DateTime.now().millisecondsSinceEpoch}';
    final tempMessage = MessageModel(
      id: tempId,
      groupId: groupId,
      userId: senderId,
      content: messageText,
      createdAt: DateTime.now(),
      type: 'text',
      replyToMessageId: _replyingToModel?.id,
      replyToMessage: _replyingToModel,
      metadata: {'isSending': true},
      senderName: senderName ?? 'You',
    );

    // Insert optimistic message
    _messages.insert(0, tempMessage);
    notifyListeners();

    try {
      await _messageService.sendTextMessage(
        groupId: groupId,
        senderId: senderId,
        messageText: messageText,
        replyToMessageId: _replyingToModel?.id,
      );

      // Clear reply state
      setReplyingTo(null);

      // Remove after 3 seconds if not already removed by real-time subscription
      Future.delayed(const Duration(seconds: 3), () {
        if (_messages.any((m) => m.id == tempId)) {
          _messages.removeWhere((m) => m.id == tempId);
          notifyListeners();
        }
      });

      return true;
    } catch (e) {
      _messages.removeWhere((m) => m.id == tempId);
      final msg = e.toString();
      _error = msg.contains('permission_denied')
          ? 'You do not have permission to send messages in this group.'
          : msg;
      notifyListeners();
      return false;
    }
  }

  /// Send image message
  Future<bool> sendImageMessage({
    required String groupId,
    required String senderId,
    required String imageUrl,
    String? caption,
    int? width,
    int? height,
    String? senderName,
  }) async {
    _error = null;
    final tempId = 'temp_${DateTime.now().millisecondsSinceEpoch}';
    final tempMessage = MessageModel(
      id: tempId,
      groupId: groupId,
      userId: senderId,
      imageUrl: imageUrl,
      content: caption ?? 'Image',
      createdAt: DateTime.now(),
      type: 'image',
      replyToMessageId: _replyingToModel?.id,
      replyToMessage: _replyingToModel,
      metadata: {
        'isSending': true,
        if (width != null) 'width': width,
        if (height != null) 'height': height,
      },
      senderName: senderName ?? 'You',
    );

    // Insert optimistic message
    _messages.insert(0, tempMessage);
    notifyListeners();

    try {
      final metadata = <String, dynamic>{};
      if (width != null) metadata['width'] = width;
      if (height != null) metadata['height'] = height;

      await _messageService.sendImageMessage(
        groupId: groupId,
        senderId: senderId,
        imageUrl: imageUrl,
        caption: caption,
        replyToMessageId: _replyingToModel?.id,
        metadata: metadata,
      );

      setReplyingTo(null);

      // Remove after 3 seconds if not already removed by real-time subscription
      Future.delayed(const Duration(seconds: 3), () {
        if (_messages.any((m) => m.id == tempId)) {
          _messages.removeWhere((m) => m.id == tempId);
          notifyListeners();
        }
      });

      return true;
    } catch (e) {
      _messages.removeWhere((m) => m.id == tempId);
      final msg = e.toString();
      _error = msg.contains('permission_denied')
          ? 'You do not have permission to send images in this group.'
          : msg;
      notifyListeners();
      return false;
    }
  }

  /// Send file/other media message
  Future<bool> sendFileMessage({
    required String groupId,
    required String senderId,
    required String fileUrl,
    required String type,
    String? content,
    Map<String, dynamic> metadata = const {},
    String? senderName,
  }) async {
    _error = null;
    final tempId = 'temp_${DateTime.now().millisecondsSinceEpoch}';
    final tempMessage = MessageModel(
      id: tempId,
      groupId: groupId,
      userId: senderId,
      fileUrl: fileUrl,
      content: content ?? 'Attachment',
      createdAt: DateTime.now(),
      type: type,
      replyToMessageId: _replyingToModel?.id,
      replyToMessage: _replyingToModel,
      metadata: {
        ...metadata,
        'isSending': true,
      },
      senderName: senderName ?? 'You',
    );

    // Insert optimistic message
    _messages.insert(0, tempMessage);
    notifyListeners();

    try {
      await _messageService.sendFileMessage(
        groupId: groupId,
        senderId: senderId,
        fileUrl: fileUrl,
        type: type,
        content: content,
        metadata: metadata,
        replyToMessageId: _replyingToModel?.id,
      );

      setReplyingTo(null);

      // Remove after 3 seconds if not already removed by real-time subscription
      Future.delayed(const Duration(seconds: 3), () {
        if (_messages.any((m) => m.id == tempId)) {
          _messages.removeWhere((m) => m.id == tempId);
          notifyListeners();
        }
      });

      return true;
    } catch (e) {
      _messages.removeWhere((m) => m.id == tempId);
      final msg = e.toString();
      _error = msg.contains('permission_denied')
          ? 'You do not have permission to send this content in this group.'
          : msg;
      notifyListeners();
      return false;
    }
  }

  /// Delete message
  Future<bool> deleteMessage(String messageId) async {
    _error = null;
    try {
      await _messageService.deleteMessage(messageId);
      // Removed via realtime
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Add Reaction
  Future<void> addReaction(
    String messageId,
    String userId,
    String reaction,
  ) async {
    try {
      await _messageService.addReaction(
        messageId: messageId,
        userId: userId,
        reaction: reaction,
      );
    } catch (e) {
      // Error handled by UI if needed
    }
  }

  /// Remove Reaction
  Future<void> removeReaction(
    String messageId,
    String userId,
    String reaction,
  ) async {
    try {
      await _messageService.removeReaction(
        messageId: messageId,
        userId: userId,
        reaction: reaction,
      );
    } catch (e) {
      // Error handled by UI if needed
    }
  }

  /// Subscribe to real-time messages
  void subscribeToMessages(String groupId) {
    if (_subscription != null) {
      unsubscribeFromMessages();
    }

    _subscription = _messageService.subscribeToGroupMessages(
      groupId: groupId,
      onMessageReceived: (message) {
        final index = _messages.indexWhere((m) => m.id == message.id);
        if (index != -1) {
          _messages[index] = message;
        } else {
          // Remove corresponding temporary optimistic message if present
          final tempIndex = _messages.indexWhere((m) =>
              m.id.startsWith('temp_') &&
              m.userId == message.userId &&
              (m.content == message.content ||
                  m.imageUrl == message.imageUrl ||
                  m.fileUrl == message.fileUrl));
          if (tempIndex != -1) {
            _messages.removeAt(tempIndex);
          }
          _messages.insert(0, message);
        }
        notifyListeners();
      },
      onMessageDeleted: (messageId) {
        _messages.removeWhere((m) => m.id == messageId);
        notifyListeners();
      },
      onReactionChange: (payload) {
        final messageId = payload['message_id'] as String?;
        if (messageId != null) {
          _reloadMessage(messageId);
        }
      },
    );
  }

  /// Reloads a single message to get updated reactions/status
  Future<void> _reloadMessage(String messageId) async {
    final updated = await _messageService.getMessageById(messageId);
    if (updated == null) return;
    final idx = _messages.indexWhere((m) => m.id == messageId);
    if (idx != -1) {
      _messages[idx] = updated;
      notifyListeners();
    }
  }

  /// Unsubscribe from real-time messages
  void unsubscribeFromMessages() {
    if (_subscription != null) {
      _messageService.unsubscribe(_subscription!);
      _subscription = null;
    }
  }

  /// Clear messages and unsubscribe
  void clearMessages() {
    unsubscribeFromMessages();
    _messages = [];
    _currentGroupId = null;
    _replyingToModel = null;
    notifyListeners();
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unsubscribeFromMessages();
    super.dispose();
  }
}
