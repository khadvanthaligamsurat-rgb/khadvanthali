import 'enums.dart';

/// Approval request model with user and reviewer information
class ApprovalRequestModel {
  final String id;
  final String userId;
  final DateTime createdAt;
  final DateTime? reviewedAt;
  final String? reviewerId;
  final ApprovalStatus status;
  final String? reviewNotes;

  // User information (from joined data)
  final String? userName;
  final String? userEmail;
  final String? userAvatar;

  // Reviewer information (from joined data)
  final String? reviewerName;
  final String? reviewerEmail;

  ApprovalRequestModel({
    required this.id,
    required this.userId,
    required this.createdAt,
    this.reviewedAt,
    this.reviewerId,
    required this.status,
    this.reviewNotes,
    this.userName,
    this.userEmail,
    this.userAvatar,
    this.reviewerName,
    this.reviewerEmail,
  });

  factory ApprovalRequestModel.fromJson(Map<String, dynamic> json) {
    // Parse user data if available
    final userData = json['users'] as Map<String, dynamic>?;

    // Parse reviewer data if available
    final reviewerData = json['reviewer'] as Map<String, dynamic>?;

    return ApprovalRequestModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      reviewedAt: json['reviewed_at'] != null
          ? DateTime.parse(json['reviewed_at'] as String)
          : null,
      reviewerId: json['reviewer_id'] as String?,
      status: ApprovalStatus.fromString(json['status'] as String),
      reviewNotes: json['review_notes'] as String?,
      // User information from join
      userName: userData?['full_name'] as String?,
      userEmail: userData?['email'] as String?,
      userAvatar: userData?['profile_image_url'] as String?,
      // Reviewer information from join
      reviewerName: reviewerData?['full_name'] as String?,
      reviewerEmail: reviewerData?['email'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'reviewed_at': reviewedAt?.toIso8601String(),
      'reviewer_id': reviewerId,
      'status': status.value,
      'review_notes': reviewNotes,
    };
  }
}
