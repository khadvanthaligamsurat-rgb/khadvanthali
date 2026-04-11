import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/group_service.dart';
import '../../models/group_model.dart';
import '../../config/app_colors.dart';
import '../../widgets/custom/app_button.dart';
import '../../widgets/custom/app_text_field.dart';
import 'group_permissions_screen.dart';
import 'group_members_management_screen.dart';

class GroupControlPanelScreen extends StatefulWidget {
  final GroupModel group;

  const GroupControlPanelScreen({super.key, required this.group});

  @override
  State<GroupControlPanelScreen> createState() =>
      _GroupControlPanelScreenState();
}

class _GroupControlPanelScreenState extends State<GroupControlPanelScreen> {
  final _groupService = GroupService();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  late GroupModel _currentGroup;

  @override
  void initState() {
    super.initState();
    _currentGroup = widget.group;
    _nameController.text = _currentGroup.name;
    _descriptionController.text = _currentGroup.description ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _updateGroupInfo() async {
    try {
      await _groupService.updateGroup(_currentGroup.id, {
        'name': _nameController.text.trim(),
        'description': _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Community updated successfully'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      _reloadGroupData();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Update failed: $e'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  Future<void> _reloadGroupData() async {
    try {
      final updatedGroup = await _groupService.getGroupById(_currentGroup.id);
      if (updatedGroup != null && mounted) {
        setState(() {
          _currentGroup = updatedGroup;
        });
      }
    } catch (e) {
      debugPrint('Error reloading group: $e');
    }
  }

  Future<void> _deleteGroup() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        title: Text(
          'Delete Community',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 22, color: AppColors.error),
        ),
        content: Text(
          'Are you absolutely sure? This will permanently remove all messages, members, and data for this community. This action cannot be undone.',
          style: GoogleFonts.plusJakartaSans(fontSize: 14, color: AppColors.textSecondary, height: 1.5),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: Text(
                      'Cancel',
                      style: GoogleFonts.plusJakartaSans(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppButton(
                    text: 'Eliminate',
                    backgroundColor: AppColors.error,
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
      await _groupService.deleteGroup(_currentGroup.id);

      if (!mounted) return;
      Navigator.pop(context); // Close control panel
      Navigator.pop(context); // Close group info
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Community eliminated successfully'),
          backgroundColor: Colors.black87,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Elimination failed: $e'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Guardian controls',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
        children: [
          _buildInfoSection(),
          const SizedBox(height: 32),
          _buildVisibilitySection(),
          const SizedBox(height: 32),
          _buildManagementSection(),
          const SizedBox(height: 48),
          _buildDangerZone(),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.outfit(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      ),
    ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.05, end: 0);
  }

  Widget _buildInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Community Identity'),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border.withAlpha(40)),
            boxShadow: [
              BoxShadow(color: Colors.black.withAlpha(5), blurRadius: 15, offset: const Offset(0, 8)),
            ],
          ),
          child: Column(
            children: [
              AppTextField(
                label: 'Community Name',
                controller: _nameController,
                hint: 'e.g. Global Leaders',
              ),
              const SizedBox(height: 20),
              AppTextField(
                label: 'Description',
                controller: _descriptionController,
                hint: 'A place for everyone...',
                maxLines: 4,
              ),
              const SizedBox(height: 24),
              AppButton(
                text: 'Sync changes',
                onPressed: _updateGroupInfo,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildVisibilitySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Visibility Preference'),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border.withAlpha(30)),
          ),
          child: Column(
            children: [
              _buildVisibilityOption(
                'Public Access',
                'Anyone can find and join this community hub.',
                'public',
                Icons.public_rounded,
                Colors.blueAccent,
              ),
              Padding(
                padding: const EdgeInsets.only(left: 64),
                child: Divider(height: 1, color: AppColors.border.withAlpha(30)),
              ),
              _buildVisibilityOption(
                'Limited Circle',
                'Only members with explicit invitations can enter.',
                'limited',
                Icons.lock_person_rounded,
                Colors.indigoAccent,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildVisibilityOption(String title, String subtitle, String value, IconData icon, Color color) {
    return InkWell(
      onTap: () async {
        try {
          await _groupService.updateGroupVisibility(_currentGroup.id, value);
          if (mounted) {
            await _reloadGroupData();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Visibility set to ${value.toUpperCase()}'),
                backgroundColor: AppColors.primary,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            );
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Failed: $e'), backgroundColor: AppColors.error),
            );
          }
        }
      },
      borderRadius: BorderRadius.circular(24),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withAlpha(15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Radio<String>(
              value: value,
              groupValue: _currentGroup.visibility,
              activeColor: AppColors.primary,
              onChanged: (v) {}, // Handled by InkWell
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildManagementSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Active Management'),
        const SizedBox(height: 16),
        _buildActionTile(
          'Security Permissions',
          'Control what content members can broadcast.',
          Icons.verified_user_rounded,
          Colors.orangeAccent,
          () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => GroupPermissionsScreen(group: _currentGroup),
            ),
          ),
        ),
        const SizedBox(height: 16),
        _buildActionTile(
          'Member Oversight',
          'Add, remove, or modify guardian roles.',
          Icons.people_alt_rounded,
          Colors.tealAccent.shade700,
          () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => GroupMembersManagementScreen(group: _currentGroup),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionTile(String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border.withAlpha(40)),
        boxShadow: [
          BoxShadow(color: Colors.black.withAlpha(5), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withAlpha(15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: AppColors.textMuted.withAlpha(120)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDangerZone() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Safety Net'),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.error.withAlpha(10),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.error.withAlpha(20)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(Icons.report_problem_rounded, color: AppColors.error, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Community elimination is non-reversible.',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: AppColors.error,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              AppButton(
                text: 'Erase community',
                backgroundColor: AppColors.error,
                onPressed: _deleteGroup,
              ),
            ],
          ),
        ),
      ],
    ).animate().fadeIn(delay: 400.ms);
  }
}
