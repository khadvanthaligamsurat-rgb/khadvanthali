class EmergencyContactModel {
  final String id;
  final String userId;
  final String contactName;
  final String contactPhone;
  final DateTime createdAt;

  EmergencyContactModel({
    required this.id,
    required this.userId,
    required this.contactName,
    required this.contactPhone,
    required this.createdAt,
  });

  factory EmergencyContactModel.fromJson(Map<String, dynamic> json) {
    return EmergencyContactModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      contactName: json['contact_name'] as String,
      contactPhone: json['contact_phone'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'contact_name': contactName,
      'contact_phone': contactPhone,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
