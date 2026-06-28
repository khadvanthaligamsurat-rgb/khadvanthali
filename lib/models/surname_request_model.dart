class SurnameRequestModel {
  final String id;
  final String? requestedByUserId;
  final String requestType; // 'add_new' | 'change_existing'
  final String? existingSurnameId;
  final String proposedNameEn;
  final String? proposedNameGu;
  final String status; // 'pending' | 'approved' | 'rejected'
  final String? adminNote;
  final String? reviewedBy;
  final DateTime? reviewedAt;
  final DateTime createdAt;

  SurnameRequestModel({
    required this.id,
    this.requestedByUserId,
    required this.requestType,
    this.existingSurnameId,
    required this.proposedNameEn,
    this.proposedNameGu,
    required this.status,
    this.adminNote,
    this.reviewedBy,
    this.reviewedAt,
    required this.createdAt,
  });

  factory SurnameRequestModel.fromJson(Map<String, dynamic> json) {
    return SurnameRequestModel(
      id: json['id'] as String,
      requestedByUserId: json['requested_by_user_id'] as String?,
      requestType: json['request_type'] as String,
      existingSurnameId: json['existing_surname_id'] as String?,
      proposedNameEn: json['proposed_name_en'] as String,
      proposedNameGu: json['proposed_name_gu'] as String?,
      status: json['status'] as String? ?? 'pending',
      adminNote: json['admin_note'] as String?,
      reviewedBy: json['reviewed_by'] as String?,
      reviewedAt: json['reviewed_at'] != null ? DateTime.parse(json['reviewed_at'] as String) : null,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'requested_by_user_id': requestedByUserId,
        'request_type': requestType,
        'existing_surname_id': existingSurnameId,
        'proposed_name_en': proposedNameEn,
        'proposed_name_gu': proposedNameGu,
        'status': status,
      };

  bool get isPending => status == 'pending';
  bool get isAddNew => requestType == 'add_new';
}
