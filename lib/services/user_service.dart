import '../config/supabase_config.dart';
import '../models/user_model.dart';
import '../models/enums.dart';

/// User management service
class UserService {
  final _client = SupabaseConfig.client;

  /// Get user by ID
  Future<UserModel?> getUserById(String userId) async {
    try {
      final data = await _client.from('users').select().eq('id', userId).single();
      return UserModel.fromJson(data);
    } catch (e) {
      throw Exception('Failed to get user: $e');
    }
  }

  /// Get all approved users
  Future<List<UserModel>> getApprovedUsers() async {
    try {
      final data = await _client
          .from('users')
          .select()
          .eq('status', ApprovalStatus.approved.value)
          .order('created_at', ascending: false);

      return (data as List).map((json) => UserModel.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to get approved users: $e');
    }
  }

  /// Update user role (admin only)
  Future<void> updateUserRole(String userId, UserRole role) async {
    try {
      await _client.from('users').update({'role': role.value}).eq('id', userId);
    } catch (e) {
      throw Exception('Failed to update user role: $e');
    }
  }

  /// Update user status (admin only)
  Future<void> updateUserStatus(String userId, ApprovalStatus status) async {
    try {
      await _client.from('users').update({'status': status.value}).eq('id', userId);
    } catch (e) {
      throw Exception('Failed to update user status: $e');
    }
  }

  /// Update family head flag
  Future<void> updateFamilyHeadFlag(String userId, bool isFamilyHead) async {
    try {
      await _client
          .from('users')
          .update({'is_family_head': isFamilyHead}).eq('id', userId);
    } catch (e) {
      throw Exception('Failed to update family head flag: $e');
    }
  }

  /// Update family head ID
  Future<void> updateFamilyHeadId(String userId, String familyHeadId) async {
    try {
      await _client
          .from('users')
          .update({'family_head_id': familyHeadId}).eq('id', userId);
    } catch (e) {
      throw Exception('Failed to update family head ID: $e');
    }
  }
}
