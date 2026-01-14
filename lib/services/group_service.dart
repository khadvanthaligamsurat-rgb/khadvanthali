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
      print('GroupService: Error in updateGroupPermission: $e');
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
      print('Error initializing group permissions: $e');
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
      print('GroupService: Error in updateGroupPermissions: $e');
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
          .from('group_member_roles')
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
          .from('group_member_roles')
          .update({'role': role, 'assigned_by': assignedBy})
          .eq('group_id', groupId)
          .eq('user_id', userId);
    } catch (e) {
      throw Exception('Failed to update member role: $e');
    }
  }

  /// Update member custom permissions
  Future<void> updateMemberPermissions({
    required String groupId,
    required String userId,
    bool? canSendMessages,
    bool? canSendVideo,
    bool? canSendFiles,
    bool? canSendImages,
  }) async {
    try {
      final updates = <String, dynamic>{};
      if (canSendMessages != null)
        updates['can_send_messages'] = canSendMessages;
      if (canSendVideo != null) updates['can_send_video'] = canSendVideo;
      if (canSendFiles != null) updates['can_send_files'] = canSendFiles;
      if (canSendImages != null) updates['can_send_images'] = canSendImages;

      if (updates.isEmpty) return;

      await _client
          .from('group_member_roles')
          .update(updates)
          .eq('group_id', groupId)
          .eq('user_id', userId);
    } catch (e) {
      throw Exception('Failed to update member permissions: $e');
    }
  }

  /// Reset member permissions to inherit from group
  Future<void> resetMemberPermissions({
    required String groupId,
    required String userId,
  }) async {
    try {
      await _client
          .from('group_member_roles')
          .update({
            'can_send_messages': null,
            'can_send_video': null,
            'can_send_files': null,
            'can_send_images': null,
          })
          .match({'group_id': groupId, 'user_id': userId});
    } catch (e) {
      throw Exception('Failed to reset member permissions: $e');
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
          .from('group_member_roles')
          .select('user_id, users!group_member_roles_user_id_fkey(*)')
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
      final data = await _client
          .from('group_member_roles')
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
    required String contentType, // 'messages', 'video', 'files', 'media'
  }) async {
    try {
      // Get member role
      final memberRole = await getMemberRole(groupId: groupId, userId: userId);
      if (memberRole == null) return false;

      // Restricted users cannot send anything
      if (memberRole['role'] == 'restricted') return false;

      // Check group-wide permission
      final permissions = await getGroupPermissions(groupId);
      final permission = permissions.firstWhere(
        (p) => p['permission_type'] == contentType,
        orElse: () => {'is_enabled': false},
      );

      if (permission['is_enabled'] == true) return true;

      // Check user-specific override
      switch (contentType) {
        case 'messages':
          return memberRole['can_send_messages'] == true;
        case 'video':
          return memberRole['can_send_video'] == true;
        case 'files':
          return memberRole['can_send_files'] == true;
        case 'media':
          return memberRole['can_send_images'] == true ||
              memberRole['can_send_video'] == true ||
              memberRole['can_send_files'] == true;
        default:
          return false;
      }
    } catch (e) {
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
          .from('group_member_roles')
          .select('*, users!group_member_roles_user_id_fkey(*)')
          .eq('group_id', groupId)
          .order('role', ascending: true) // admins first
          .order('assigned_at', ascending: true);
      return (data as List).cast<Map<String, dynamic>>();
    } catch (e) {
      throw Exception('Failed to get group members with roles: $e');
    }
  }
}
