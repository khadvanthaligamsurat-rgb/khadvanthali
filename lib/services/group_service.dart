import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../models/group_model.dart';

/// Group and group membership management service
class GroupService {
  final _client = SupabaseConfig.client;

  /// Create a new group
  Future<GroupModel> createGroup({
    required String name,
    required String createdBy,
    String? description,
    String? imageUrl,
    bool isDefault = false,
  }) async {
    try {
      final data = await _client
          .from('groups')
          .insert({
            'name': name,
            'description': description,
            'image_url': imageUrl,
            'created_by': createdBy,
            'is_default': isDefault,
          })
          .select()
          .single();

      return GroupModel.fromJson(data);
    } catch (e) {
      throw Exception('Failed to create group: $e');
    }
  }

  /// Get all groups (admin/developer only)
  Future<List<GroupModel>> getAllGroups() async {
    try {
      final data = await _client
          .from('groups')
          .select()
          .order('is_default', ascending: false)
          .order('created_at', ascending: false);

      return (data as List).map((json) => GroupModel.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to get all groups: $e');
    }
  }

  /// Get groups for a specific user
  Future<List<GroupModel>> getUserGroups(String userId) async {
    try {
      final data = await _client
          .from('group_members')
          .select('groups(*)')
          .eq('user_id', userId)
          .order('joined_at', ascending: false);

      return (data as List)
          .map((item) => GroupModel.fromJson(item['groups']))
          .toList();
    } catch (e) {
      throw Exception('Failed to get user groups: $e');
    }
  }

  /// Get group by ID
  Future<GroupModel?> getGroupById(String groupId) async {
    try {
      final data = await _client
          .from('groups')
          .select()
          .eq('id', groupId)
          .single();
      return GroupModel.fromJson(data);
    } catch (e) {
      return null;
    }
  }

  /// Update group details
  Future<void> updateGroup(String groupId, Map<String, dynamic> updates) async {
    try {
      await _client.from('groups').update(updates).eq('id', groupId);
    } catch (e) {
      throw Exception('Failed to update group: $e');
    }
  }

  /// Delete group
  Future<void> deleteGroup(String groupId) async {
    try {
      await _client.from('groups').delete().eq('id', groupId);
    } catch (e) {
      throw Exception('Failed to delete group: $e');
    }
  }

  /// Add user to group
  Future<void> addUserToGroup({
    required String groupId,
    required String userId,
  }) async {
    try {
      await _client.from('group_members').insert({
        'group_id': groupId,
        'user_id': userId,
      });
    } catch (e) {
      throw Exception('Failed to add user to group: $e');
    }
  }

  /// Remove user from group
  Future<void> removeUserFromGroup({
    required String groupId,
    required String userId,
  }) async {
    try {
      await _client
          .from('group_members')
          .delete()
          .eq('group_id', groupId)
          .eq('user_id', userId);
    } catch (e) {
      throw Exception('Failed to remove user from group: $e');
    }
  }

  /// Get group members
  Future<List<Map<String, dynamic>>> getGroupMembers(String groupId) async {
    try {
      final data = await _client
          .from('group_members')
          .select('user_id, users!group_members_user_id_fkey(*), joined_at')
          .eq('group_id', groupId)
          .order('joined_at', ascending: true);

      return (data as List).cast<Map<String, dynamic>>();
    } catch (e) {
      throw Exception('Failed to get group members: $e');
    }
  }

  /// Check if user is in group
  Future<bool> isUserInGroup({
    required String groupId,
    required String userId,
  }) async {
    try {
      final data = await _client
          .from('group_members')
          .select('id')
          .eq('group_id', groupId)
          .eq('user_id', userId)
          .maybeSingle();

      return data != null;
    } catch (e) {
      return false;
    }
  }

  /// Get member count for a group
  Future<int> getGroupMemberCount(String groupId) async {
    try {
      final count = await _client
          .from('group_members')
          .count(CountOption.exact)
          .eq('group_id', groupId);

      return count;
    } catch (e) {
      return 0;
    }
  }

  /// Get default group
  Future<GroupModel?> getDefaultGroup() async {
    try {
      final data = await _client
          .from('groups')
          .select()
          .eq('is_default', true)
          .single();
      return GroupModel.fromJson(data);
    } catch (e) {
      return null;
    }
  }
}
