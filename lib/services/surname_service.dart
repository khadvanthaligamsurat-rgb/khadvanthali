import '../config/supabase_config.dart';
import '../models/surname_model.dart';
import '../models/surname_request_model.dart';

class SurnameService {
  final _client = SupabaseConfig.client;

  Future<List<SurnameModel>> getActiveSurnames() async {
    try {
      final data = await _client
          .from('surnames')
          .select()
          .eq('is_active', true)
          .order('name_en');
      return (data as List).map((j) => SurnameModel.fromJson(j)).toList();
    } catch (e) {
      throw Exception('Failed to load surnames: $e');
    }
  }

  Future<List<SurnameRequestModel>> getPendingRequests() async {
    try {
      final data = await _client
          .from('surname_requests')
          .select()
          .eq('status', 'pending')
          .order('created_at');
      return (data as List).map((j) => SurnameRequestModel.fromJson(j)).toList();
    } catch (e) {
      throw Exception('Failed to load surname requests: $e');
    }
  }

  Future<List<SurnameRequestModel>> getAllRequests() async {
    try {
      final data = await _client
          .from('surname_requests')
          .select()
          .order('created_at', ascending: false);
      return (data as List).map((j) => SurnameRequestModel.fromJson(j)).toList();
    } catch (e) {
      throw Exception('Failed to load surname requests: $e');
    }
  }

  Future<void> submitRequest({
    required String requestedByUserId,
    required String requestType,
    String? existingSurnameId,
    required String proposedNameEn,
    String? proposedNameGu,
  }) async {
    try {
      await _client.from('surname_requests').insert({
        'requested_by_user_id': requestedByUserId,
        'request_type': requestType,
        'existing_surname_id': existingSurnameId,
        'proposed_name_en': proposedNameEn,
        'proposed_name_gu': proposedNameGu,
        'status': 'pending',
      });
    } catch (e) {
      throw Exception('Failed to submit surname request: $e');
    }
  }

  Future<void> approveRequest(String requestId, String reviewerId) async {
    try {
      final request = await _client
          .from('surname_requests')
          .select()
          .eq('id', requestId)
          .single();

      if (request['request_type'] == 'add_new') {
        await _client.from('surnames').insert({
          'name_en': request['proposed_name_en'],
          'name_gu': request['proposed_name_gu'],
          'is_active': true,
        });
      } else {
        if (request['existing_surname_id'] != null) {
          await _client.from('surnames').update({
            'name_en': request['proposed_name_en'],
            'name_gu': request['proposed_name_gu'],
          }).eq('id', request['existing_surname_id']);
        }
      }

      await _client.from('surname_requests').update({
        'status': 'approved',
        'reviewed_by': reviewerId,
        'reviewed_at': DateTime.now().toIso8601String(),
      }).eq('id', requestId);
    } catch (e) {
      throw Exception('Failed to approve surname request: $e');
    }
  }

  Future<void> rejectRequest(String requestId, String reviewerId, String? note) async {
    try {
      await _client.from('surname_requests').update({
        'status': 'rejected',
        'reviewed_by': reviewerId,
        'reviewed_at': DateTime.now().toIso8601String(),
        'admin_note': note,
      }).eq('id', requestId);
    } catch (e) {
      throw Exception('Failed to reject surname request: $e');
    }
  }

  Future<void> addSurname({
    required String nameEn,
    String? nameGu,
    required String adminId,
  }) async {
    try {
      await _client.from('surnames').insert({
        'name_en': nameEn,
        'name_gu': nameGu,
        'is_active': true,
      });

      await _client.from('surname_requests').insert({
        'requested_by_user_id': adminId,
        'request_type': 'add_new',
        'proposed_name_en': nameEn,
        'proposed_name_gu': nameGu,
        'status': 'approved',
        'reviewed_by': adminId,
        'reviewed_at': DateTime.now().toIso8601String(),
        'admin_note': 'Added directly by Admin',
      });
    } catch (e) {
      throw Exception('Failed to add surname: $e');
    }
  }

  Future<void> updateSurname({
    required String id,
    required String nameEn,
    String? nameGu,
  }) async {
    try {
      await _client.from('surnames').update({
        'name_en': nameEn,
        'name_gu': nameGu,
      }).eq('id', id);
    } catch (e) {
      throw Exception('Failed to update surname: $e');
    }
  }

  Future<void> deleteSurname(String id) async {
    try {
      // Try hard delete first
      await _client.from('surnames').delete().eq('id', id);
    } catch (e) {
      // Fallback to soft delete
      try {
        await _client.from('surnames').update({'is_active': false}).eq('id', id);
      } catch (_) {
        throw Exception('Failed to delete or deactivate surname: $e');
      }
    }
  }
}
