/// Family position / title within the household
enum FamilyPosition {
  familyHead,
  familyHeadWife,
  son,
  daughter,
  father,
  mother,
  brother,
  sister,
  grandfather,
  grandmother,
  grandson,
  granddaughter,
  uncle,
  aunt,
  nephew,
  niece,
  other;

  String get value {
    switch (this) {
      case FamilyPosition.familyHead:      return 'family_head';
      case FamilyPosition.familyHeadWife:  return 'family_head_wife';
      case FamilyPosition.son:             return 'son';
      case FamilyPosition.daughter:        return 'daughter';
      case FamilyPosition.father:          return 'father';
      case FamilyPosition.mother:          return 'mother';
      case FamilyPosition.brother:         return 'brother';
      case FamilyPosition.sister:          return 'sister';
      case FamilyPosition.grandfather:     return 'grandfather';
      case FamilyPosition.grandmother:     return 'grandmother';
      case FamilyPosition.grandson:        return 'grandson';
      case FamilyPosition.granddaughter:   return 'granddaughter';
      case FamilyPosition.uncle:           return 'uncle';
      case FamilyPosition.aunt:            return 'aunt';
      case FamilyPosition.nephew:          return 'nephew';
      case FamilyPosition.niece:           return 'niece';
      case FamilyPosition.other:           return 'other';
    }
  }

  /// English display name
  String get displayNameEn {
    switch (this) {
      case FamilyPosition.familyHead:      return 'Family Head';
      case FamilyPosition.familyHeadWife:  return 'Family Head\'s Wife';
      case FamilyPosition.son:             return 'Son';
      case FamilyPosition.daughter:        return 'Daughter';
      case FamilyPosition.father:          return 'Father';
      case FamilyPosition.mother:          return 'Mother';
      case FamilyPosition.brother:         return 'Brother';
      case FamilyPosition.sister:          return 'Sister';
      case FamilyPosition.grandfather:     return 'Grandfather';
      case FamilyPosition.grandmother:     return 'Grandmother';
      case FamilyPosition.grandson:        return 'Grandson';
      case FamilyPosition.granddaughter:   return 'Granddaughter';
      case FamilyPosition.uncle:           return 'Uncle';
      case FamilyPosition.aunt:            return 'Aunt';
      case FamilyPosition.nephew:          return 'Nephew';
      case FamilyPosition.niece:           return 'Niece';
      case FamilyPosition.other:           return 'Other';
    }
  }

  /// Gujarati display name
  String get displayNameGu {
    switch (this) {
      case FamilyPosition.familyHead:      return 'ઘરવડો';
      case FamilyPosition.familyHeadWife:  return 'ઘરવડાની પત્ની';
      case FamilyPosition.son:             return 'દીકરો';
      case FamilyPosition.daughter:        return 'દીકરી';
      case FamilyPosition.father:          return 'પિતા';
      case FamilyPosition.mother:          return 'માતા';
      case FamilyPosition.brother:         return 'ભાઈ';
      case FamilyPosition.sister:          return 'બહેન';
      case FamilyPosition.grandfather:     return 'દાદા';
      case FamilyPosition.grandmother:     return 'દાદી';
      case FamilyPosition.grandson:        return 'પૌત્ર';
      case FamilyPosition.granddaughter:   return 'પૌત્રી';
      case FamilyPosition.uncle:           return 'કાકા / મામા';
      case FamilyPosition.aunt:            return 'કાકી / મામી';
      case FamilyPosition.nephew:          return 'ભત્રીજો / ભાણો';
      case FamilyPosition.niece:           return 'ભત્રીજી / ભાણી';
      case FamilyPosition.other:           return 'અન્ય';
    }
  }

  /// Combined label shown in dropdown: "Family Head · ઘરવડો"
  String get label => '$displayNameEn · $displayNameGu';

  static FamilyPosition fromString(String value) {
    return FamilyPosition.values.firstWhere(
      (e) => e.value == value,
      orElse: () => FamilyPosition.other,
    );
  }
}

/// User role hierarchy
enum UserRole {
  developer,
  headAdmin,
  admin,
  user;

  String get value {
    switch (this) {
      case UserRole.developer:
        return 'developer';
      case UserRole.headAdmin:
        return 'head_admin';
      case UserRole.admin:
        return 'admin';
      case UserRole.user:
        return 'user';
    }
  }

  static UserRole fromString(String value) {
    switch (value) {
      case 'developer':
        return UserRole.developer;
      case 'head_admin':
        return UserRole.headAdmin;
      case 'admin':
        return UserRole.admin;
      case 'user':
        return UserRole.user;
      default:
        return UserRole.user;
    }
  }

