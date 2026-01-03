import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../models/message_model.dart';

/// Message management and real-time chat service
class MessageService {
  final _client = SupabaseConfig.client;

  /// Send a text message
  Future<MessageModel> sendTextMessage({
    required String groupId,
    required String senderId,
    required String messageText,
  }) async {
    try {
      final data = await _client
          .from('messages')
          .insert({
            'group_id': groupId,
            'sender_id': senderId,
            'message_text': messageText,
          })
          .select('''
        *,
        sender:users!messages_sender_id_fkey(id, email, full_name, profile_image_url)
      ''')
          .single();

      return MessageModel.fromJson(data);
    } catch (e) {
      throw Exception('Failed to send message: $e');
    }
  }

  /// Send an image message
  Future<MessageModel> sendImageMessage({
    required String groupId,
    required String senderId,
    required String imageUrl,
    String? caption,
  }) async {
    try {
      final data = await _client
          .from('messages')
          .insert({
            'group_id': groupId,
            'sender_id': senderId,
            'image_url': imageUrl,
            'message_text': caption,
          })
          .select('''
        *,
        sender:users!messages_sender_id_fkey(id, email, full_name, profile_image_url)
      ''')
          .single();

      return MessageModel.fromJson(data);
    } catch (e) {
      throw Exception('Failed to send image message: $e');
    }
  }

  /// Get messages for a group (paginated)
  Future<List<MessageModel>> getGroupMessages({
    required String groupId,
    int limit = 50,
    DateTime? before,
  }) async {
    try {
      var query = _client
          .from('messages')
          .select('''
            *,
            sender:users!messages_sender_id_fkey(id, email, full_name, profile_image_url)
          ''')
          .eq('group_id', groupId);

      if (before != null) {
        query = query.lt('created_at', before.toIso8601String());
      }

      final data = await query
          .order('created_at', ascending: false)
          .limit(limit);

      return (data as List).map((json) => MessageModel.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to get messages: $e');
    }
  }

  /// Delete a message
  Future<void> deleteMessage(String messageId) async {
    try {
      await _client.from('messages').delete().eq('id', messageId);
    } catch (e) {
      throw Exception('Failed to delete message: $e');
    }
  }

  /// Subscribe to new messages in a group (real-time)
  RealtimeChannel subscribeToGroupMessages({
    required String groupId,
    required void Function(MessageModel) onMessageReceived,
    required void Function(String) onMessageDeleted,
  }) {
    final channel = _client
        .channel('messages:group_id=eq.$groupId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'messages',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'group_id',
            value: groupId,
          ),
          callback: (payload) async {
            // Fetch complete message with sender details
            try {
              final data = await _client
                  .from('messages')
                  .select('''
                    *,
                    sender:users!messages_sender_id_fkey(id, email, full_name, profile_image_url)
                  ''')
                  .eq('id', payload.newRecord['id'])
                  .single();

              final message = MessageModel.fromJson(data);
              onMessageReceived(message);
            } catch (e) {
              // Handle error silently or log
            }
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.delete,
          schema: 'public',
          table: 'messages',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'group_id',
            value: groupId,
          ),
          callback: (payload) {
            final messageId = payload.oldRecord['id'] as String;
            onMessageDeleted(messageId);
          },
        )
        .subscribe();

    return channel;
  }

  /// Unsubscribe from real-time updates
  Future<void> unsubscribe(RealtimeChannel channel) async {
    await _client.removeChannel(channel);
  }

  /// Get message count for a group
  Future<int> getGroupMessageCount(String groupId) async {
    try {
      final count = await _client
          .from('messages')
          .count(CountOption.exact)
          .eq('group_id', groupId);

      return count;
    } catch (e) {
      return 0;
    }
  }

  /// Get latest message for a group
  Future<MessageModel?> getLatestMessage(String groupId) async {
    try {
      final data = await _client
          .from('messages')
          .select('''
            *,
            sender:users!messages_sender_id_fkey(id, email, full_name, profile_image_url)
          ''')
          .eq('group_id', groupId)
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();

      if (data == null) return null;
      return MessageModel.fromJson(data);
    } catch (e) {
      return null;
    }
  }
}
