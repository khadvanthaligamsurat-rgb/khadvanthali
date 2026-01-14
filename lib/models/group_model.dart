/// Group/chat room model
class GroupModel {
  final String id;
  final String name;
  final String? description;
  final bool isDefault;
  final bool isPrivate;
  final String visibility; // 'public' or 'limited'
  final String createdBy;
  final String? imageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  GroupModel({
    required this.id,
    required this.name,
    this.description,
    this.imageUrl,
    required this.isDefault,
    required this.isPrivate,
    required this.visibility,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  factory GroupModel.fromJson(Map<String, dynamic> json) {
    return GroupModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      imageUrl: json['image_url'] as String?,
      isDefault: json['is_default'] as bool,
      isPrivate: json['is_private'] as bool,
      visibility: json['visibility'] as String? ?? 'public',
      createdBy: json['created_by'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'image_url': imageUrl,
      'is_default': isDefault,
      'is_private': isPrivate,
      'visibility': visibility,
      'created_by': createdBy,
    };
  }

  bool get isPublic => visibility == 'public';
  bool get isLimited => visibility == 'limited';
}
