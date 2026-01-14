import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/group_service.dart';
import '../../services/user_service.dart';
import '../../models/group_model.dart';
import '../../models/user_model.dart';
import '../../models/enums.dart';

/// Group members management screen (admin only)
class GroupMembersManagementScreen extends StatefulWidget {
  final GroupModel group;

  const GroupMembersManagementScreen({super.key, required this.group});

  @override
  State<GroupMembersManagementScreen> createState() =>
      _GroupMembersManagementScreenState();
}

class _GroupMembersManagementScreenState
    extends State<GroupMembersManagementScreen> {
  final _groupService = GroupService();
  final _userService = UserService();
  List<Map<String, dynamic>> _members = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMembers();
  }

  Future<void> _loadMembers() async {
    setState(() => _isLoading = true);
    try {
      final members = await _groupService.getGroupMembersWithRoles(
        widget.group.id,
      );
      setState(() {
        _members = members;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _changeRole(String userId, String currentRole) async {
    final newRole = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Change Role'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(GroupMemberRole.admin.displayName),
              subtitle: Text(GroupMemberRole.admin.description),
              onTap: () => Navigator.pop(context, 'admin'),
            ),
            ListTile(
              title: Text(GroupMemberRole.member.displayName),
              subtitle: Text(GroupMemberRole.member.description),
              onTap: () => Navigator.pop(context, 'member'),
            ),
            ListTile(
              title: Text(GroupMemberRole.restricted.displayName),
              subtitle: Text(GroupMemberRole.restricted.description),
              onTap: () => Navigator.pop(context, 'restricted'),
            ),
          ],
        ),
      ),
    );

    if (newRole == null || newRole == currentRole) return;

    try {
      final currentUserId = context.read<AuthProvider>().currentUser!.id;
      await _groupService.updateMemberRole(
        groupId: widget.group.id,
        userId: userId,
        role: newRole,
        assignedBy: currentUserId,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Role updated successfully')),
      );
      _loadMembers();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to update role: $e')));
    }
  }

  Future<void> _removeMember(String userId, String userName) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Member'),
        content: Text(
          'Are you sure you want to remove $userName from the group?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _groupService.removeUserFromGroup(
        groupId: widget.group.id,
        userId: userId,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Member removed successfully')),
      );
      _loadMembers();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to remove member: $e')));
    }
  }

  Future<void> _managePermissions(String userId, String userName) async {
    final member = _members.firstWhere((m) => m['user_id'] == userId);

    // Helper to get tristate value (true=allowed, false=denied, null=inherit)
    // For UI simplicity, we'll use switches for Allow/Deny and a Reset button
    // But wait, "False" overrides group "True".
    // And "True" overrides group "False".
    // If null, it follows group.

    // Let's use 3-state if possible, or just Show current effective state?
    // User wants to CHANGE.
    // Let's just show local overrides.

    bool? canSendMessages = member['can_send_messages'];
    bool? canSendVideo = member['can_send_video'];
    bool? canSendFiles = member['can_send_files'];
    bool? canSendImages = member['can_send_images'];

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Text('Permissions: $userName'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Override group settings for this user.',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  _buildPermissionSwitch(
                    'Messages',
                    canSendMessages,
                    (val) => setState(() => canSendMessages = val),
                  ),
                  _buildPermissionSwitch(
                    'Video',
                    canSendVideo,
                    (val) => setState(() => canSendVideo = val),
                  ),
                  _buildPermissionSwitch(
                    'Files',
                    canSendFiles,
                    (val) => setState(() => canSendFiles = val),
                  ),
                  _buildPermissionSwitch(
                    'Images',
                    canSendImages,
                    (val) => setState(() => canSendImages = val),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.restore),
                    label: const Text('Reset to Group Defaults'),
                    onPressed: () {
                      setState(() {
                        canSendMessages = null;
                        canSendVideo = null;
                        canSendFiles = null;
                        canSendImages = null;
                      });
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  try {
                    // Check if all are null, then call reset
                    if (canSendMessages == null &&
                        canSendVideo == null &&
                        canSendFiles == null &&
                        canSendImages == null) {
                      await _groupService.resetMemberPermissions(
                        groupId: widget.group.id,
                        userId: userId,
                      );
                    } else {
                      await _groupService.updateMemberPermissions(
                        groupId: widget.group.id,
                        userId: userId,
                        canSendMessages: canSendMessages,
                        canSendVideo: canSendVideo,
                        canSendFiles: canSendFiles,
                        canSendImages: canSendImages,
                      );
                    }
                    if (!mounted) return;
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Permissions updated')),
                    );
                    _loadMembers();
                  } catch (e) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text('Error: $e')));
                  }
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPermissionSwitch(
    String label,
    bool? value,
    Function(bool?) onChanged,
  ) {
    // Value: null = default (grey?), true = on, false = off
    // Tristate switch or Dropdown? Dropdown is clearer.
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          DropdownButton<bool?>(
            value: value,
            items: const [
              DropdownMenuItem(value: null, child: Text('Default')),
              DropdownMenuItem(
                value: true,
                child: Text('Allow', style: TextStyle(color: Colors.green)),
              ),
              DropdownMenuItem(
                value: false,
                child: Text('Deny', style: TextStyle(color: Colors.red)),
              ),
            ],
            onChanged: onChanged,
            underline: Container(),
          ),
        ],
      ),
    );
  }

  Future<void> _addMembers() async {
    // Load available users
    final availableUsers = await _userService.getApprovedUsers();
    final currentMemberIds = _members
        .map((m) => m['user_id'] as String)
        .toSet();
    final usersToAdd = availableUsers
        .where((u) => !currentMemberIds.contains(u.id))
        .toList();

    if (!mounted) return;

    final selectedUsers = await showDialog<List<UserModel>>(
      context: context,
      builder: (context) => _AddMembersDialog(users: usersToAdd),
    );

    if (selectedUsers == null || selectedUsers.isEmpty) return;

    try {
      await _groupService.addMembersToGroup(
        groupId: widget.group.id,
        userIds: selectedUsers.map((u) => u.id).toList(),
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${selectedUsers.length} member(s) added successfully'),
        ),
      );
      _loadMembers();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to add members: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = context.read<AuthProvider>().currentUser!.id;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Members'),
        actions: [
          // Only show add members for limited groups
          if (widget.group.isLimited)
            IconButton(
              icon: const Icon(Icons.person_add),
              onPressed: _addMembers,
              tooltip: 'Add Members',
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _members.length,
              itemBuilder: (context, index) {
                final member = _members[index];
                final user = member['users'];
                final role = member['role'] as String;
                final userId = member['user_id'] as String;
                final isCurrentUser = userId == currentUserId;

                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundImage: user['profile_image_url'] != null
                          ? NetworkImage(user['profile_image_url'])
                          : null,
                      child: user['profile_image_url'] == null
                          ? Text(
                              (user['full_name'] ?? user['email'])[0]
                                  .toUpperCase(),
                            )
                          : null,
                    ),
                    title: Text(user['full_name'] ?? user['email']),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user['email']),
                        const SizedBox(height: 4),
                        Chip(
                          label: Text(
                            role == 'admin'
                                ? 'Admin'
                                : role == 'restricted'
                                ? 'Restricted'
                                : 'Member',
                          ),
                          backgroundColor: role == 'admin'
                              ? Colors.blue
                              : role == 'restricted'
                              ? Colors.orange
                              : Colors.grey[300],
                          labelStyle: TextStyle(
                            color: role == 'admin' ? Colors.white : null,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    trailing: isCurrentUser
                        ? null
                        : PopupMenuButton<String>(
                            onSelected: (action) {
                              if (action == 'change_role') {
                                _changeRole(userId, role);
                              } else if (action == 'manage_permissions') {
                                _managePermissions(
                                  userId,
                                  user['full_name'] ?? user['email'],
                                );
                              } else if (action == 'remove') {
                                _removeMember(
                                  userId,
                                  user['full_name'] ?? user['email'],
                                );
                              }
                            },
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: 'change_role',
                                child: Row(
                                  children: [
                                    Icon(Icons.swap_horiz),
                                    SizedBox(width: 8),
                                    Text('Change Role'),
                                  ],
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'manage_permissions',
                                child: Row(
                                  children: [
                                    Icon(Icons.security),
                                    SizedBox(width: 8),
                                    Text('Manage Permissions'),
                                  ],
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'remove',
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.remove_circle,
                                      color: Colors.red,
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      'Remove',
                                      style: TextStyle(color: Colors.red),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                  ),
                );
              },
            ),
    );
  }
}