  /// Check if this role is higher than or equal to another role
  bool isHigherOrEqualTo(UserRole other) {
    return index <= other.index;
  }

  /// Check if this role can manage another role
  bool canManage(UserRole other) {
    return index < other.index;
  }
}

/// User approval status
enum ApprovalStatus {
  pending,
  approved,
  rejected;

  String get value {
    switch (this) {
      case ApprovalStatus.pending:
        return 'pending';
      case ApprovalStatus.approved:
        return 'approved';
      case ApprovalStatus.rejected:
        return 'rejected';
    }
  }

  static ApprovalStatus fromString(String value) {
    switch (value) {
      case 'pending':
        return ApprovalStatus.pending;
      case 'approved':
        return ApprovalStatus.approved;
      case 'rejected':
        return ApprovalStatus.rejected;
      default:
        return ApprovalStatus.pending;
    }
  }
}

/// Education level
enum EducationLevel {
  noStudy,
  school,
  college,
  degree;

  String get value {
    switch (this) {
      case EducationLevel.noStudy:
        return 'no_study';
      case EducationLevel.school:
        return 'school';
      case EducationLevel.college:
        return 'college';
      case EducationLevel.degree:
        return 'degree';
    }
  }

  String get displayName {
    switch (this) {
      case EducationLevel.noStudy:
        return 'No Study';
      case EducationLevel.school:
        return 'School';
      case EducationLevel.college:
        return 'College';
      case EducationLevel.degree:
        return 'Degree';
    }
  }

  static EducationLevel fromString(String value) {
    switch (value) {
      case 'no_study':
        return EducationLevel.noStudy;
      case 'school':
        return EducationLevel.school;
      case 'college':
        return EducationLevel.college;
      case 'degree':
        return EducationLevel.degree;
      default:
        return EducationLevel.noStudy;
    }
  }
}

/// Marital status - simplified to only married and unmarried
enum MaritalStatus {
  unmarried,
  married;

  String get value {
    switch (this) {
      case MaritalStatus.unmarried:
        return 'unmarried';
      case MaritalStatus.married:
        return 'married';
    }
  }

  String get displayName {
    switch (this) {
      case MaritalStatus.unmarried:
        return 'Unmarried';
      case MaritalStatus.married:
        return 'Married';
    }
  }

  static MaritalStatus fromString(String value) {
    switch (value.toLowerCase()) {
      case 'unmarried':
      case 'single':
      case 'divorced':
      case 'widowed':
        return MaritalStatus.unmarried;
      case 'married':
        return MaritalStatus.married;
      default:
        return MaritalStatus.unmarried;
    }
  }
}

/// Blood group
enum BloodGroup {
  aPositive,
  aNegative,
  bPositive,
  bNegative,
  abPositive,
  abNegative,
  oPositive,
  oNegative;

  String get value {
    switch (this) {
      case BloodGroup.aPositive:
        return 'A+';
      case BloodGroup.aNegative:
        return 'A-';
      case BloodGroup.bPositive:
        return 'B+';
      case BloodGroup.bNegative:
        return 'B-';
      case BloodGroup.abPositive:
        return 'AB+';
      case BloodGroup.abNegative:
        return 'AB-';
      case BloodGroup.oPositive:
        return 'O+';
      case BloodGroup.oNegative:
        return 'O-';
    }
  }

  static BloodGroup fromString(String value) {
    switch (value) {
      case 'A+':
        return BloodGroup.aPositive;
      case 'A-':
        return BloodGroup.aNegative;
      case 'B+':
        return BloodGroup.bPositive;
      case 'B-':
        return BloodGroup.bNegative;
      case 'AB+':
        return BloodGroup.abPositive;
      case 'AB-':
        return BloodGroup.abNegative;
      case 'O+':
        return BloodGroup.oPositive;
      case 'O-':
        return BloodGroup.oNegative;
      default:
        return BloodGroup.oPositive;
    }
  }
}

/// Form field type
enum FormFieldType {
  text,
  dropdown,
  boolean,
  file;

  String get value {
    switch (this) {
      case FormFieldType.text:
        return 'text';
      case FormFieldType.dropdown:
        return 'dropdown';
      case FormFieldType.boolean:
        return 'boolean';
      case FormFieldType.file:
        return 'file';
    }
  }

