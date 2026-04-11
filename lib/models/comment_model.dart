/// Advertisement comment model
class CommentModel {
  final String id;
  final String advertisementId;
  final String userId;
  final String? parentId;
  final String content;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Populated from join
  final String? userName;
  final String? userProfileImage;
  
  // Nested replies
  final List<CommentModel> replies;

  CommentModel({
    required this.id,
    required this.advertisementId,
    required this.userId,
    this.parentId,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
    this.userName,
    this.userProfileImage,
    this.replies = const [],
  });

  factory CommentModel.fromJson(Map<String, dynamic> json) {
    return CommentModel(
      id: json['id'] as String,
      advertisementId: json['advertisement_id'] as String,
      userId: json['user_id'] as String,
      parentId: json['parent_id'] as String?,
      content: json['content'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      userName: json['user'] != null ? json['user']['full_name'] as String? : null,
      userProfileImage: json['user'] != null ? json['user']['profile_image_url'] as String? : null,
      replies: json['replies'] != null
          ? (json['replies'] as List)
              .map((r) => CommentModel.fromJson(r))
              .toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'advertisement_id': advertisementId,
      'user_id': userId,
      'parent_id': parentId,
      'content': content,
    };
  }

  CommentModel copyWith({
    List<CommentModel>? replies,
  }) {
    return CommentModel(
      id: id,
      advertisementId: advertisementId,
      userId: userId,
      parentId: parentId,
      content: content,
      createdAt: createdAt,
      updatedAt: updatedAt,
      userName: userName,
      userProfileImage: userProfileImage,
      replies: replies ?? this.replies,
    );
  }
}
