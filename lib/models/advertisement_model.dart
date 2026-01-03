/// Advertisement/announcement model
class AdvertisementModel {
  final String id;
  final String userId;
  final String imageUrl;
  final String? caption;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Populated from join
  final String? userName;
  final String? userEmail;
  final String? userProfileImage;

  AdvertisementModel({
    required this.id,
    required this.userId,
    required this.imageUrl,
    this.caption,
    required this.createdAt,
    required this.updatedAt,
    this.userName,
    this.userEmail,
    this.userProfileImage,
  });

  factory AdvertisementModel.fromJson(Map<String, dynamic> json) {
    return AdvertisementModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      imageUrl: json['image_url'] as String,
      caption: json['caption'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      userName: json['user_name'] as String?,
      userEmail: json['user_email'] as String?,
      userProfileImage: json['user_profile_image'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'image_url': imageUrl,
      'caption': caption,
    };
  }
}
