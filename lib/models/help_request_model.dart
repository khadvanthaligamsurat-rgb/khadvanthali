class HelpRequestModel {
  final String id;
  final String requesterId;
  final String type; // 'sos', 'urgent', 'general'
  final String status; // 'active', 'resolved'
  final double? locationLat;
  final double? locationLng;
  final String? city;
  final String description;
  final DateTime createdAt;

  HelpRequestModel({
    required this.id,
    required this.requesterId,
    required this.type,
    required this.status,
    this.locationLat,
    this.locationLng,
    this.city,
    required this.description,
    required this.createdAt,
  });

  factory HelpRequestModel.fromJson(Map<String, dynamic> json) {
    return HelpRequestModel(
      id: json['id'] as String,
      requesterId: json['requester_id'] as String,
      type: json['type'] as String,
      status: json['status'] as String,
      locationLat: json['location_lat'] != null ? (json['location_lat'] as num).toDouble() : null,
      locationLng: json['location_lng'] != null ? (json['location_lng'] as num).toDouble() : null,
      city: json['city'] as String?,
      description: json['description'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'requester_id': requesterId,
      'type': type,
      'status': status,
      'location_lat': locationLat,
      'location_lng': locationLng,
      'city': city,
      'description': description,
      'created_at': createdAt.toIso8601String(),
    };
  }

  HelpRequestModel copyWith({
    String? id,
    String? requesterId,
    String? type,
    String? status,
    double? locationLat,
    double? locationLng,
    String? city,
    String? description,
    DateTime? createdAt,
  }) {
    return HelpRequestModel(
      id: id ?? this.id,
      requesterId: requesterId ?? this.requesterId,
      type: type ?? this.type,
      status: status ?? this.status,
      locationLat: locationLat ?? this.locationLat,
      locationLng: locationLng ?? this.locationLng,
      city: city ?? this.city,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
