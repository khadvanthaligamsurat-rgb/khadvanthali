import 'enums.dart';

/// User model representing a user account
class UserModel {
  final String id;
  final String email;
  final UserRole role;
  final ApprovalStatus status;
  final bool? isFamilyHead;
  final String? familyHeadId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? lastLoginAt;

  UserModel({
    required this.id,
    required this.email,
    required this.role,
    required this.status,
    this.isFamilyHead,
    this.familyHeadId,
    required this.createdAt,
    required this.updatedAt,
    this.lastLoginAt,
  });

  /// Create from JSON
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String,
      role: UserRole.fromString(json['role'] as String),
      status: ApprovalStatus.fromString(json['status'] as String),
      isFamilyHead: json['is_family_head'] as bool?,
      familyHeadId: json['family_head_id'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      lastLoginAt: json['last_login_at'] != null
          ? DateTime.parse(json['last_login_at'] as String)
          : null,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'role': role.value,
      'status': status.value,
      'is_family_head': isFamilyHead,
      'family_head_id': familyHeadId,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'last_login_at': lastLoginAt?.toIso8601String(),
    };
  }

  /// Check if user is approved
  bool get isApproved => status == ApprovalStatus.approved;

  /// Check if user is pending approval
  bool get isPending => status == ApprovalStatus.pending;

  /// Check if user is rejected
  bool get isRejected => status == ApprovalStatus.rejected;

  /// Check if user is admin or higher
  bool get isAdminOrHigher =>
      role == UserRole.developer ||
      role == UserRole.headAdmin ||
      role == UserRole.admin;

  /// Check if user is developer
  bool get isDeveloper => role == UserRole.developer;

  /// Check if user needs to complete family head registration
  bool get needsFamilyHeadRegistration =>
      isApproved && isFamilyHead == null && familyHeadId == null;

  /// Copy with updated fields
  UserModel copyWith({
    String? id,
    String? email,
    UserRole? role,
    ApprovalStatus? status,
    bool? isFamilyHead,
    String? familyHeadId,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastLoginAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      role: role ?? this.role,
      status: status ?? this.status,
      isFamilyHead: isFamilyHead ?? this.isFamilyHead,
      familyHeadId: familyHeadId ?? this.familyHeadId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
    );
  }

  @override
  String toString() {
    return 'UserModel(id: $id, email: $email, role: ${role.value}, status: ${status.value})';
  }
}
