import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../services/group_service.dart';
import '../../models/group_model.dart';
import '../../config/app_colors.dart';
import '../../config/app_spacing.dart';
import '../../config/app_text_styles.dart';
import '../../utils/responsive.dart';
import '../../providers/file_upload_provider.dart';
import '../../widgets/aangan/aangan.dart';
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
  bool _isUploadingImage = false;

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

  Future<void> _pickGroupImage() async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 80,
    );
    if (image == null || !mounted) return;
    final bytes = await image.readAsBytes();
    if (!mounted) return;
    final uploadProvider = context.read<FileUploadProvider>();
    setState(() => _isUploadingImage = true);
    try {
      final url = await uploadProvider.uploadGroupImage(
        groupId: _currentGroup.id,
        fileBytes: bytes,
        fileName: image.name,
      );
      if (url != null && mounted) {
        await _groupService.updateGroup(_currentGroup.id, {'image_url': url});
        await _reloadGroupData();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: const Text('Group image updated'),
            backgroundColor: AppColors.mehndi,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: AppRadii.card),
          ));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Failed to update image: $e'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ));
      }
    } finally {
      if (mounted) setState(() => _isUploadingImage = false);
    }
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
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text('Community updated successfully'),
        backgroundColor: AppColors.mehndi,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.card),
      ));
      _reloadGroupData();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Update failed: $e'),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  Future<void> _reloadGroupData() async {
    try {
      final updatedGroup = await _groupService.getGroupById(_currentGroup.id);
      if (updatedGroup != null && mounted) {
        setState(() => _currentGroup = updatedGroup);
      }
    } catch (e) {
      debugPrint('Error reloading group: $e');
    }
  }

  Future<void> _deleteGroup() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: context.clrPaper,
        surfaceTintColor: context.clrPaper,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.hero),
        title: Text('Delete Community',
            style: AppTextStyles.headline(AppColors.error)),
        content: Text(
          'Are you absolutely sure? This will permanently remove all messages, members, and data. This action cannot be undone.',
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
                    'Eliminate',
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
      await _groupService.deleteGroup(_currentGroup.id);
      if (!mounted) return;
      Navigator.pop(context);
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text('Community eliminated successfully'),
        backgroundColor: context.clrInk,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.card),
      ));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Elimination failed: $e'),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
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
            Text('સંચાલન', style: AppTextStyles.gujarati(AppColors.saffron600, size: 9).copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.3)),
            Text('Control Panel', style: AppTextStyles.title(context.clrInk).copyWith(fontWeight: FontWeight.w700, fontSize: 17)),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: context.clrBorder),
        ),
      
        actions: [const GamThemeToggle()],),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: kMaxContentWidth),
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              Responsive.horizontalPadding(context),
              AppSpacing.s4,
              Responsive.horizontalPadding(context),
              AppSpacing.s10,
            ),
            children: [
              _buildInfoSection(),
              const SizedBox(height: AppSpacing.s8),
              _buildVisibilitySection(),
              const SizedBox(height: AppSpacing.s8),
              _buildManagementSection(),
              const SizedBox(height: AppSpacing.s12),
              _buildDangerZone(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Community Identity',
            style: AppTextStyles.title(context.clrInk))
            .animate()
            .fadeIn(duration: 400.ms),
        const SizedBox(height: AppSpacing.s3),
        GamCard(
          surface: GamSurface.paper,
          elevation: 1,
          child: Column(
            children: [
              Center(
                child: Stack(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: AppColors.saffron200, width: 2),
                      ),
                      child: _isUploadingImage
                          ? const SizedBox(
                              width: 90,
                              height: 90,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.primary),
                            )
                          : GamAvatar(
                              name: _currentGroup.name,
                              imageUrl: _currentGroup.imageUrl,
                              size: 90,
                              hue: 30,
                            ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: _isUploadingImage ? null : _pickGroupImage,
                        child: Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: context.clrPaper, width: 2),
                          ),
                          child: const Icon(Icons.camera_alt_rounded,
                              size: 14, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s5),
              GamInput(
                label: 'Community Name',
                controller: _nameController,
                hint: 'e.g. Global Leaders',
              ),
              const SizedBox(height: AppSpacing.s4),
              GamInput(
                label: 'Description',
                controller: _descriptionController,
                hint: 'A place for everyone…',
                maxLines: 4,
              ),
              const SizedBox(height: AppSpacing.s6),
              GamButton(
                'Sync Changes',
                variant: GamButtonStyle.primary,
                fullWidth: true,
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
        Text('Visibility Preference',
            style: AppTextStyles.title(context.clrInk))
            .animate()
            .fadeIn(duration: 400.ms),
        const SizedBox(height: AppSpacing.s3),
        GamCard(
          surface: GamSurface.paper,
          elevation: 1,
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _buildVisibilityOption(
                'Public Access',
                'Anyone can find and join this community hub.',
                'public',
                Icons.public_rounded,
                AppColors.saffron600,
              ),
              const GamDottedDivider(
                  padding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.s4)),
              _buildVisibilityOption(
                'Limited Circle',
                'Only members with explicit invitations can enter.',
                'limited',
                Icons.lock_person_rounded,
                AppColors.saffron700,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildVisibilityOption(String title, String subtitle,
      String value, IconData icon, Color color) {
    final isSelected = _currentGroup.visibility == value;
    return InkWell(
      onTap: () async {
        final messenger = ScaffoldMessenger.of(context);
        try {
          await _groupService.updateGroupVisibility(
              _currentGroup.id, value);
          if (!mounted) return;
          await _reloadGroupData();
          messenger.showSnackBar(SnackBar(
            content: Text('Visibility set to ${value.toUpperCase()}'),
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: AppRadii.card),
          ));
        } catch (e) {
          messenger.showSnackBar(SnackBar(
            content: Text('Failed: $e'),
            backgroundColor: AppColors.error,
          ));
        }
      },
      borderRadius: AppRadii.card,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s4),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: AppRadii.card,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: AppSpacing.s4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.title(context.clrInk)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: AppTextStyles.bodySmall(context.clrInk3)),
                ],
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppColors.primary : context.clrBorder,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary,
                        ),
                      ),
                    )
                  : null,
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
        Text('Active Management',
            style: AppTextStyles.title(context.clrInk))
            .animate()
            .fadeIn(duration: 400.ms),
        const SizedBox(height: AppSpacing.s3),
        _buildActionTile(
          'Security Permissions',
          'Control what content members can broadcast.',
          Icons.verified_user_rounded,
          AppColors.haldi,
          () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  GroupPermissionsScreen(group: _currentGroup),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.s3),
        _buildActionTile(
          'Member Oversight',
          'Add, remove, or modify guardian roles.',
          Icons.people_alt_rounded,
          AppColors.saffron600,
          () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  GroupMembersManagementScreen(group: _currentGroup),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionTile(String title, String subtitle, IconData icon,
      Color color, VoidCallback onTap) {
    return GamCard(
      surface: GamSurface.paper,
      elevation: 1,
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s4),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: AppRadii.card,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: AppSpacing.s4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.title(context.clrInk)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: AppTextStyles.bodySmall(context.clrInk3)),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded,
                size: 18, color: context.clrInk4),
          ],
        ),
      ),
    );
  }

  Widget _buildDangerZone() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Danger Zone', style: AppTextStyles.title(AppColors.error))
            .animate()
            .fadeIn(delay: 300.ms),
        const SizedBox(height: AppSpacing.s3),
        GamCard(
          surface: GamSurface.sand,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.report_problem_rounded,
                      color: AppColors.error, size: 18),
                  const SizedBox(width: AppSpacing.s2),
                  Expanded(
                    child: Text(
                      'Community deletion is permanent and cannot be undone.',
                      style: AppTextStyles.bodySmall(AppColors.error),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s4),
              GamButton(
                'Erase Community',
                variant: GamButtonStyle.destructive,
                fullWidth: true,
                onPressed: _deleteGroup,
              ),
            ],
          ),
        ),
      ],
    ).animate().fadeIn(delay: 400.ms);
  }
}
