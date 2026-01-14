import '../config/supabase_config.dart';
import '../models/family_model.dart';
import '../models/family_member_model.dart';

/// Family management service
class FamilyService {
  final _client = SupabaseConfig.client;

  /// Create family head record
  Future<FamilyModel> createFamily(Map<String, dynamic> familyData) async {
    try {
      // Insert into families table
      final data = await _client
          .from('families')
          .insert(familyData)
          .select()
          .single();

      // Mark user as family head in users table
      await markUserAsFamilyHead(familyData['user_id'] as String);

      return FamilyModel.fromJson(data);
    } catch (e) {
      throw Exception('Failed to create family: $e');
    }
  }

  /// Get family by user ID
  Future<FamilyModel?> getFamilyByUserId(String userId) async {
    try {
      final data = await _client
          .from('families')
          .select()
          .eq('user_id', userId)
          .single();
      return FamilyModel.fromJson(data);
    } catch (e) {
      return null;
    }
  }

  /// Update family data
  Future<void> updateFamily(
    String familyId,
    Map<String, dynamic> updates,
  ) async {
    try {
      await _client.from('families').update(updates).eq('id', familyId);
    } catch (e) {
      throw Exception('Failed to update family: $e');
    }
  }

  /// Add family member
  Future<FamilyMemberModel> addFamilyMember(
    Map<String, dynamic> memberData,
  ) async {
    try {
      final data = await _client
          .from('family_members')
          .insert(memberData)
          .select()
          .single();
      return FamilyMemberModel.fromJson(data);
    } catch (e) {
      throw Exception('Failed to add family member: $e');
    }
  }

  /// Get all family members for a family head
  Future<List<FamilyMemberModel>> getFamilyMembers(String familyHeadId) async {
    try {
      final data = await _client
          .from('family_members')
          .select()
          .eq('family_head_id', familyHeadId)
          .order('created_at', ascending: true);

      return (data as List)
          .map((json) => FamilyMemberModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to get family members: $e');
    }
  }

  /// Update family member
  Future<void> updateFamilyMember(
    String memberId,
    Map<String, dynamic> updates,
  ) async {
    try {
      await _client.from('family_members').update(updates).eq('id', memberId);
    } catch (e) {
      throw Exception('Failed to update family member: $e');
    }
  }

  /// Delete family member
  Future<void> deleteFamilyMember(String memberId) async {
    try {
      await _client.from('family_members').delete().eq('id', memberId);
    } catch (e) {
      throw Exception('Failed to delete family member: $e');
    }
  }

  /// Get family member by email
  Future<FamilyMemberModel?> getFamilyMemberByEmail(String email) async {
    try {
      final data = await _client
          .from('family_members')
          .select()
          .eq('email', email)
          .single();
      return FamilyMemberModel.fromJson(data);
    } catch (e) {
      return null;
    }
  }

  /// Check if email is available (not in users or family_members)
  Future<bool> isEmailAvailable(String email) async {
    try {
      // Check users table
      final userExists = await _client
          .from('users')
          .select('id')
          .eq('email', email)
          .maybeSingle();

      if (userExists != null) return false;

      // Check family_members table
      final memberExists = await _client
          .from('family_members')
          .select('id')
          .eq('email', email)
          .maybeSingle();

      return memberExists == null;
    } catch (e) {
      // On error, assume email is not available to be safe
      return false;
    }
  }

  /// Mark user as family head in users table
  Future<void> markUserAsFamilyHead(String userId) async {
    try {
      await _client
          .from('users')
          .update({'is_family_head': true})
          .eq('id', userId);
    } catch (e) {
      throw Exception('Failed to mark user as family head: $e');
    }
  }
}
