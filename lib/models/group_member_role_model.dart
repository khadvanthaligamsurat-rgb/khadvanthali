/// Group member role model for role-based access control
class GroupMemberRoleModel {
  final String id;
  final String groupId;
  final String userId;
  final String role; // 'admin', 'member', 'restricted'
  final DateTime joinedAt;
  final String? assignedBy;

  GroupMemberRoleModel({
    required this.id,
    required this.groupId,
    required this.userId,
    required this.role,
    required this.joinedAt,
    this.assignedBy,
  });

  factory GroupMemberRoleModel.fromJson(Map<String, dynamic> json) {
    return GroupMemberRoleModel(
      id: json['id'] as String,
      groupId: json['group_id'] as String,
      userId: json['user_id'] as String,
      role: json['role'] as String,
      joinedAt: DateTime.parse(json['joined_at'] as String),
      assignedBy: json['assigned_by'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'group_id': groupId,
      'user_id': userId,
      'role': role,
      'joined_at': joinedAt.toIso8601String(),
      'assigned_by': assignedBy,
    };
  }

  bool get isAdmin => role == 'admin';
  bool get isMember => role == 'member';
  bool get isRestricted => role == 'restricted';

  GroupMemberRoleModel copyWith({
    String? id,
    String? groupId,
    String? userId,
    String? role,
    DateTime? joinedAt,
    String? assignedBy,
  }) {
    return GroupMemberRoleModel(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      userId: userId ?? this.userId,
      role: role ?? this.role,
      joinedAt: joinedAt ?? this.joinedAt,
      assignedBy: assignedBy ?? this.assignedBy,
    );
  }
}
