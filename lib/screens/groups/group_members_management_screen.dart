import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/auth_provider.dart';
import '../../services/group_service.dart';
import '../../services/user_service.dart';
import '../../models/group_model.dart';
import '../../models/user_model.dart';
import '../../models/enums.dart';
import '../../config/app_colors.dart';
import '../../widgets/custom/app_button.dart';
import '../../widgets/custom/app_loading.dart';
import '../../widgets/custom/app_text_field.dart';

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
      final members = await _groupService.getGroupMembersWithRoles(widget.group.id);
      if (mounted) {
        setState(() {
          _members = members;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _changeRole(String userId, String currentRole) async {
    final newRole = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        title: Text('Reassign Role', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildRoleOption(context, GroupMemberRole.admin, 'admin'),
            _buildRoleOption(context, GroupMemberRole.member, 'member'),
            _buildRoleOption(context, GroupMemberRole.restricted, 'restricted'),
          ],
        ),
      ),
    );

    if (newRole == null || newRole == currentRole) return;

    try {
      final authProvider = context.read<AuthProvider>();
      final currentUser = authProvider.currentUser;
      if (currentUser == null) return;

      await _groupService.updateMemberRole(
        groupId: widget.group.id,
        userId: userId,
        role: newRole,
        assignedBy: currentUser.id,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Member role successfully reassigned'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      _loadMembers();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Reassignment failed: $e'), backgroundColor: AppColors.error),
      );
    }
  }

  Widget _buildRoleOption(BuildContext context, GroupMemberRole role, String value) {
    return InkWell(
      onTap: () => Navigator.pop(context, value),
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(20),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.shield_rounded, color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    role.displayName,
                    style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  Text(
                    role.description,
                    style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _removeMember(String userId, String userName) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        title: Text('Remove Member', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        content: Text('Are you sure you want to exclude $userName from this community?',
            style: GoogleFonts.plusJakartaSans(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel', style: GoogleFonts.plusJakartaSans(color: AppColors.textSecondary)),
          ),
          AppButton(
            text: 'Exclude',
            backgroundColor: AppColors.error,
            isFullWidth: false,
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _groupService.removeUserFromGroup(groupId: widget.group.id, userId: userId);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Member successfully removed'), backgroundColor: Colors.black87),
      );
      _loadMembers();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Removal failed: $e'), backgroundColor: AppColors.error),
      );
    }
  }

  Future<void> _addMembers() async {
    final availableUsers = await _userService.getApprovedUsers();
    final currentMemberIds = _members.map((m) => m['user_id'] as String).toSet();
    final usersToAdd = availableUsers.where((u) => !currentMemberIds.contains(u.id)).toList();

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
          content: Text('Successfully onboarded ${selectedUsers.length} member(s)'),
          backgroundColor: AppColors.success,
        ),
      );
      _loadMembers();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Onboarding failed: $e'), backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.read<AuthProvider>();
    final currentUserId = authProvider.currentUser?.id;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Community oversight',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (widget.group.visibility == 'limited')
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(color: AppColors.primary.withAlpha(20), shape: BoxShape.circle),
                  child: const Icon(Icons.person_add_rounded, color: AppColors.primary, size: 24),
                ),
                onPressed: _addMembers,
                tooltip: 'Enlist Members',
              ),
            ),
        ],
      ),
      body: _isLoading
          ? Center(child: AppLoading.circular())
          : RefreshIndicator(
              color: AppColors.primary,
              backgroundColor: Colors.white,
              onRefresh: _loadMembers,
              child: ListView.builder(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                itemCount: _members.length,
                itemBuilder: (context, index) {
                  final member = _members[index];
                  final user = member['users'];
                  final role = member['role'] as String;
                  final userId = member['user_id'] as String;
                  final isCurrentUser = userId == currentUserId;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border.withAlpha(40)),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withAlpha(4), blurRadius: 10, offset: const Offset(0, 4)),
                      ],
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      leading: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withAlpha(15),
                          shape: BoxShape.circle,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: user['profile_image_url'] != null
                              ? Image.network(user['profile_image_url'], fit: BoxFit.cover)
                              : Center(
                                  child: Text(
                                    (user['full_name'] ?? user['email'])[0].toUpperCase(),
                                    style: GoogleFonts.outfit(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18,
                                    ),
                                  ),
                                ),
                        ),
                      ),
                      title: Text(
                        user['full_name'] ?? 'Community Member',
                        style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(user['email'], style: GoogleFonts.plusJakartaSans(fontSize: 12)),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: _getRoleColor(role).withAlpha(20),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              _getRoleLabel(role).toUpperCase(),
                              style: GoogleFonts.outfit(
                                fontSize: 9,
                                fontWeight: FontWeight.w900,
                                color: _getRoleColor(role),
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                        ],
                      ),
                      trailing: isCurrentUser
                          ? Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text('YOU', style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.textMuted)),
                            )
                          : PopupMenuButton<String>(
                              icon: const Icon(Icons.more_vert_rounded, color: AppColors.textMuted),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              onSelected: (action) {
                                if (action == 'change_role') {
                                  _changeRole(userId, role);
                                } else if (action == 'remove') {
                                  _removeMember(userId, user['full_name'] ?? user['email']);
                                }
                              },
                              itemBuilder: (context) => [
                                PopupMenuItem(
                                  value: 'change_role',
                                  child: Row(
                                    children: [
                                      const Icon(Icons.shield_outlined, size: 20),
                                      const SizedBox(width: 12),
                                      Text('Reassign Role', style: GoogleFonts.plusJakartaSans(fontSize: 14)),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'remove',
                                  child: Row(
                                    children: [
                                      const Icon(Icons.person_remove_outlined, size: 20, color: AppColors.error),
                                      const SizedBox(width: 12),
                                      Text('Exclude Member', style: GoogleFonts.plusJakartaSans(fontSize: 14, color: AppColors.error)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ).animate().fadeIn(delay: (index * 50).ms).slideX(begin: 0.05, end: 0);
                },
              ),
            ),
    );
  }

  Color _getRoleColor(String role) {
    switch (role) {
      case 'admin':
        return Colors.blueAccent;
      case 'restricted':
        return Colors.orangeAccent;
      default:
        return AppColors.textSecondary;
    }
  }

  String _getRoleLabel(String role) {
    switch (role) {
      case 'admin':
        return 'Guardian';
      case 'restricted':
        return 'Restricted';
      default:
        return 'Standard Member';
    }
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
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      title: Text('Onboard Members', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppTextField(
              label: 'Search Catalog',
              controller: _searchController,
              hint: 'Search by name or email...',
              prefixIcon: Icons.search_rounded,
            ),
            const SizedBox(height: 20),
            Flexible(
              child: _filteredUsers.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40),
                        child: Text(
                          _searchController.text.isEmpty ? 'All approved users are already enlisted.' : 'No matching users discovered.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(color: AppColors.textMuted),
                        ),
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      itemCount: _filteredUsers.length,
                      itemBuilder: (context, index) {
                        final user = _filteredUsers[index];
                        final isSelected = _selectedUsers.contains(user);
                        return CheckboxListTile(
                          activeColor: AppColors.primary,
                          checkboxShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                          title: Text(
                            user.fullName ?? user.email,
                            style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          subtitle: Text(user.email, style: GoogleFonts.plusJakartaSans(fontSize: 11)),
                          secondary: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(color: AppColors.primary.withAlpha(15), shape: BoxShape.circle),
                            child: Center(
                              child: Text(
                                (user.fullName ?? user.email)[0].toUpperCase(),
                                style: GoogleFonts.outfit(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                            ),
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
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Cancel', style: GoogleFonts.plusJakartaSans(color: AppColors.textSecondary)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppButton(
                  text: 'Add (${_selectedUsers.length})',
                  onPressed: _selectedUsers.isEmpty ? null : () => Navigator.pop(context, _selectedUsers.toList()),
                ),
              ),
            ],
          ),
        ),
      ],
    ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack);
  }
}
