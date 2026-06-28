import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../models/message_model.dart';

/// Message management and real-time chat service
class MessageService {
  final _client = SupabaseConfig.client;

  // Reusable selection string to include sender, reactions, and reply message
  // Note: Recursive select for reply_message might be limited by Supabase.
  // We try to fetch sender for the reply as well.
  static const String _messageSelect = '''
    *,
    sender:users!messages_user_id_fkey(id, email, full_name, profile_image_url),
    reactions:message_reactions(*),
    reply_message:messages!reply_to_message_id(
      *,
      sender:users!messages_user_id_fkey(id, email, full_name, profile_image_url)
    )
  ''';

  /// Send a text message
  Future<MessageModel> sendTextMessage({
    required String groupId,
    required String senderId,
    required String messageText,
    String? replyToMessageId,
    bool isForwarded = false,
  }) async {
    try {
      final data = await _client
          .rpc('send_group_message_rpc', params: {
            'p_group_id': groupId,
            'p_user_id': senderId,
            'p_content': messageText,
            'p_type': 'text',
            'p_reply_to_message_id': replyToMessageId,
            'p_is_forwarded': isForwarded,
          });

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
    String? replyToMessageId,
    bool isForwarded = false,
    Map<String, dynamic> metadata = const {},
  }) async {
    try {
      final data = await _client
          .rpc('send_group_message_rpc', params: {
            'p_group_id': groupId,
            'p_user_id': senderId,
            'p_image_url': imageUrl,
            'p_content': caption,
            'p_type': 'image',
            'p_metadata': metadata,
            'p_reply_to_message_id': replyToMessageId,
            'p_is_forwarded': isForwarded,
          });

      return MessageModel.fromJson(data);
    } catch (e) {
      throw Exception('Failed to send image message: $e');
    }
  }

  /// Send other media types (Video, Audio, File)
  Future<MessageModel> sendFileMessage({
    required String groupId,
    required String senderId,
    required String fileUrl,
    required String type, // video, audio, file
    String? content,
    Map<String, dynamic> metadata = const {},
    String? replyToMessageId,
  }) async {
    try {
      final data = await _client
          .rpc('send_group_message_rpc', params: {
            'p_group_id': groupId,
            'p_user_id': senderId,
            'p_file_url': fileUrl,
            'p_content': content,
            'p_type': type,
            'p_metadata': metadata,
            'p_reply_to_message_id': replyToMessageId,
          });

      return MessageModel.fromJson(data);
    } catch (e) {
      throw Exception('Failed to send file message: $e');
    }
  }

  /// Send a system message to one group (no permission gate — SECURITY DEFINER RPC)
  Future<void> sendSystemMessage({
    required String groupId,
    required String content,
  }) async {
    try {
      await _client.rpc('send_system_message_rpc', params: {
        'p_group_id': groupId,
        'p_content': content,
      });
    } catch (e) {
      // Silently swallow; system messages are best-effort
    }
  }

  /// Broadcast a system message to every group the user belongs to
  Future<void> broadcastSystemMessageToUserGroups({
    required String userId,
    required String content,
  }) async {
    try {
      final rows = await _client
          .from('group_members')
          .select('group_id')
          .eq('user_id', userId);

      for (final row in rows as List) {
        await sendSystemMessage(
          groupId: row['group_id'] as String,
          content: content,
        );
      }
    } catch (_) {}
  }

  /// Fetch a single message by ID (used for reaction sync)
  Future<MessageModel?> getMessageById(String messageId) async {
    try {
      final data = await _client
          .from('messages')
          .select(_messageSelect)
          .eq('id', messageId)
          .maybeSingle();

      return data != null ? MessageModel.fromJson(data) : null;
    } catch (_) {
      return null;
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
          .select(_messageSelect)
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

  /// Add a reaction to a message
  Future<void> addReaction({
    required String messageId,
    required String userId,
    required String reaction,
  }) async {
    try {
      await _client.from('message_reactions').upsert({
        'message_id': messageId,
        'user_id': userId,
        'reaction': reaction,
      });
    } catch (e) {
      throw Exception('Failed to add reaction: $e');
    }
  }

  /// Remove a reaction
  Future<void> removeReaction({
    required String messageId,
    required String userId,
    required String reaction,
  }) async {
    try {
      await _client.from('message_reactions').delete().match({
        'message_id': messageId,
        'user_id': userId,
        'reaction': reaction,
      });
    } catch (e) {
      throw Exception('Failed to remove reaction: $e');
    }
  }

  /// Mark message as read
  Future<void> markMessageAsRead({
    required String messageId,
    required String userId,
  }) async {
    try {
      await _client.from('message_read_receipts').upsert({
        'message_id': messageId,
        'user_id': userId,
      }, onConflict: 'message_id, user_id');
    } catch (e) {
      // Error is handled by RPC
    }
  }

  /// Subscribe to new messages in a group (real-time)
  RealtimeChannel subscribeToGroupMessages({
    required String groupId,
    required void Function(MessageModel) onMessageReceived,
    required void Function(String) onMessageDeleted,
    required void Function(Map<String, dynamic>) onReactionChange,
  }) {
    // We listen to messages AND message_reactions
    // Note: Supabase Realtime for JOINs isn't fully supported directly in the payload.
    // We usually need to fetch the full record on change.

    final channel = _client.channel('group_chat:$groupId');

    // Listener for new/updated messages
    channel.onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'messages',
      filter: PostgresChangeFilter(
        type: PostgresChangeFilterType.eq,
        column: 'group_id',
        value: groupId,
      ),
      callback: (payload) async {
        if (payload.eventType == PostgresChangeEvent.delete) {
          final messageId = payload.oldRecord['id'] as String;
          onMessageDeleted(messageId);
        } else {
          // Insert or Update
          // Fetch complete message with sender, reply, reactions
          try {
            final data = await _client
                .from('messages')
                .select(_messageSelect)
                .eq('id', payload.newRecord['id'])
                .single();

            final message = MessageModel.fromJson(data);
            onMessageReceived(message);
          } catch (e) {
            // Error handled by channel
          }
        }
      },
    );

    // Listener for reactions
    // We can't filter reactions by group_id directly as they don't have it.
    // But we can listen to all reactions and filter logic on client or fetch parent message?
    // A better approach for specific group subscription is to perhaps just refresh the message when a reaction happens?
    // Supabase Realtime filters:
    // We can't easily filter 'message_reactions' where 'message.group_id' = X.
    // So we might have to listen to ALL reactions? That's bad for scale.
    // WORKAROUND: Client should likely fetch reactions or we rely on 'messages' update if we had a trigger to update 'updated_at' on message when reaction occurs?
    // For now, let's keep it simple: Listens to reactions table might be too broad.
    // BUT we can listen to reactions table and then check if the message is in our list?
    // Or we assume the UI updates strictly from local optimistic updates + eventual consistency?
    // Let's try listening to reactions table but filtering is hard.
    // Actually, we can listen to 'message_reactions' and in callback check if message exists in our local store.
    channel.onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'message_reactions',
      callback: (payload) {
        final data = payload.newRecord.isNotEmpty ? payload.newRecord : payload.oldRecord;
        onReactionChange(data);
      },
    );

    channel.subscribe();
    return channel;
  }

  /// Unsubscribe from real-time updates
  Future<void> unsubscribe(RealtimeChannel channel) async {
    await _client.removeChannel(channel);
  }
}
