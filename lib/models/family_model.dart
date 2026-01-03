import 'enums.dart';

/// Family head registration data model
class FamilyModel {
  final String id;
  final String userId;
  final String email;
  final String firstName;
  final String surname;
  final DateTime dateOfBirth;
  final String fatherName;
  final String motherName;
  final String mobileNumber;
  final String address;
  final BloodGroup bloodGroup;
  final String profession;
  final EducationLevel educationLevel;
  final String? degreeName;
  final MaritalStatus maritalStatus;
  final String? partnerFirstName;
  final String? partnerSurname;
  final DateTime? partnerDob;
  final String? partnerFatherName;
  final String? partnerMotherName;
  final String? partnerMobile;
  final BloodGroup? partnerBloodGroup;
  final String? partnerProfession;
  final EducationLevel? partnerEducationLevel;
  final String? partnerDegreeName;
  final String? profileImageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  FamilyModel({
    required this.id,
    required this.userId,
    required this.email,
    required this.firstName,
    required this.surname,
    required this.dateOfBirth,
    required this.fatherName,
    required this.motherName,
    required this.mobileNumber,
    required this.address,
    required this.bloodGroup,
    required this.profession,
    required this.educationLevel,
    this.degreeName,
    required this.maritalStatus,
    this.partnerFirstName,
    this.partnerSurname,
    this.partnerDob,
    this.partnerFatherName,
    this.partnerMotherName,
    this.partnerMobile,
    this.partnerBloodGroup,
    this.partnerProfession,
    this.partnerEducationLevel,
    this.partnerDegreeName,
    this.profileImageUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  factory FamilyModel.fromJson(Map<String, dynamic> json) {
    return FamilyModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      email: json['email'] as String,
      firstName: json['first_name'] as String,
      surname: json['surname'] as String,
      dateOfBirth: DateTime.parse(json['date_of_birth'] as String),
      fatherName: json['father_name'] as String,
      motherName: json['mother_name'] as String,
      mobileNumber: json['mobile_number'] as String,
      address: json['address'] as String,
      bloodGroup: BloodGroup.fromString(json['blood_group'] as String),
      profession: json['profession'] as String,
      educationLevel:
          EducationLevel.fromString(json['education_level'] as String),
      degreeName: json['degree_name'] as String?,
      maritalStatus:
          MaritalStatus.fromString(json['marital_status'] as String),
      partnerFirstName: json['partner_first_name'] as String?,
      partnerSurname: json['partner_surname'] as String?,
      partnerDob: json['partner_dob'] != null
          ? DateTime.parse(json['partner_dob'] as String)
          : null,
      partnerFatherName: json['partner_father_name'] as String?,
      partnerMotherName: json['partner_mother_name'] as String?,
      partnerMobile: json['partner_mobile'] as String?,
      partnerBloodGroup: json['partner_blood_group'] != null
          ? BloodGroup.fromString(json['partner_blood_group'] as String)
          : null,
      partnerProfession: json['partner_profession'] as String?,
      partnerEducationLevel: json['partner_education_level'] != null
          ? EducationLevel.fromString(json['partner_education_level'] as String)
          : null,
      partnerDegreeName: json['partner_degree_name'] as String?,
      profileImageUrl: json['profile_image_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'email': email,
      'first_name': firstName,
      'surname': surname,
      'date_of_birth': dateOfBirth.toIso8601String().split('T')[0],
      'father_name': fatherName,
      'mother_name': motherName,
      'mobile_number': mobileNumber,
      'address': address,
      'blood_group': bloodGroup.value,
      'profession': profession,
      'education_level': educationLevel.value,
      'degree_name': degreeName,
      'marital_status': maritalStatus.value,
      'partner_first_name': partnerFirstName,
      'partner_surname': partnerSurname,
      'partner_dob': partnerDob?.toIso8601String().split('T')[0],
      'partner_father_name': partnerFatherName,
      'partner_mother_name': partnerMotherName,
      'partner_mobile': partnerMobile,
      'partner_blood_group': partnerBloodGroup?.value,
      'partner_profession': partnerProfession,
      'partner_education_level': partnerEducationLevel?.value,
      'partner_degree_name': partnerDegreeName,
      'profile_image_url': profileImageUrl,
    };
  }

  String get fullName => '$firstName $surname';

  String? get partnerFullName =>
      partnerFirstName != null && partnerSurname != null
          ? '$partnerFirstName $partnerSurname'
          : null;
}
