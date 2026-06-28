import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/auth_provider.dart';
import '../../services/group_service.dart';
import '../../services/user_service.dart';
import '../../models/group_model.dart';
import '../../models/user_model.dart';
import '../../models/enums.dart';
import '../../config/app_colors.dart';
import '../../config/app_spacing.dart';
import '../../config/app_text_styles.dart';
import '../../utils/responsive.dart';
import '../../widgets/aangan/aangan.dart';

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
      final members =
          await _groupService.getGroupMembersWithRoles(widget.group.id);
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
    final currentUser = context.read<AuthProvider>().currentUser;
    if (currentUser == null) return;
    final newRole = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: context.clrPaper,
        surfaceTintColor: context.clrPaper,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.hero),
        title: Text('Reassign Role',
            style: AppTextStyles.headline(context.clrInk)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildRoleOption(context, GroupMemberRole.admin, 'admin'),
            const GamDottedDivider(),
            _buildRoleOption(context, GroupMemberRole.member, 'member'),
            const GamDottedDivider(),
            _buildRoleOption(
                context, GroupMemberRole.restricted, 'restricted'),
          ],
        ),
      ),
    );
    if (newRole == null || newRole == currentRole) return;
    try {
      await _groupService.updateMemberRole(
        groupId: widget.group.id,
        userId: userId,
        role: newRole,
        assignedBy: currentUser.id,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text('Member role successfully reassigned'),
        backgroundColor: AppColors.mehndi,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.card),
      ));
      _loadMembers();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Reassignment failed: $e'),
        backgroundColor: AppColors.error,
      ));
    }
  }

  Widget _buildRoleOption(
      BuildContext context, GroupMemberRole role, String value) {
    return InkWell(
      onTap: () => Navigator.pop(context, value),
      borderRadius: AppRadii.card,
      child: Padding(
        padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.s3, horizontal: AppSpacing.s2),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.saffron50,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.shield_rounded,
                  color: AppColors.primary, size: 18),
            ),
            const SizedBox(width: AppSpacing.s4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(role.displayName,
                      style: AppTextStyles.title(context.clrInk)),
                  Text(role.description,
                      style: AppTextStyles.bodySmall(context.clrInk3)),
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
        backgroundColor: context.clrPaper,
        surfaceTintColor: context.clrPaper,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.hero),
        title: Text('Remove Member',
            style: AppTextStyles.headline(context.clrInk)),
        content: Text(
          'Are you sure you want to exclude $userName from this community?',
          style: AppTextStyles.bodyMedium(context.clrInk3),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.s4, 0, AppSpacing.s4, AppSpacing.s3),
            child: Row(
              children: [
                Expanded(
                  child: GamButton(
                    'Cancel',
                    variant: GamButtonStyle.secondary,
                    fullWidth: true,
                    onPressed: () => Navigator.pop(context, false),
                  ),
                ),
                const SizedBox(width: AppSpacing.s3),
                Expanded(
                  child: GamButton(
                    'Exclude',
                    variant: GamButtonStyle.destructive,
                    fullWidth: true,
                    onPressed: () => Navigator.pop(context, true),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await _groupService.removeUserFromGroup(
          groupId: widget.group.id, userId: userId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Member successfully removed'),
            backgroundColor: Colors.black87),
      );
      _loadMembers();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Removal failed: $e'),
        backgroundColor: AppColors.error,
      ));
    }
  }

  Future<void> _addMembers() async {
    final availableUsers = await _userService.getApprovedUsers();
    final currentMemberIds =
        _members.map((m) => m['user_id'] as String).toSet();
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
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content:
            Text('Successfully onboarded ${selectedUsers.length} member(s)'),
        backgroundColor: AppColors.mehndi,
      ));
      _loadMembers();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Onboarding failed: $e'),
        backgroundColor: AppColors.error,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId =
        context.read<AuthProvider>().currentUser?.id;

    return Scaffold(
      backgroundColor: context.clrParchment,
      appBar: AppBar(
        backgroundColor: context.clrParchment,
        foregroundColor: context.clrInk,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded,
              size: 18, color: context.clrInk),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('સભ્ય', style: AppTextStyles.gujarati(AppColors.saffron600, size: 9).copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.3)),
            Text('Members', style: AppTextStyles.title(context.clrInk).copyWith(fontWeight: FontWeight.w700, fontSize: 17)),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: context.clrBorder),
        ),
        actions: [
              const GamThemeToggle(),
          if (widget.group.visibility == 'limited')
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.s4),
              child: GamButton(
                'Add',
                variant: GamButtonStyle.primary,
                size: GamButtonSize.small,
                icon: Icons.person_add_rounded,
                onPressed: _addMembers,
              ),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child:
                  CircularProgressIndicator(color: AppColors.primary))
          : RefreshIndicator(
              color: AppColors.primary,
              backgroundColor: context.clrPaper,
              onRefresh: _loadMembers,
              child: ListView.builder(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  Responsive.horizontalPadding(context),
                  AppSpacing.s3,
                  Responsive.horizontalPadding(context),
                  AppSpacing.s10,
                ),
                itemCount: _members.length,
                itemBuilder: (context, index) {
                  final member = _members[index];
                  final user = member['users'];
                  final role = member['role'] as String;
                  final userId = member['user_id'] as String;
                  final isCurrentUser = userId == currentUserId;

                  return Padding(
                    padding:
                        const EdgeInsets.only(bottom: AppSpacing.s2),
                    child: GamCard(
                      surface: GamSurface.paper,
                      elevation: 1,
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s4,
                          vertical: AppSpacing.s3),
                      child: Row(
                        children: [
                          GamAvatar(
                            name: user['full_name'] ??
                                user['email'] ??
                                'User',
                            imageUrl:
                                user['profile_image_url'] as String?,
                            size: 44,
                            hue: 30,
                          ),
                          const SizedBox(width: AppSpacing.s3),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user['full_name'] ??
                                      'Community Member',
                                  style:
                                      AppTextStyles.title(context.clrInk),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  user['email'] ?? '',
                                  style: AppTextStyles.bodySmall(
                                      context.clrInk3),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                GamChip(
                                  _getRoleLabel(role),
                                  tone: _getRoleTone(role),
                                  compact: true,
                                ),
                              ],
                            ),
                          ),
                          if (isCurrentUser)
                            const GamChip('YOU',
                                tone: GamChipTone.neutral,
                                compact: true)
                          else
                            PopupMenuButton<String>(
                              icon: Icon(Icons.more_vert_rounded,
                                  color: context.clrInk4, size: 20),
                              shape: RoundedRectangleBorder(
                                  borderRadius: AppRadii.cardLarge),
                              color: context.clrPaper,
                              onSelected: (action) {
                                if (action == 'change_role') {
                                  _changeRole(userId, role);
                                } else if (action == 'remove') {
                                  _removeMember(
                                      userId,
                                      user['full_name'] ??
                                          user['email']);
                                }
                              },
                              itemBuilder: (context) => [
                                PopupMenuItem(
                                  value: 'change_role',
                                  child: Row(
                                    children: [
                                      Icon(
                                          Icons.shield_outlined,
                                          size: 18,
                                          color: context.clrInk3),
                                      const SizedBox(
                                          width: AppSpacing.s3),
                                      Text('Reassign Role',
                                          style:
                                              AppTextStyles.bodyMedium(
                                                  context.clrInk)),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'remove',
                                  child: Row(
                                    children: [
                                      const Icon(
                                          Icons.person_remove_outlined,
                                          size: 18,
                                          color: AppColors.error),
                                      const SizedBox(
                                          width: AppSpacing.s3),
                                      Text('Exclude Member',
                                          style:
                                              AppTextStyles.bodyMedium(
                                                  AppColors.error)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  )
                      .animate()
                      .fadeIn(delay: (index * 40).ms)
                      .slideX(begin: 0.04, end: 0);
                },
              ),
            ),
    );
  }

  GamChipTone _getRoleTone(String role) {
    switch (role) {
      case 'admin':
        return GamChipTone.saffron;
      case 'restricted':
        return GamChipTone.haldi;
      default:
        return GamChipTone.neutral;
    }
  }

  String _getRoleLabel(String role) {
    switch (role) {
      case 'admin':
        return 'Guardian';
      case 'restricted':
        return 'Restricted';
      default:
        return 'Member';
    }
  }
}

// ─── Add Members Dialog ───────────────────────────────────────────────────────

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
      backgroundColor: context.clrPaper,
      surfaceTintColor: context.clrPaper,
      shape: RoundedRectangleBorder(borderRadius: AppRadii.hero),
      title: Text('Onboard Members',
          style: AppTextStyles.headline(context.clrInk)),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GamInput(
              label: 'Search',
              controller: _searchController,
              hint: 'Search by name or email…',
              prefixIcon: Icons.search_rounded,
            ),
            const SizedBox(height: AppSpacing.s4),
            Flexible(
              child: _filteredUsers.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.s10),
                        child: Text(
                          _searchController.text.isEmpty
                              ? 'All approved users are already enlisted.'
                              : 'No matching users found.',
                          textAlign: TextAlign.center,
                          style:
                              AppTextStyles.bodyMedium(context.clrInk4),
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
                          checkboxShape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(5)),
                          title: Text(user.fullName ?? user.email,
                              style: AppTextStyles.title(context.clrInk)),
                          subtitle: Text(user.email,
                              style: AppTextStyles.bodySmall(
                                  context.clrInk3)),
                          secondary: GamAvatar(
                            name: user.fullName ?? user.email,
                            size: 36,
                            hue: 30,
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
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.s4, 0, AppSpacing.s4, AppSpacing.s3),
          child: Row(
            children: [
              Expanded(
                child: GamButton(
                  'Cancel',
                  variant: GamButtonStyle.secondary,
                  fullWidth: true,
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: GamButton(
                  'Add (${_selectedUsers.length})',
                  variant: GamButtonStyle.primary,
                  fullWidth: true,
                  onPressed: _selectedUsers.isEmpty
                      ? null
                      : () =>
                          Navigator.pop(context, _selectedUsers.toList()),
                ),
              ),
            ],
          ),
        ),
      ],
    ).animate().scale(duration: 350.ms, curve: Curves.easeOutBack);
  }
}
