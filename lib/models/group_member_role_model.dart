/// Group member role model for role-based access control
class GroupMemberRoleModel {
  final String id;
  final String groupId;
  final String userId;
  final String role; // 'admin', 'member', 'restricted'
  final bool? canSendMessages;
  final bool? canSendVideo;
  final bool? canSendFiles;
  final bool? canSendImages;
  final DateTime assignedAt;
  final String? assignedBy;

  GroupMemberRoleModel({
    required this.id,
    required this.groupId,
    required this.userId,
    required this.role,
    this.canSendMessages,
    this.canSendVideo,
    this.canSendFiles,
    this.canSendImages,
    required this.assignedAt,
    this.assignedBy,
  });

  factory GroupMemberRoleModel.fromJson(Map<String, dynamic> json) {
    return GroupMemberRoleModel(
      id: json['id'] as String,
      groupId: json['group_id'] as String,
      userId: json['user_id'] as String,
      role: json['role'] as String,
      canSendMessages: json['can_send_messages'] as bool?,
      canSendVideo: json['can_send_video'] as bool?,
      canSendFiles: json['can_send_files'] as bool?,
      canSendImages: json['can_send_images'] as bool?,
      assignedAt: DateTime.parse(json['assigned_at'] as String),
      assignedBy: json['assigned_by'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'group_id': groupId,
      'user_id': userId,
      'role': role,
      'can_send_messages': canSendMessages,
      'can_send_video': canSendVideo,
      'can_send_files': canSendFiles,
      'can_send_images': canSendImages,
      'assigned_at': assignedAt.toIso8601String(),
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
    bool? canSendMessages,
    bool? canSendVideo,
    bool? canSendFiles,
    bool? canSendImages,
    DateTime? assignedAt,
    String? assignedBy,
  }) {
    return GroupMemberRoleModel(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      userId: userId ?? this.userId,
      role: role ?? this.role,
      canSendMessages: canSendMessages ?? this.canSendMessages,
      canSendVideo: canSendVideo ?? this.canSendVideo,
      canSendFiles: canSendFiles ?? this.canSendFiles,
      canSendImages: canSendImages ?? this.canSendImages,
      assignedAt: assignedAt ?? this.assignedAt,
      assignedBy: assignedBy ?? this.assignedBy,
    );
  }
}
