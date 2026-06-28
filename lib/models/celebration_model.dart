class CelebrationModel {
  final String id;
  final String title;
  final String? description;
  final List<String> imageUrls;
  final bool isActive;
  final String uploadedById;
  final DateTime createdAt;

  const CelebrationModel({
    required this.id,
    required this.title,
    this.description,
    required this.imageUrls,
    required this.isActive,
    required this.uploadedById,
    required this.createdAt,
  });

  factory CelebrationModel.fromJson(Map<String, dynamic> json) {
    final raw = json['image_urls'];
    List<String> urls = [];
    if (raw is List) {
      urls = raw.map((e) => e.toString()).toList();
    }
    return CelebrationModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      imageUrls: urls,
      isActive: json['is_active'] as bool? ?? true,
      uploadedById: json['uploaded_by_id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description,
        'image_urls': imageUrls,
        'is_active': isActive,
        'uploaded_by_id': uploadedById,
      };
}
