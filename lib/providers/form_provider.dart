import 'package:flutter/foundation.dart';
import '../models/form_model.dart';
import '../models/form_field_model.dart';
import '../services/form_service.dart';

/// Dynamic form builder and response provider
class FormProvider with ChangeNotifier {
  final FormService _formService = FormService();

  List<FormModel> _forms = [];
  FormModel? _selectedForm;
  List<FormFieldModel> _formFields = [];
  List<Map<String, dynamic>> _formResponses = [];
  bool _isLoading = false;
  String? _error;

  List<FormModel> get forms => _forms;
  FormModel? get selectedForm => _selectedForm;
  List<FormFieldModel> get formFields => _formFields;
  List<Map<String, dynamic>> get formResponses => _formResponses;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Create a new form
  Future<bool> createForm({
    required String title,
    required String createdBy,
    String? description,
  }) async {
    _error = null;
    try {
      final newForm = await _formService.createForm(
        title: title,
        createdBy: createdBy,
        description: description,
      );

      // Add to list
      _forms.insert(0, newForm);

      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Add field to form
  Future<bool> addFormField({
    required String formId,
    required Map<String, dynamic> fieldData,
  }) async {
    _error = null;
    try {
      final newField = await _formService.addFormField(
        formId: formId,
        fieldData: fieldData,
      );

      // Add to fields list if viewing this form
      if (_selectedForm?.id == formId) {
        _formFields.add(newField);
      }

      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Load all forms
  Future<void> loadForms() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _forms = await _formService.getAllForms();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load form with fields
  Future<void> loadFormWithFields(String formId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _formService.getFormWithFields(formId);

      if (data != null) {
        _selectedForm = data['form'] as FormModel;
        _formFields = data['fields'] as List<FormFieldModel>;
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Update form
  Future<bool> updateForm(
    String formId,
    Map<String, dynamic> updates,
  ) async {
    _error = null;
    try {
      await _formService.updateForm(formId, updates);

      // Refresh selected form if it's the same
      if (_selectedForm?.id == formId) {
        await loadFormWithFields(formId);
      }

      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Update form field
  Future<bool> updateFormField(
    String fieldId,
    Map<String, dynamic> updates,
  ) async {
    _error = null;
    try {
      await _formService.updateFormField(fieldId, updates);

      // Refresh form fields if viewing this form
      if (_selectedForm != null) {
        await loadFormWithFields(_selectedForm!.id);
      }

      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Delete form field
  Future<bool> deleteFormField(String fieldId) async {
    _error = null;
    try {
      await _formService.deleteFormField(fieldId);

      // Remove from local list
      _formFields.removeWhere((f) => f.id == fieldId);

      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Delete form
  Future<bool> deleteForm(String formId) async {
    _error = null;
    try {
      await _formService.deleteForm(formId);

      // Remove from list
      _forms.removeWhere((f) => f.id == formId);

      // Clear selected form if it was deleted
      if (_selectedForm?.id == formId) {
        _selectedForm = null;
        _formFields = [];
      }

      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Submit form response
  Future<bool> submitFormResponse({
    required String formId,
    required String userId,
    required List<Map<String, dynamic>> fieldValues,
  }) async {
    _error = null;
    try {
      await _formService.submitFormResponse(
        formId: formId,
        userId: userId,
        fieldValues: fieldValues,
      );

      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Load form responses
  Future<void> loadFormResponses(String formId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _formResponses = await _formService.getFormResponses(formId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Get user's response for a form
  Future<Map<String, dynamic>?> getUserFormResponse({
    required String formId,
    required String userId,
  }) async {
    try {
      return await _formService.getUserFormResponse(
        formId: formId,
        userId: userId,
      );
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  /// Reorder form fields
  Future<bool> reorderFormFields(
    String formId,
    List<Map<String, dynamic>> fieldOrders,
  ) async {
    _error = null;
    try {
      await _formService.reorderFormFields(formId, fieldOrders);

      // Refresh form fields
      if (_selectedForm?.id == formId) {
        await loadFormWithFields(formId);
      }

      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Clear selected form
  void clearSelectedForm() {
    _selectedForm = null;
    _formFields = [];
    _formResponses = [];
    notifyListeners();
  }
}
