/// Advertisement/announcement model
class AdvertisementModel {
  final String id;
  final String userId;
  final String imageUrl;
  final String? caption;
  final int? width;
  final int? height;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Interaction Metadata
  final int commentCount;
  final int likeCount;
  final bool isLiked;

  // Populated from join
  final String? userName;
  final String? userEmail;
  final String? userProfileImage;

  AdvertisementModel({
    required this.id,
    required this.userId,
    required this.imageUrl,
    this.caption,
    this.width,
    this.height,
    required this.createdAt,
    required this.updatedAt,
    this.commentCount = 0,
    this.likeCount = 0,
    this.isLiked = false,
    this.userName,
    this.userEmail,
    this.userProfileImage,
  });

  factory AdvertisementModel.fromJson(Map<String, dynamic> json) {
    return AdvertisementModel(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      imageUrl: json['image_url']?.toString() ?? '',
      caption: json['caption'] as String?,
      width: json['width'] as int?,
      height: json['height'] as int?,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at'] as String) 
          : DateTime.now(),
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at'] as String) 
          : DateTime.now(),
      commentCount: json['comment_count'] != null ? (json['comment_count'] as num).toInt() : 0,
      likeCount: json['like_count'] != null ? (json['like_count'] as num).toInt() : 0,
      isLiked: json['is_liked'] as bool? ?? false,
      userName: json['poster'] != null
          ? (json['poster']['full_name'] as String?)
          : (json['poster_name'] ?? json['user_name']) as String?,
      userEmail: json['poster'] != null
          ? (json['poster']['email'] as String?)
          : (json['poster_email'] ?? json['user_email']) as String?,
      userProfileImage: json['poster'] != null
          ? (json['poster']['profile_image_url'] as String?)
          : (json['poster_profile_image'] ?? json['user_profile_image']) as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'image_url': imageUrl,
      'caption': caption,
      'width': width,
      'height': height,
    };
  }
}
