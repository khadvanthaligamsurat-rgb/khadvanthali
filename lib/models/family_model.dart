import 'enums.dart';

/// Family head registration data model
class FamilyModel {
  final String id;
  final String userId;
  final String fullName;
  final String mobileNumber;
  final DateTime dateOfBirth;
  final String gender;
  final BloodGroup? bloodGroup;
  final String address;
  final String city;
  final String state;
  final String pincode;
  final String nativeVillage;
  final EducationLevel educationLevel;
  final String? degreeName;
  final String profession;
  final MaritalStatus maritalStatus;
  final String? partnerName;
  final DateTime? marriageDate;
  final String? profileImageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  FamilyModel({
    required this.id,
    required this.userId,
    required this.fullName,
    required this.mobileNumber,
    required this.dateOfBirth,
    required this.gender,
    this.bloodGroup,
    required this.address,
    required this.city,
    required this.state,
    required this.pincode,
    required this.nativeVillage,
    required this.educationLevel,
    this.degreeName,
    required this.profession,
    required this.maritalStatus,
    this.partnerName,
    this.marriageDate,
    this.profileImageUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  factory FamilyModel.fromJson(Map<String, dynamic> json) {
    return FamilyModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      fullName: json['full_name'] as String,
      mobileNumber: json['mobile_number'] as String,
      dateOfBirth: DateTime.parse(json['date_of_birth'] as String),
      gender: json['gender'] as String,
      bloodGroup: json['blood_group'] != null
          ? BloodGroup.fromString(json['blood_group'] as String)
          : null,
      address: json['address'] as String,
      city: json['city'] as String,
      state: json['state'] as String,
      pincode: json['pincode'] as String,
      nativeVillage: json['native_village'] as String,
      educationLevel: EducationLevel.fromString(
        json['education_level'] as String,
      ),
      degreeName: json['degree_name'] as String?,
      profession: json['profession'] as String,
      maritalStatus: MaritalStatus.fromString(json['marital_status'] as String),
      partnerName: json['partner_name'] as String?,
      marriageDate: json['marriage_date'] != null
          ? DateTime.parse(json['marriage_date'] as String)
          : null,
      profileImageUrl: json['profile_image_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'full_name': fullName,
      'mobile_number': mobileNumber,
      'date_of_birth': dateOfBirth.toIso8601String().split('T')[0],
      'gender': gender,
      'blood_group': bloodGroup?.value,
      'address': address,
      'city': city,
      'state': state,
      'pincode': pincode,
      'native_village': nativeVillage,
      'education_level': educationLevel.value,
      'degree_name': degreeName,
      'profession': profession,
      'marital_status': maritalStatus.value,
      'partner_name': partnerName,
      'marriage_date': marriageDate?.toIso8601String().split('T')[0],
      'profile_image_url': profileImageUrl,
    };
  }
}
