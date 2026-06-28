import '../config/supabase_config.dart';
import '../models/village_model.dart';
import '../models/village_request_model.dart';

class VillageService {
  final _client = SupabaseConfig.client;

  Future<List<VillageModel>> getActiveVillages() async {
    try {
      final data = await _client
          .from('villages')
          .select()
          .eq('is_active', true)
          .order('name_en');
      return (data as List).map((j) => VillageModel.fromJson(j)).toList();
    } catch (e) {
      throw Exception('Failed to load villages: $e');
    }
  }

  Future<List<VillageRequestModel>> getPendingRequests() async {
    try {
      final data = await _client
          .from('village_requests')
          .select()
          .eq('status', 'pending')
          .order('created_at');
      return (data as List).map((j) => VillageRequestModel.fromJson(j)).toList();
    } catch (e) {
      throw Exception('Failed to load village requests: $e');
    }
  }

  Future<List<VillageRequestModel>> getAllRequests() async {
    try {
      final data = await _client
          .from('village_requests')
          .select()
          .order('created_at', ascending: false);
      return (data as List).map((j) => VillageRequestModel.fromJson(j)).toList();
    } catch (e) {
      throw Exception('Failed to load village requests: $e');
    }
  }

  Future<void> submitRequest({
    required String requestedByUserId,
    required String proposedNameEn,
    String? proposedNameGu,
    String? district,
  }) async {
    try {
      await _client.from('village_requests').insert({
        'requested_by_user_id': requestedByUserId,
        'proposed_name_en': proposedNameEn,
        'proposed_name_gu': proposedNameGu,
        'district': district,
        'status': 'pending',
      });
    } catch (e) {
      throw Exception('Failed to submit village request: $e');
    }
  }

  Future<void> approveRequest(String requestId, String reviewerId) async {
    try {
      final request = await _client
          .from('village_requests')
          .select()
          .eq('id', requestId)
          .single();

      await _client.from('villages').insert({
        'name_en': request['proposed_name_en'],
        'name_gu': request['proposed_name_gu'],
        'district': request['district'],
        'is_active': true,
      });

      await _client.from('village_requests').update({
        'status': 'approved',
        'reviewed_by': reviewerId,
        'reviewed_at': DateTime.now().toIso8601String(),
      }).eq('id', requestId);
    } catch (e) {
      throw Exception('Failed to approve village request: $e');
    }
  }

  Future<void> rejectRequest(String requestId, String reviewerId, String? note) async {
    try {
      await _client.from('village_requests').update({
        'status': 'rejected',
        'reviewed_by': reviewerId,
        'reviewed_at': DateTime.now().toIso8601String(),
        'admin_note': note,
      }).eq('id', requestId);
    } catch (e) {
      throw Exception('Failed to reject village request: $e');
    }
  }

  Future<void> addVillage({
    required String nameEn,
    String? nameGu,
    String? district,
    required String adminId,
  }) async {
    try {
      await _client.from('villages').insert({
        'name_en': nameEn,
        'name_gu': nameGu,
        'district': district,
        'is_active': true,
      });

      await _client.from('village_requests').insert({
        'requested_by_user_id': adminId,
        'proposed_name_en': nameEn,
        'proposed_name_gu': nameGu,
        'district': district,
        'status': 'approved',
        'reviewed_by': adminId,
        'reviewed_at': DateTime.now().toIso8601String(),
        'admin_note': 'Added directly by Admin',
      });
    } catch (e) {
      throw Exception('Failed to add village: $e');
    }
  }

  Future<void> updateVillage({
    required String id,
    required String nameEn,
    String? nameGu,
    String? district,
  }) async {
    try {
      await _client.from('villages').update({
        'name_en': nameEn,
        'name_gu': nameGu,
        'district': district,
      }).eq('id', id);
    } catch (e) {
      throw Exception('Failed to update village: $e');
    }
  }

  Future<void> deleteVillage(String id) async {
    try {
      // Try hard delete first
      await _client.from('villages').delete().eq('id', id);
    } catch (e) {
      // Fallback to soft delete
      try {
        await _client.from('villages').update({'is_active': false}).eq('id', id);
      } catch (_) {
        throw Exception('Failed to delete or deactivate village: $e');
      }
    }
  }
}