  String get displayName {
    switch (this) {
      case FormFieldType.text:
        return 'Text Input';
      case FormFieldType.dropdown:
        return 'Dropdown';
      case FormFieldType.boolean:
        return 'True/False';
      case FormFieldType.file:
        return 'File Upload';
    }
  }

  static FormFieldType fromString(String value) {
    switch (value) {
      case 'text':
        return FormFieldType.text;
      case 'dropdown':
        return FormFieldType.dropdown;
      case 'boolean':
        return FormFieldType.boolean;
      case 'file':
        return FormFieldType.file;
      default:
        return FormFieldType.text;
    }
  }
}

/// Allowed file type for form uploads
enum FileType {
  pdf,
  image,
  any;

  String get value {
    switch (this) {
      case FileType.pdf:
        return 'pdf';
      case FileType.image:
        return 'image';
      case FileType.any:
        return 'any';
    }
  }

  String get displayName {
    switch (this) {
      case FileType.pdf:
        return 'PDF Only';
      case FileType.image:
        return 'Images Only';
      case FileType.any:
        return 'Any File';
    }
  }

  static FileType fromString(String value) {
    switch (value) {
      case 'pdf':
        return FileType.pdf;
      case 'image':
        return FileType.image;
      case 'any':
        return FileType.any;
      default:
        return FileType.any;
    }
  }
}

/// Group visibility settings
enum GroupVisibility {
  public,
  limited;

  String get value {
    switch (this) {
      case GroupVisibility.public:
        return 'public';
      case GroupVisibility.limited:
        return 'limited';
    }
  }

  String get displayName {
    switch (this) {
      case GroupVisibility.public:
        return 'Public';
      case GroupVisibility.limited:
        return 'Limited';
    }
  }

  String get description {
    switch (this) {
      case GroupVisibility.public:
        return 'Accessible to all users';
      case GroupVisibility.limited:
        return 'Only selected members can access';
    }
  }

  static GroupVisibility fromString(String value) {
    switch (value) {
      case 'public':
        return GroupVisibility.public;
      case 'limited':
        return GroupVisibility.limited;
      default:
        return GroupVisibility.public;
    }
  }
}

/// Group permission types for content control
enum GroupPermissionType {
  messages,
  video,
  files,
  media; // All media types

  String get value {
    switch (this) {
      case GroupPermissionType.messages:
        return 'messages';
      case GroupPermissionType.video:
        return 'video';
      case GroupPermissionType.files:
        return 'files';
      case GroupPermissionType.media:
        return 'media';
    }
  }

  String get displayName {
    switch (this) {
      case GroupPermissionType.messages:
        return 'Messages';
      case GroupPermissionType.video:
        return 'Video';
      case GroupPermissionType.files:
        return 'Files';
      case GroupPermissionType.media:
        return 'All Media';
    }
  }

  String get description {
    switch (this) {
      case GroupPermissionType.messages:
        return 'Text messages only';
      case GroupPermissionType.video:
        return 'Video files only';
      case GroupPermissionType.files:
        return 'Document files only';
      case GroupPermissionType.media:
        return 'Images, videos, and files';
    }
  }

  static GroupPermissionType fromString(String value) {
    switch (value) {
      case 'messages':
        return GroupPermissionType.messages;
      case 'video':
        return GroupPermissionType.video;
      case 'files':
        return GroupPermissionType.files;
      case 'media':
        return GroupPermissionType.media;
      default:
        return GroupPermissionType.messages;
    }
  }
}

/// Group member roles
enum GroupMemberRole {
  admin,
  member,
  restricted;

  String get value {
    switch (this) {
      case GroupMemberRole.admin:
        return 'admin';
      case GroupMemberRole.member:
        return 'member';
      case GroupMemberRole.restricted:
        return 'restricted';
    }
  }

  String get displayName {
    switch (this) {
      case GroupMemberRole.admin:
        return 'Admin';
      case GroupMemberRole.member:
        return 'Member';
      case GroupMemberRole.restricted:
        return 'Restricted';
    }
  }

  String get description {
    switch (this) {
      case GroupMemberRole.admin:
        return 'Full control over group settings';
      case GroupMemberRole.member:
        return 'Normal group member';
      case GroupMemberRole.restricted:
        return 'Read-only access';
    }
  }

  static GroupMemberRole fromString(String value) {
    switch (value) {
      case 'admin':
        return GroupMemberRole.admin;
      case 'member':
        return GroupMemberRole.member;
      case 'restricted':
        return GroupMemberRole.restricted;
      default:
        return GroupMemberRole.member;
    }
  }
}
