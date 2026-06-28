class SubjectResult {
  final String subject;
  final int? marksObtained;
  final int? totalMarks;
  final String? grade;

  const SubjectResult({
    required this.subject,
    this.marksObtained,
    this.totalMarks,
    this.grade,
  });

  factory SubjectResult.fromJson(Map<String, dynamic> json) {
    return SubjectResult(
      subject: json['subject'] as String,
      marksObtained: json['marks_obtained'] as int?,
      totalMarks: json['total_marks'] as int?,
      grade: json['grade'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'subject': subject,
      'marks_obtained': marksObtained,
      'total_marks': totalMarks,
      'grade': grade,
    };
  }

  SubjectResult copyWith({
    String? subject,
    int? marksObtained,
    int? totalMarks,
    String? grade,
  }) {
    return SubjectResult(
      subject: subject ?? this.subject,
      marksObtained: marksObtained ?? this.marksObtained,
      totalMarks: totalMarks ?? this.totalMarks,
      grade: grade ?? this.grade,
    );
  }
}

class ResultModel {
  final String id;
  final String studentName;
  final String? studentUserId;
  final String standard;
  final int year;
  final String? schoolName;
  final List<SubjectResult> subjects;
  final double? percentage;
  final String? grade;
  final int? rank;
  final String? imageUrl;
  final Map<String, dynamic>? extractedData;
  final bool isPublic;
  final bool isVerified;
  final String uploadedById;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ResultModel({
    required this.id,
    required this.studentName,
    this.studentUserId,
    required this.standard,
    required this.year,
    this.schoolName,
    this.subjects = const [],
    this.percentage,
    this.grade,
    this.rank,
    this.imageUrl,
    this.extractedData,
    this.isPublic = true,
    this.isVerified = false,
    required this.uploadedById,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ResultModel.fromJson(Map<String, dynamic> json) {
    final rawSubjects = json['subjects'];
    List<SubjectResult> subjects = [];
    if (rawSubjects != null) {
      if (rawSubjects is List) {
        subjects = rawSubjects
            .map((s) => SubjectResult.fromJson(s as Map<String, dynamic>))
            .toList();
      }
    }

    return ResultModel(
      id: json['id'] as String,
      studentName: json['student_name'] as String,
      studentUserId: json['student_user_id'] as String?,
      standard: json['standard'] as String,
      year: json['year'] as int,
      schoolName: json['school_name'] as String?,
      subjects: subjects,
      percentage: (json['percentage'] as num?)?.toDouble(),
      grade: json['grade'] as String?,
      rank: json['rank'] as int?,
      imageUrl: json['image_url'] as String?,
      extractedData: json['extracted_data'] as Map<String, dynamic>?,
      isPublic: json['is_public'] as bool? ?? true,
      isVerified: json['is_verified'] as bool? ?? false,
      uploadedById: json['uploaded_by_id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'student_name': studentName,
      'student_user_id': studentUserId,
      'standard': standard,
      'year': year,
      'school_name': schoolName,
      'subjects': subjects.map((s) => s.toJson()).toList(),
      'percentage': percentage,
      'grade': grade,
      'rank': rank,
      'image_url': imageUrl,
      'extracted_data': extractedData,
      'is_public': isPublic,
      'is_verified': isVerified,
      'uploaded_by_id': uploadedById,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  ResultModel copyWith({
    String? id,
    String? studentName,
    String? studentUserId,
    String? standard,
    int? year,
    String? schoolName,
    List<SubjectResult>? subjects,
    double? percentage,
    String? grade,
    int? rank,
    String? imageUrl,
    Map<String, dynamic>? extractedData,
    bool? isPublic,
    bool? isVerified,
    String? uploadedById,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ResultModel(
      id: id ?? this.id,
      studentName: studentName ?? this.studentName,
      studentUserId: studentUserId ?? this.studentUserId,
      standard: standard ?? this.standard,
      year: year ?? this.year,
      schoolName: schoolName ?? this.schoolName,
      subjects: subjects ?? this.subjects,
      percentage: percentage ?? this.percentage,
      grade: grade ?? this.grade,
      rank: rank ?? this.rank,
      imageUrl: imageUrl ?? this.imageUrl,
      extractedData: extractedData ?? this.extractedData,
      isPublic: isPublic ?? this.isPublic,
      isVerified: isVerified ?? this.isVerified,
      uploadedById: uploadedById ?? this.uploadedById,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