class _AddMembersDialog extends StatefulWidget {
  final List<UserModel> users;

  const _AddMembersDialog({required this.users});

  @override
  State<_AddMembersDialog> createState() => _AddMembersDialogState();
}

class _AddMembersDialogState extends State<_AddMembersDialog> {
  final Set<UserModel> _selectedUsers = {};
  final TextEditingController _searchController = TextEditingController();
  List<UserModel> _filteredUsers = [];

  @override
  void initState() {
    super.initState();
    _filteredUsers = widget.users;
    _searchController.addListener(_filterUsers);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterUsers() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredUsers = widget.users;
      } else {
        _filteredUsers = widget.users.where((user) {
          final name = (user.fullName ?? '').toLowerCase();
          final email = user.email.toLowerCase();
          return name.contains(query) || email.contains(query);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Members'),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Search field
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by name or email...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
            const SizedBox(height: 16),
            // User list
            Expanded(
              child: _filteredUsers.isEmpty
                  ? Center(
                      child: Text(
                        _searchController.text.isEmpty
                            ? 'No users available to add'
                            : 'No users found',
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      itemCount: _filteredUsers.length,
                      itemBuilder: (context, index) {
                        final user = _filteredUsers[index];
                        final isSelected = _selectedUsers.contains(user);
                        return CheckboxListTile(
                          title: Text(user.fullName ?? user.email),
                          subtitle: Text(user.email),
                          secondary: CircleAvatar(
                            backgroundImage: user.profileImageUrl != null
                                ? NetworkImage(user.profileImageUrl!)
                                : null,
                            child: user.profileImageUrl == null
                                ? Text(
                                    (user.fullName ?? user.email)[0]
                                        .toUpperCase(),
                                  )
                                : null,
                          ),
                          value: isSelected,
                          onChanged: (checked) {
                            setState(() {
                              if (checked == true) {
                                _selectedUsers.add(user);
                              } else {
                                _selectedUsers.remove(user);
                              }
                            });
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _selectedUsers.isEmpty
              ? null
              : () => Navigator.pop(context, _selectedUsers.toList()),
          child: Text('Add (${_selectedUsers.length})'),
        ),
      ],
    );
  }
}
