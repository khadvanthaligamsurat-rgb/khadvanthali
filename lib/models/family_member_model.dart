import 'enums.dart';

/// Family member data model - matches the `family_members` table
class FamilyMemberModel {
  final String id;
  final String familyHeadId;
  final String? userId;

  // Name breakdown
  final String firstName;
  final String fatherName;
  final String? surnameId;
  final String surnameText;

  // Family role
  final String relationship;        // legacy / Supabase column
  final FamilyPosition? familyPosition;

  // Contact
  final String email;
  final String? mobileNumber;

  // Personal
  final String? gender;
  final MaritalStatus? maritalStatus;
  final DateTime? dateOfBirth;
  final BloodGroup? bloodGroup;

  // Location - member's own (editable, separate from head's)
  final String? villageId;
  final String? villageText;
  final String? addressLine1;
  final String? city;
  final String? state;
  final String? country;
  final String? postalCode;

  // Couple linking
  final String? coupleId;

  // Media
  final String? profileImageUrl;

  final DateTime createdAt;
  final DateTime updatedAt;

  FamilyMemberModel({
    required this.id,
    required this.familyHeadId,
    this.userId,
    required this.firstName,
    required this.fatherName,
    this.surnameId,
    required this.surnameText,
    required this.relationship,
    this.familyPosition,
    required this.email,
    this.mobileNumber,
    this.gender,
    this.maritalStatus,
    this.dateOfBirth,
    this.bloodGroup,
    this.villageId,
    this.villageText,
    this.addressLine1,
    this.city,
    this.state,
    this.country,
    this.postalCode,
    this.coupleId,
    this.profileImageUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  String get fullName => surnameText.isNotEmpty ? '$surnameText $firstName' : firstName;
  String get fullNameWithFather => surnameText.isNotEmpty
      ? '$surnameText $fatherName $firstName'
      : firstName;

  factory FamilyMemberModel.fromJson(Map<String, dynamic> json) {
    return FamilyMemberModel(
      id: json['id'] as String,
      familyHeadId: json['family_head_id'] as String,
      userId: json['user_id'] as String?,
      firstName: (json['first_name'] as String?) ?? '',
      fatherName: (json['father_name'] as String?) ?? '',
      surnameId: json['surname_id'] as String?,
      surnameText: (json['surname_text'] as String?) ??
          (json['surname'] as String?) ??
          '',
      relationship: (json['relationship'] as String?) ?? '',
      familyPosition: json['family_position'] != null
          ? FamilyPosition.fromString(json['family_position'] as String)
          : null,
      email: (json['email'] as String?) ?? '',
      mobileNumber: json['mobile_number'] as String?,
      gender: json['gender'] as String?,
      maritalStatus: json['marital_status'] != null
          ? MaritalStatus.fromString(json['marital_status'] as String)
          : null,
      dateOfBirth: json['date_of_birth'] != null
          ? DateTime.parse(json['date_of_birth'] as String)
          : null,
      bloodGroup: json['blood_group'] != null
          ? BloodGroup.fromString(json['blood_group'] as String)
          : null,
      villageId: json['village_id'] as String?,
      villageText: json['village_text'] as String?,
      addressLine1: json['address_line1'] as String?,
      city: json['city'] as String?,
      state: json['state'] as String?,
      country: json['country'] as String?,
      postalCode: json['postal_code'] as String?,
      coupleId: json['couple_id'] as String?,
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
      'first_name': firstName,
      'father_name': fatherName,
      'surname_id': surnameId,
      'surname_text': surnameText,
      'surname': surnameText,   // keep legacy column in sync
      'relationship': relationship,
      'family_position': familyPosition?.value,
      'email': email,
      'mobile_number': mobileNumber,
      'gender': gender,
      'marital_status': maritalStatus?.value,
      'date_of_birth': dateOfBirth?.toIso8601String().split('T')[0],
      'blood_group': bloodGroup?.value,
      'village_id': villageId,
      'village_text': villageText,
      'address_line1': addressLine1,
      'city': city,
      'state': state,
      'country': country,
      'postal_code': postalCode,
      'couple_id': coupleId,
      'profile_image_url': profileImageUrl,
    };
  }

  FamilyMemberModel copyWith({
    String? firstName,
    String? fatherName,
    String? surnameId,
    String? surnameText,
    String? relationship,
    FamilyPosition? familyPosition,
    String? email,
    String? mobileNumber,
    String? gender,
    MaritalStatus? maritalStatus,
    DateTime? dateOfBirth,
    BloodGroup? bloodGroup,
    String? villageId,
    String? villageText,
    String? addressLine1,
    String? city,
    String? state,
    String? country,
    String? postalCode,
    String? coupleId,
    String? profileImageUrl,
  }) {
    return FamilyMemberModel(
      id: id,
      familyHeadId: familyHeadId,
      userId: userId,
      firstName: firstName ?? this.firstName,
      fatherName: fatherName ?? this.fatherName,
      surnameId: surnameId ?? this.surnameId,
      surnameText: surnameText ?? this.surnameText,
      relationship: relationship ?? this.relationship,
      familyPosition: familyPosition ?? this.familyPosition,
      email: email ?? this.email,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      gender: gender ?? this.gender,
      maritalStatus: maritalStatus ?? this.maritalStatus,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      villageId: villageId ?? this.villageId,
      villageText: villageText ?? this.villageText,
      addressLine1: addressLine1 ?? this.addressLine1,
      city: city ?? this.city,
      state: state ?? this.state,
      country: country ?? this.country,
      postalCode: postalCode ?? this.postalCode,
      coupleId: coupleId ?? this.coupleId,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
