import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';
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
      // 1. Create the group
      final groupData = await _client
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

      final group = GroupModel.fromJson(groupData);

      // 2. Add creator as a member automatically
      await addUserToGroup(groupId: group.id, userId: createdBy);

      // 3. Initialize default permissions
      await _initializeGroupPermissions(group.id);

      return group;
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
    String role = 'member',
  }) async {
    try {
      await _client.from('group_members').insert({
        'group_id': groupId,
        'user_id': userId,
        'role': role,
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
          .select(
            'user_id, role, users!group_members_user_id_fkey(*), joined_at',
          )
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

  /// Get user profile (for global role check)
  Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    try {
      final data = await _client
          .from('users')
          .select()
          .eq('id', userId)
          .maybeSingle();
      return data;
    } catch (e) {
      return null;
    }
  }

  // =====================================================
  // GROUP CONTROL SYSTEM METHODS
  // =====================================================

  /// Create group with visibility and initial members
  Future<GroupModel> createGroupWithVisibility({
    required String name,
    required String createdBy,
    required String visibility, // 'public' or 'limited'
    String? description,
    String? imageUrl,
    List<String>? memberIds, // For limited groups
    bool isDefault = false,
  }) async {
    try {
      // 1. Create the group
      final groupData = await _client
          .from('groups')
          .insert({
            'name': name,
            'description': description,
            'image_url': imageUrl,
            'created_by': createdBy,
            'visibility': visibility,
            'is_default': isDefault,
          })
          .select()
          .single();

      final group = GroupModel.fromJson(groupData);

      // 2. Add creator as a member (handled by trigger)
      // 3. Add additional members for limited groups
      if (visibility == 'limited' &&
          memberIds != null &&
          memberIds.isNotEmpty) {
        for (final memberId in memberIds) {
          if (memberId != createdBy) {
            await addUserToGroup(groupId: group.id, userId: memberId);
          }
        }
      }

      // 4. Initialize default permissions
      await _initializeGroupPermissions(group.id);

      return group;
    } catch (e) {
      throw Exception('Failed to create group: $e');
    }
  }

  /// Update group visibility
  Future<void> updateGroupVisibility(String groupId, String visibility) async {
    try {
      await _client
          .from('groups')
          .update({'visibility': visibility})
          .eq('id', groupId);
    } catch (e) {
      throw Exception('Failed to update group visibility: $e');
    }
  }

  /// Get group permissions
  Future<List<Map<String, dynamic>>> getGroupPermissions(String groupId) async {
    try {
      final data = await _client
          .from('group_permissions')
          .select()
          .eq('group_id', groupId);
      return (data as List).cast<Map<String, dynamic>>();
    } catch (e) {
      throw Exception('Failed to get group permissions: $e');
    }
  }

  /// Stream group permissions
  Stream<List<Map<String, dynamic>>> streamGroupPermissions(String groupId) {
    return _client
        .from('group_permissions')
        .stream(primaryKey: ['id'])
        .eq('group_id', groupId);
  }

  /// Stream member role for a specific user
  Stream<List<Map<String, dynamic>>> streamMemberRole({
    required String groupId,
    required String userId,
  }) {
    return _client
        .from('group_members')
        .stream(primaryKey: ['id'])
        .eq('group_id', groupId)
        .map((rows) => rows.where((row) => row['user_id'] == userId).toList());
  }

  /// Update group permission
  Future<void> updateGroupPermission({
    required String groupId,
    required String permissionType,
    required bool isEnabled,
  }) async {
    try {
      // Using upsert to handle cases where the permission row might be missing for older groups
      await _client.from('group_permissions').upsert({
        'group_id': groupId,
        'permission_type': permissionType,
        'is_enabled': isEnabled,
      }, onConflict: 'group_id, permission_type');
    } catch (e) {
      debugPrint('GroupService: Error in updateGroupPermission: $e');
      throw Exception('Failed to update group permission: $e');
    }
  }

  /// Initialize default permissions for a new group
  Future<void> _initializeGroupPermissions(String groupId) async {
    try {
      final permissions = ['messages', 'video', 'files', 'media'];

      for (final type in permissions) {
        await _client.from('group_permissions').insert({
          'group_id': groupId,
          'permission_type': type,
          'is_enabled': true, // Default to allowed
        });
      }
    } catch (e) {
      // Log error but don't fail group creation, worst case they use default deny logic
      debugPrint('Error initializing group permissions: $e');
    }
  }

  /// Repair group permissions (wipes and resets)
  Future<void> repairGroupPermissions(String groupId) async {
    try {
      // 1. Delete all permissions for this group
      await _client.from('group_permissions').delete().eq('group_id', groupId);

      // 2. Re-initialize defaults
      await _initializeGroupPermissions(groupId);
    } catch (e) {
      throw Exception('Failed to repair permissions: $e');
    }
  }

  /// Update multiple group permissions at once
  Future<void> updateGroupPermissions({
    required String groupId,
    required Map<String, bool> permissions,
  }) async {
    try {
      for (final entry in permissions.entries) {
        await updateGroupPermission(
          groupId: groupId,
          permissionType: entry.key,
          isEnabled: entry.value,
        );
      }
    } catch (e) {
      debugPrint('GroupService: Error in updateGroupPermissions: $e');
      throw Exception('Failed to update group permissions: $e');
    }
  }

  /// Get member role in a group
  Future<Map<String, dynamic>?> getMemberRole({
    required String groupId,
    required String userId,
  }) async {
    try {
      final data = await _client
          .from('group_members')
          .select()
          .eq('group_id', groupId)
          .eq('user_id', userId)
          .maybeSingle();
      return data;
    } catch (e) {
      return null;
    }
  }

  /// Update member role
  Future<void> updateMemberRole({
    required String groupId,
    required String userId,
    required String role,
    required String assignedBy,
  }) async {
    try {
      await _client
          .from('group_members')
          .update({'role': role, 'assigned_by': assignedBy})
          .eq('group_id', groupId)
          .eq('user_id', userId);
    } catch (e) {
      throw Exception('Failed to update member role: $e');
    }
  }

  /// Add multiple members to a group
  Future<void> addMembersToGroup({
    required String groupId,
    required List<String> userIds,
  }) async {
    try {
      for (final userId in userIds) {
        await addUserToGroup(groupId: groupId, userId: userId);
      }
    } catch (e) {
      throw Exception('Failed to add members to group: $e');
    }
  }

  /// Get group admins
  Future<List<Map<String, dynamic>>> getGroupAdmins(String groupId) async {
    try {
      final data = await _client
          .from('group_members')
          .select('user_id, users!group_members_user_id_fkey(*)')
          .eq('group_id', groupId)
          .eq('role', 'admin');
      return (data as List).cast<Map<String, dynamic>>();
    } catch (e) {
      throw Exception('Failed to get group admins: $e');
    }
  }

  /// Check if user is group admin
  Future<bool> isUserGroupAdmin({
    required String groupId,
    required String userId,
  }) async {
    try {
      // 1. Check Global Role first
      final userProfile = await _client
          .from('users')
          .select('role')
          .eq('id', userId)
          .maybeSingle();

      if (userProfile != null) {
        final globalRole = userProfile['role'];
        if (globalRole == 'developer' ||
            globalRole == 'head_admin' ||
            globalRole == 'admin') {
          return true;
        }
      }

      // 2. Check Group Role
      final data = await _client
          .from('group_members')
          .select('id')
          .eq('group_id', groupId)
          .eq('user_id', userId)
          .eq('role', 'admin')
          .maybeSingle();
      return data != null;
    } catch (e) {
      return false;
    }
  }

  /// Check if user can access group (based on visibility)
  Future<bool> canUserAccessGroup({
    required String groupId,
    required String userId,
  }) async {
    try {
      final group = await getGroupById(groupId);
      if (group == null) return false;

      // Public groups are accessible to all
      if (group.visibility == 'public') return true;

      // Limited groups require membership
      return await isUserInGroup(groupId: groupId, userId: userId);
    } catch (e) {
      return false;
    }
  }

  /// Check if user can send specific content type
  Future<bool> canUserSendContent({
    required String groupId,
    required String userId,
    required String contentType,
  }) async {
    try {
      // Standardize content type for legacy database fields
      String dbContentType = contentType.toLowerCase();
      if (dbContentType == 'chat') dbContentType = 'messages';
      if (dbContentType == 'image') dbContentType = 'media';
      if (dbContentType == 'document') dbContentType = 'files';

      final response = await _client.rpc(
        'can_user_send_content',
        params: {
          'p_user_id': userId,
          'p_group_id': groupId,
          'p_content_type': dbContentType,
        },
      );

      debugPrint('GroupService: canUserSendContent($contentType -> $dbContentType) -> $response');
      return response as bool? ?? false;
    } catch (e) {
      debugPrint('GroupService: canUserSendContent error: $e');
      return false;
    }
  }

  /// Get groups accessible to user (filters by visibility)
  Future<List<GroupModel>> getUserAccessibleGroups(String userId) async {
    try {
      // Get all public groups
      final publicGroups = await _client
          .from('groups')
          .select()
          .eq('visibility', 'public')
          .order('is_default', ascending: false)
          .order('created_at', ascending: false);

      // Get user's limited groups
      final limitedGroups = await _client
          .from('group_members')
          .select('groups!inner(*)')
          .eq('user_id', userId)
          .eq('groups.visibility', 'limited');

      final allGroups = <GroupModel>[];

      for (final group in publicGroups) {
        allGroups.add(GroupModel.fromJson(group));
      }

      for (final item in limitedGroups) {
        allGroups.add(GroupModel.fromJson(item['groups']));
      }

      return allGroups;
    } catch (e) {
      throw Exception('Failed to get accessible groups: $e');
    }
  }

  /// Get all members with their roles
  Future<List<Map<String, dynamic>>> getGroupMembersWithRoles(
    String groupId,
  ) async {
    try {
      final data = await _client
          .from('group_members')
          .select('*, users!group_members_user_id_fkey(*)')
          .eq('group_id', groupId)
          .order('role', ascending: true) // admins first
          .order('joined_at', ascending: true);
      return (data as List).cast<Map<String, dynamic>>();
    } catch (e) {
      throw Exception('Failed to get group members with roles: $e');
    }
  }
}
