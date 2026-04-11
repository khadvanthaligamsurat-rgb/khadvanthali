import 'enums.dart';

/// Family member data model
class FamilyMemberModel {
  final String id;
  final String familyHeadId;
  final String? userId;
  final String email;
  final String firstName;
  final String surname;
  final String relationship;
  final String? gender;
  final MaritalStatus? maritalStatus;
  final DateTime? dateOfBirth;
  final String? mobileNumber;
  final BloodGroup? bloodGroup;
  final String? profileImageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  FamilyMemberModel({
    required this.id,
    required this.familyHeadId,
    this.userId,
    required this.email,
    required this.firstName,
    required this.surname,
    required this.relationship,
    this.gender,
    this.maritalStatus,
    this.dateOfBirth,
    this.mobileNumber,
    this.bloodGroup,
    this.profileImageUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  factory FamilyMemberModel.fromJson(Map<String, dynamic> json) {
    return FamilyMemberModel(
      id: json['id'] as String,
      familyHeadId: json['family_head_id'] as String,
      userId: json['user_id'] as String?,
      email: json['email'] as String,
      firstName: json['first_name'] as String,
      surname: json['surname'] as String,
      relationship: json['relationship'] as String,
      gender: json['gender'] as String?,
      maritalStatus: json['marital_status'] != null
          ? MaritalStatus.fromString(json['marital_status'] as String)
          : null,
      dateOfBirth: json['date_of_birth'] != null
          ? DateTime.parse(json['date_of_birth'] as String)
          : null,
      mobileNumber: json['mobile_number'] as String?,
      bloodGroup: json['blood_group'] != null
          ? BloodGroup.fromString(json['blood_group'] as String)
          : null,
      profileImageUrl: json['profile_image_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'family_head_id': familyHeadId,
      'user_id': userId,
      'email': email,
      'first_name': firstName,
      'surname': surname,
      'relationship': relationship,
      'gender': gender,
      'marital_status': maritalStatus?.value,
      'date_of_birth': dateOfBirth?.toIso8601String().split('T')[0],
      'mobile_number': mobileNumber,
      'blood_group': bloodGroup?.value,
      'profile_image_url': profileImageUrl,
    };
  }

  String get fullName => '$firstName $surname';
}
