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

/// Marital status
enum MaritalStatus {
  single,
  married,
  divorced,
  widowed;

  String get value {
    switch (this) {
      case MaritalStatus.single:
        return 'single';
      case MaritalStatus.married:
        return 'married';
      case MaritalStatus.divorced:
        return 'divorced';
      case MaritalStatus.widowed:
        return 'widowed';
    }
  }

  String get displayName {
    switch (this) {
      case MaritalStatus.single:
        return 'Single';
      case MaritalStatus.married:
        return 'Married';
      case MaritalStatus.divorced:
        return 'Divorced';
      case MaritalStatus.widowed:
        return 'Widowed';
    }
  }

  static MaritalStatus fromString(String value) {
    switch (value) {
      case 'single':
        return MaritalStatus.single;
      case 'married':
        return MaritalStatus.married;
      case 'divorced':
        return MaritalStatus.divorced;
      case 'widowed':
        return MaritalStatus.widowed;
      default:
        return MaritalStatus.single;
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
