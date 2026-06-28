import 'enums.dart';

/// Family head registration data model - matches the `families` table
class FamilyModel {
  final String id;
  final String userId;

  // Name breakdown
  final String firstName;
  final String fatherName;
  final String? surnameId;
  final String surnameText;   // display / cached

  // Position in family
  final FamilyPosition familyPosition;

  // Personal
  final String gender;              // 'Male' | 'Female'
  final DateTime dateOfBirth;
  final BloodGroup? bloodGroup;
  final MaritalStatus maritalStatus;
  final String mobileNumber;
  final String? email;

  // Village
  final String? villageId;
  final String? villageText;

  // Address
  final String? addressLine1;
  final String city;
  final String state;
  final String country;
  final String pincode;

  // Media
  final String? profileImageUrl;

  final DateTime createdAt;
  final DateTime updatedAt;

  FamilyModel({
    required this.id,
    required this.userId,
    required this.firstName,
    required this.fatherName,
    this.surnameId,
    required this.surnameText,
    required this.familyPosition,
    required this.gender,
    required this.dateOfBirth,
    this.bloodGroup,
    required this.maritalStatus,
    required this.mobileNumber,
    this.email,
    this.villageId,
    this.villageText,
    this.addressLine1,
    required this.city,
    required this.state,
    required this.country,
    required this.pincode,
    this.profileImageUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Full display name: Surname FirstName (FatherName)
  String get fullName => '$surnameText $firstName';
  String get fullNameWithFather => '$surnameText $fatherName $firstName';

  factory FamilyModel.fromJson(Map<String, dynamic> json) {
    return FamilyModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      firstName: (json['first_name'] as String?) ?? (json['full_name'] as String? ?? ''),
      fatherName: (json['father_name'] as String?) ?? '',
      surnameId: json['surname_id'] as String?,
      surnameText: (json['surname_text'] as String?) ?? '',
      familyPosition: json['family_position'] != null
          ? FamilyPosition.fromString(json['family_position'] as String)
          : FamilyPosition.familyHead,
      gender: (json['gender'] as String?) ?? 'Male',
      dateOfBirth: DateTime.parse(json['date_of_birth'] as String),
      bloodGroup: json['blood_group'] != null
          ? BloodGroup.fromString(json['blood_group'] as String)
          : null,
      maritalStatus: json['marital_status'] != null
          ? MaritalStatus.fromString(json['marital_status'] as String)
          : MaritalStatus.unmarried,
      mobileNumber: (json['mobile_number'] as String?) ?? '',
      email: json['email'] as String?,
      villageId: json['village_id'] as String?,
      villageText: json['village_text'] as String?,
      addressLine1: json['address_line1'] as String? ?? json['address'] as String?,
      city: (json['city'] as String?) ?? '',
      state: (json['state'] as String?) ?? '',
      country: (json['country'] as String?) ?? 'India',
      pincode: (json['pincode'] as String?) ?? '',
      profileImageUrl: json['profile_image_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'first_name': firstName,
      'father_name': fatherName,
      'surname_id': surnameId,
      'surname_text': surnameText,
      'full_name': fullName,
      'family_position': familyPosition.value,
      'gender': gender,
      'date_of_birth': dateOfBirth.toIso8601String().split('T')[0],
      'blood_group': bloodGroup?.value,
      'marital_status': maritalStatus.value,
      'mobile_number': mobileNumber,
      'email': email,
      'village_id': villageId,
      'village_text': villageText,
      'address_line1': addressLine1,
      'city': city,
      'state': state,
      'country': country,
      'pincode': pincode,
      'profile_image_url': profileImageUrl,
    };
  }

  FamilyModel copyWith({
    String? firstName,
    String? fatherName,
    String? surnameId,
    String? surnameText,
    FamilyPosition? familyPosition,
    String? gender,
    DateTime? dateOfBirth,
    BloodGroup? bloodGroup,
    MaritalStatus? maritalStatus,
    String? mobileNumber,
    String? email,
    String? villageId,
    String? villageText,
    String? addressLine1,
    String? city,
    String? state,
    String? country,
    String? pincode,
    String? profileImageUrl,
  }) {
    return FamilyModel(
      id: id,
      userId: userId,
      firstName: firstName ?? this.firstName,
      fatherName: fatherName ?? this.fatherName,
      surnameId: surnameId ?? this.surnameId,
      surnameText: surnameText ?? this.surnameText,
      familyPosition: familyPosition ?? this.familyPosition,
      gender: gender ?? this.gender,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      maritalStatus: maritalStatus ?? this.maritalStatus,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      email: email ?? this.email,
      villageId: villageId ?? this.villageId,
      villageText: villageText ?? this.villageText,
      addressLine1: addressLine1 ?? this.addressLine1,
      city: city ?? this.city,
      state: state ?? this.state,
      country: country ?? this.country,
      pincode: pincode ?? this.pincode,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
