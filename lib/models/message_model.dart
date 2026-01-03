/// Chat message model
class MessageModel {
  final String id;
  final String groupId;
  final String userId;
  final String? content;
  final String? imageUrl;
  final DateTime createdAt;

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
    this.senderName,
    this.senderEmail,
    this.senderProfileImage,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'] as String,
      groupId: json['group_id'] as String,
      userId: json['user_id'] as String,
      content: json['content'] as String?,
      imageUrl: json['image_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      senderName: json['sender_name'] as String?,
      senderEmail: json['sender_email'] as String?,
      senderProfileImage: json['sender_profile_image'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'group_id': groupId,
      'user_id': userId,
      'content': content,
      'image_url': imageUrl,
    };
  }

  bool get hasContent => content != null && content!.isNotEmpty;
  bool get hasImage => imageUrl != null && imageUrl!.isNotEmpty;
}
