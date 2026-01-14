/// Group permission model for content type controls
class GroupPermissionModel {
  final String id;
  final String groupId;
  final String permissionType; // 'messages', 'video', 'files', 'media'
  final bool isEnabled;
  final DateTime createdAt;
  final DateTime updatedAt;

  GroupPermissionModel({
    required this.id,
    required this.groupId,
    required this.permissionType,
    required this.isEnabled,
    required this.createdAt,
    required this.updatedAt,
  });

  factory GroupPermissionModel.fromJson(Map<String, dynamic> json) {
    return GroupPermissionModel(
      id: json['id'] as String,
      groupId: json['group_id'] as String,
      permissionType: json['permission_type'] as String,
      isEnabled: json['is_enabled'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'group_id': groupId,
      'permission_type': permissionType,
      'is_enabled': isEnabled,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  GroupPermissionModel copyWith({
    String? id,
    String? groupId,
    String? permissionType,
    bool? isEnabled,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return GroupPermissionModel(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      permissionType: permissionType ?? this.permissionType,
      isEnabled: isEnabled ?? this.isEnabled,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
