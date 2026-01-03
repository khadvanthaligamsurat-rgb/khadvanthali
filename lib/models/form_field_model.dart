import 'enums.dart';

/// Dynamic form field model
class FormFieldModel {
  final String id;
  final String formId;
  final String fieldLabel;
  final FormFieldType fieldType;
  final bool isRequired;
  final List<String>? dropdownOptions;
  final FileType? allowedFileType;
  final int fieldOrder;
  final DateTime createdAt;

  FormFieldModel({
    required this.id,
    required this.formId,
    required this.fieldLabel,
    required this.fieldType,
    required this.isRequired,
    this.dropdownOptions,
    this.allowedFileType,
    required this.fieldOrder,
    required this.createdAt,
  });

  factory FormFieldModel.fromJson(Map<String, dynamic> json) {
    return FormFieldModel(
      id: json['id'] as String,
      formId: json['form_id'] as String,
      fieldLabel: json['field_label'] as String,
      fieldType: FormFieldType.fromString(json['field_type'] as String),
      isRequired: json['is_required'] as bool,
      dropdownOptions: json['dropdown_options'] != null
          ? List<String>.from(json['dropdown_options'] as List)
          : null,
      allowedFileType: json['allowed_file_type'] != null
          ? FileType.fromString(json['allowed_file_type'] as String)
          : null,
      fieldOrder: json['field_order'] as int,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'form_id': formId,
      'field_label': fieldLabel,
      'field_type': fieldType.value,
      'is_required': isRequired,
      'dropdown_options': dropdownOptions,
      'allowed_file_type': allowedFileType?.value,
      'field_order': fieldOrder,
    };
  }
}
