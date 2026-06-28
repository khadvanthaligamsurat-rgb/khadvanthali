class AppBuildModel {
  final String id;
  final String versionName;
  final int versionCode;
  final String downloadUrl;
  final String? notes;
  final bool isForceUpdate;
  final DateTime createdAt;

  AppBuildModel({
    required this.id,
    required this.versionName,
    required this.versionCode,
    required this.downloadUrl,
    this.notes,
    this.isForceUpdate = false,
    required this.createdAt,
  });

  factory AppBuildModel.fromJson(Map<String, dynamic> json) {
    return AppBuildModel(
      id: json['id'] as String,
      versionName: json['version_name'] as String,
      versionCode: json['version_code'] as int,
      downloadUrl: json['download_url'] as String,
      notes: json['notes'] as String?,
      isForceUpdate: json['is_force_update'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'version_name': versionName,
      'version_code': versionCode,
      'download_url': downloadUrl,
      'notes': notes,
      'is_force_update': isForceUpdate,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
