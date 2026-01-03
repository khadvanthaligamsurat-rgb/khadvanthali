import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/message_model.dart';
import '../services/message_service.dart';

/// Chat and messaging provider with real-time updates
class ChatProvider with ChangeNotifier {
  final MessageService _messageService = MessageService();

  List<MessageModel> _messages = [];
  String? _currentGroupId;
  RealtimeChannel? _subscription;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _error;

  List<MessageModel> get messages => _messages;
  String? get currentGroupId => _currentGroupId;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get error => _error;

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

      // Reverse to show newest at bottom
      _messages = _messages.reversed.toList();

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
      final oldestMessage = _messages.first;

      final olderMessages = await _messageService.getGroupMessages(
        groupId: _currentGroupId!,
        limit: limit,
        before: oldestMessage.createdAt,
      );

      // Add to beginning
      _messages.insertAll(0, olderMessages.reversed);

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
  }) async {
    _error = null;
    try {
      await _messageService.sendTextMessage(
        groupId: groupId,
        senderId: senderId,
        messageText: messageText,
      );

      // Message will be added via real-time subscription
      return true;
    } catch (e) {
      _error = e.toString();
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
  }) async {
    _error = null;
    try {
      await _messageService.sendImageMessage(
        groupId: groupId,
        senderId: senderId,
        imageUrl: imageUrl,
        caption: caption,
      );

      // Message will be added via real-time subscription
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Delete message
  Future<bool> deleteMessage(String messageId) async {
    _error = null;
    try {
      await _messageService.deleteMessage(messageId);

      // Message will be removed via real-time subscription
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Subscribe to real-time messages
  void subscribeToMessages(String groupId) {
    // Unsubscribe from previous channel if exists
    if (_subscription != null) {
      unsubscribeFromMessages();
    }

    _subscription = _messageService.subscribeToGroupMessages(
      groupId: groupId,
      onMessageReceived: (message) {
        // Add new message to end
        _messages.add(message);
        notifyListeners();
      },
      onMessageDeleted: (messageId) {
        // Remove deleted message
        _messages.removeWhere((m) => m.id == messageId);
        notifyListeners();
      },
    );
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
    notifyListeners();
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    unsubscribeFromMessages();
    super.dispose();
  }
}
