class SurnameModel {
  final String id;
  final String nameEn;
  final String? nameGu;
  final bool isActive;
  final DateTime createdAt;

  SurnameModel({
    required this.id,
    required this.nameEn,
    this.nameGu,
    required this.isActive,
    required this.createdAt,
  });

  factory SurnameModel.fromJson(Map<String, dynamic> json) {
    return SurnameModel(
      id: json['id'] as String,
      nameEn: json['name_en'] as String,
      nameGu: json['name_gu'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name_en': nameEn,
        'name_gu': nameGu,
        'is_active': isActive,
      };

  String get displayName => nameEn;
}
