import 'enums.dart';

/// Approval request model
class ApprovalRequestModel {
  final String id;
  final String userId;
  final DateTime requestedAt;
  final DateTime? reviewedAt;
  final String? reviewedBy;
  final ApprovalStatus status;
  final String? notes;

  ApprovalRequestModel({
    required this.id,
    required this.userId,
    required this.requestedAt,
    this.reviewedAt,
    this.reviewedBy,
    required this.status,
    this.notes,
  });

  factory ApprovalRequestModel.fromJson(Map<String, dynamic> json) {
    return ApprovalRequestModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      requestedAt: DateTime.parse(json['requested_at'] as String),
      reviewedAt: json['reviewed_at'] != null
          ? DateTime.parse(json['reviewed_at'] as String)
          : null,
      reviewedBy: json['reviewed_by'] as String?,
      status: ApprovalStatus.fromString(json['status'] as String),
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'reviewed_at': reviewedAt?.toIso8601String(),
      'reviewed_by': reviewedBy,
      'status': status.value,
      'notes': notes,
    };
  }
}
