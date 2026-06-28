class VillageRequestModel {
  final String id;
  final String? requestedByUserId;
  final String proposedNameEn;
  final String? proposedNameGu;
  final String? district;
  final String status; // 'pending' | 'approved' | 'rejected'
  final String? adminNote;
  final String? reviewedBy;
  final DateTime? reviewedAt;
  final DateTime createdAt;

  VillageRequestModel({
    required this.id,
    this.requestedByUserId,
    required this.proposedNameEn,
    this.proposedNameGu,
    this.district,
    required this.status,
    this.adminNote,
    this.reviewedBy,
    this.reviewedAt,
    required this.createdAt,
  });

  factory VillageRequestModel.fromJson(Map<String, dynamic> json) {
    return VillageRequestModel(
      id: json['id'] as String,
      requestedByUserId: json['requested_by_user_id'] as String?,
      proposedNameEn: json['proposed_name_en'] as String,
      proposedNameGu: json['proposed_name_gu'] as String?,
      district: json['district'] as String?,
      status: json['status'] as String? ?? 'pending',
      adminNote: json['admin_note'] as String?,
      reviewedBy: json['reviewed_by'] as String?,
      reviewedAt: json['reviewed_at'] != null ? DateTime.parse(json['reviewed_at'] as String) : null,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'requested_by_user_id': requestedByUserId,
        'proposed_name_en': proposedNameEn,
        'proposed_name_gu': proposedNameGu,
        'district': district,
        'status': status,
      };

  bool get isPending => status == 'pending';
}
