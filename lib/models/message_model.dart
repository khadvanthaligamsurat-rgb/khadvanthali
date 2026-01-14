/// Chat message model
class MessageModel {
  final String id;
  final String groupId;
  final String userId;
  final String? content;
  final String? imageUrl;
  final DateTime createdAt;

  // New features
  final String? replyToMessageId;
  final MessageModel? replyToMessage;
  final bool isForwarded;
  final String type; // 'text', 'image', 'video', 'audio', 'file'
  final String? fileUrl;
  final Map<String, dynamic> metadata;
  final List<ReactionModel> reactions;

  // Populated from join
  final String? senderName;
  final String? senderEmail;
  final String? senderProfileImage;

  MessageModel({
    required this.id,
    required this.groupId,
    required this.userId,
    this.content,
    this.imageUrl,
    required this.createdAt,
    this.replyToMessageId,
    this.replyToMessage,
    this.isForwarded = false,
    this.type = 'text',
    this.fileUrl,
    this.metadata = const {},
    this.reactions = const [],
    this.senderName,
    this.senderEmail,
    this.senderProfileImage,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    final senderData = json['sender'] is Map ? json['sender'] : null;

    // Parse reply message if available
    // Note: The key for reply_message depends on the join alias in the query.
    // We will assume it comes as 'reply_message' or similar.
    final replyData = json['reply_message'] is Map
        ? json['reply_message']
        : null;

    // Parse reactions
    var reactionsList = <ReactionModel>[];
    if (json['reactions'] != null && json['reactions'] is List) {
      reactionsList = (json['reactions'] as List)
          .map((r) => ReactionModel.fromJson(r))
          .toList();
    }

    return MessageModel(
      id: json['id'] as String,
      groupId: json['group_id'] as String,
      userId: json['user_id'] as String,
      content: json['content'] as String?,
      imageUrl: json['image_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),

      // New fields
      replyToMessageId: json['reply_to_message_id'] as String?,
      replyToMessage: replyData != null
          ? MessageModel.fromJson(replyData)
          : null,
      isForwarded: json['is_forwarded'] as bool? ?? false,
      type: json['type'] as String? ?? 'text',
      fileUrl: json['file_url'] as String?,
      metadata: json['metadata'] as Map<String, dynamic>? ?? {},
      reactions: reactionsList,

      senderName: senderData != null
          ? senderData['full_name'] as String?
          : json['sender_name'] as String?,
      senderEmail: senderData != null
          ? senderData['email'] as String?
          : json['sender_email'] as String?,
      senderProfileImage: senderData != null
          ? senderData['profile_image_url'] as String?
          : json['sender_profile_image'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'group_id': groupId,
      'user_id': userId,
      'content': content,
      'image_url': imageUrl,
      'reply_to_message_id': replyToMessageId,
      'is_forwarded': isForwarded,
      'type': type,
      'file_url': fileUrl,
      'metadata': metadata,
    };
  }

  bool get hasContent => content != null && content!.isNotEmpty;
  bool get hasImage => imageUrl != null && imageUrl!.isNotEmpty;
}

class ReactionModel {
  final String id;
  final String messageId;
  final String userId;
  final String reaction;
  final DateTime createdAt;

  ReactionModel({
    required this.id,
    required this.messageId,
    required this.userId,
    required this.reaction,
    required this.createdAt,
  });

  factory ReactionModel.fromJson(Map<String, dynamic> json) {
    return ReactionModel(
      id: json['id'] as String,
      messageId: json['message_id'] as String,
      userId: json['user_id'] as String,
      reaction: json['reaction'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
