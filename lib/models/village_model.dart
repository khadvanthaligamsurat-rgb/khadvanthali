class VillageModel {
  final String id;
  final String nameEn;
  final String? nameGu;
  final String? district;
  final String state;
  final bool isActive;
  final DateTime createdAt;

  VillageModel({
    required this.id,
    required this.nameEn,
    this.nameGu,
    this.district,
    this.state = 'Gujarat',
    required this.isActive,
    required this.createdAt,
  });

  factory VillageModel.fromJson(Map<String, dynamic> json) {
    return VillageModel(
      id: json['id'] as String,
      nameEn: json['name_en'] as String,
      nameGu: json['name_gu'] as String?,
      district: json['district'] as String?,
      state: json['state'] as String? ?? 'Gujarat',
      isActive: json['is_active'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name_en': nameEn,
        'name_gu': nameGu,
        'district': district,
        'state': state,
        'is_active': isActive,
      };

  String get displayName => district != null ? '$nameEn ($district)' : nameEn;
}
