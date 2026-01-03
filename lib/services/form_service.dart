import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../models/form_model.dart';
import '../models/form_field_model.dart';

/// Dynamic form builder and response management service
class FormService {
  final _client = SupabaseConfig.client;

  /// Create a new form
  Future<FormModel> createForm({
    required String title,
    required String createdBy,
    String? description,
  }) async {
    try {
      final data = await _client
          .from('forms')
          .insert({
            'title': title,
            'description': description,
            'created_by': createdBy,
          })
          .select()
          .single();

      return FormModel.fromJson(data);
    } catch (e) {
      throw Exception('Failed to create form: $e');
    }
  }

  /// Add field to form
  Future<FormFieldModel> addFormField({
    required String formId,
    required Map<String, dynamic> fieldData,
  }) async {
    try {
      final data = await _client
          .from('form_fields')
          .insert({...fieldData, 'form_id': formId})
          .select()
          .single();

      return FormFieldModel.fromJson(data);
    } catch (e) {
      throw Exception('Failed to add form field: $e');
    }
  }

  /// Get all forms
  Future<List<FormModel>> getAllForms() async {
    try {
      final data = await _client
          .from('forms')
          .select()
          .order('created_at', ascending: false);

      return (data as List).map((json) => FormModel.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to get forms: $e');
    }
  }

  /// Get form by ID with fields
  Future<Map<String, dynamic>?> getFormWithFields(String formId) async {
    try {
      // Get form
      final formData = await _client
          .from('forms')
          .select()
          .eq('id', formId)
          .single();

      // Get fields
      final fieldsData = await _client
          .from('form_fields')
          .select()
          .eq('form_id', formId)
          .order('field_order', ascending: true);

      return {
        'form': FormModel.fromJson(formData),
        'fields': (fieldsData as List)
            .map((json) => FormFieldModel.fromJson(json))
            .toList(),
      };
    } catch (e) {
      return null;
    }
  }

  /// Update form
  Future<void> updateForm(String formId, Map<String, dynamic> updates) async {
    try {
      await _client.from('forms').update(updates).eq('id', formId);
    } catch (e) {
      throw Exception('Failed to update form: $e');
    }
  }

  /// Update form field
  Future<void> updateFormField(
    String fieldId,
    Map<String, dynamic> updates,
  ) async {
    try {
      await _client.from('form_fields').update(updates).eq('id', fieldId);
    } catch (e) {
      throw Exception('Failed to update form field: $e');
    }
  }

  /// Delete form field
  Future<void> deleteFormField(String fieldId) async {
    try {
      await _client.from('form_fields').delete().eq('id', fieldId);
    } catch (e) {
      throw Exception('Failed to delete form field: $e');
    }
  }

  /// Delete form
  Future<void> deleteForm(String formId) async {
    try {
      await _client.from('forms').delete().eq('id', formId);
    } catch (e) {
      throw Exception('Failed to delete form: $e');
    }
  }

  /// Submit form response
  Future<String> submitFormResponse({
    required String formId,
    required String userId,
    required List<Map<String, dynamic>> fieldValues,
  }) async {
    try {
      // Create response record
      final responseData = await _client
          .from('form_responses')
          .insert({'form_id': formId, 'user_id': userId})
          .select()
          .single();

      final responseId = responseData['id'] as String;

      // Insert all field values
      final valuesToInsert = fieldValues.map(
        (fv) => {
          'response_id': responseId,
          'field_id': fv['field_id'],
          'value': fv['value'],
        },
      );

      await _client.from('form_response_values').insert(valuesToInsert);

      return responseId;
    } catch (e) {
      throw Exception('Failed to submit form response: $e');
    }
  }

  /// Get all responses for a form
  Future<List<Map<String, dynamic>>> getFormResponses(String formId) async {
    try {
      final data = await _client
          .from('form_responses')
          .select('''
            *,
            user:users!form_responses_user_id_fkey(id, email, full_name),
            values:form_response_values(
              *,
              field:form_fields!form_response_values_field_id_fkey(*)
            )
          ''')
          .eq('form_id', formId)
          .order('submitted_at', ascending: false);

      return (data as List).cast<Map<String, dynamic>>();
    } catch (e) {
      throw Exception('Failed to get form responses: $e');
    }
  }

  /// Get user's response for a form
  Future<Map<String, dynamic>?> getUserFormResponse({
    required String formId,
    required String userId,
  }) async {
    try {
      final data = await _client
          .from('form_responses')
          .select('''
            *,
            values:form_response_values(
              *,
              field:form_fields!form_response_values_field_id_fkey(*)
            )
          ''')
          .eq('form_id', formId)
          .eq('user_id', userId)
          .maybeSingle();

      return data;
    } catch (e) {
      return null;
    }
  }

  /// Get response count for a form
  Future<int> getFormResponseCount(String formId) async {
    try {
      final count = await _client
          .from('form_responses')
          .count(CountOption.exact)
          .eq('form_id', formId);

      return count;
    } catch (e) {
      return 0;
    }
  }

  /// Delete form response
  Future<void> deleteFormResponse(String responseId) async {
    try {
      await _client.from('form_responses').delete().eq('id', responseId);
    } catch (e) {
      throw Exception('Failed to delete form response: $e');
    }
  }

  /// Reorder form fields
  Future<void> reorderFormFields(
    String formId,
    List<Map<String, dynamic>> fieldOrders,
  ) async {
    try {
      // fieldOrders should be: [{'id': 'field_id', 'order': 1}, ...]
      for (final fo in fieldOrders) {
        await _client
            .from('form_fields')
            .update({'field_order': fo['order']})
            .eq('id', fo['id']);
      }
    } catch (e) {
      throw Exception('Failed to reorder form fields: $e');
    }
  }
}
