import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../services/group_service.dart';
import '../../models/group_model.dart';
import '../../config/app_colors.dart';
import '../../config/app_spacing.dart';
import '../../config/app_text_styles.dart';
import '../../utils/responsive.dart';
import '../../widgets/aangan/aangan.dart';

class GroupPermissionsScreen extends StatefulWidget {
  final GroupModel group;

  const GroupPermissionsScreen({super.key, required this.group});

  @override
  State<GroupPermissionsScreen> createState() =>
      _GroupPermissionsScreenState();
}

class _GroupPermissionsScreenState extends State<GroupPermissionsScreen> {
  final _groupService = GroupService();
  Map<String, bool> _permissions = {};
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadPermissions();
  }

  Future<void> _loadPermissions() async {
    setState(() => _isLoading = true);
    try {
      final permissions =
          await _groupService.getGroupPermissions(widget.group.id);
      final permMap = <String, bool>{};
      for (final perm in permissions) {
        permMap[perm['permission_type']] = perm['is_enabled'];
      }
      setState(() {
        _permissions = permMap;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
      debugPrint('Error loading permissions: $e');
    }
  }

  Future<void> _savePermissions() async {
    setState(() => _isSaving = true);
    try {
      await _groupService.updateGroupPermissions(
        groupId: widget.group.id,
        permissions: _permissions,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text('Community protections updated'),
        backgroundColor: AppColors.mehndi,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.card),
      ));
      Navigator.pop(context);
    } catch (e) {
      if (mounted) setState(() => _isSaving = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Update failed: $e'),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  void _updatePermission(String key, bool value) {
    setState(() => _permissions[key] = value);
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
            Text('અધિકાર', style: AppTextStyles.gujarati(AppColors.saffron600, size: 9).copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.3)),
            Text('Permissions', style: AppTextStyles.title(context.clrInk).copyWith(fontWeight: FontWeight.w700, fontSize: 17)),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: context.clrBorder),
        ),
        actions: [
              const GamThemeToggle(),
          if (!_isLoading)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.s4),
              child: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          color: AppColors.primary, strokeWidth: 2),
                    )
                  : GamButton(
                      'Apply',
                      variant: GamButtonStyle.primary,
                      size: GamButtonSize.small,
                      onPressed: _savePermissions,
                    ),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary))
          : Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: kMaxContentWidth),
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    Responsive.horizontalPadding(context),
                    AppSpacing.s4,
                    Responsive.horizontalPadding(context),
                    AppSpacing.s10,
                  ),
                  children: [
                    _buildInsightCard(),
                    const SizedBox(height: AppSpacing.s8),
                    GamEyebrow('Permitted Interactions'),
                    const SizedBox(height: AppSpacing.s3),
                    GamCard(
                      surface: GamSurface.paper,
                      elevation: 1,
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          _buildPermToggle(
                            'Voice & Chat Messaging',
                            'Allow members to send text messages.',
                            Icons.message_rounded,
                            AppColors.saffron600,
                            _permissions['messages'] ?? true,
                            (v) => _updatePermission('messages', v),
                          ),
                          const GamDottedDivider(
                              padding: EdgeInsets.symmetric(
                                  horizontal: AppSpacing.s4)),
                          _buildPermToggle(
                            'Visual Images',
                            'Enable photo sharing within the community.',
                            Icons.image_rounded,
                            AppColors.saffron700,
                            _permissions['media'] ?? true,
                            (v) => _updatePermission('media', v),
                          ),
                          const GamDottedDivider(
                              padding: EdgeInsets.symmetric(
                                  horizontal: AppSpacing.s4)),
                          _buildPermToggle(
                            'Video Content',
                            'Allow members to upload and play video files.',
                            Icons.videocam_rounded,
                            AppColors.sindoor,
                            _permissions['video'] ?? true,
                            (v) => _updatePermission('video', v),
                          ),
                          const GamDottedDivider(
                              padding: EdgeInsets.symmetric(
                                  horizontal: AppSpacing.s4)),
                          _buildPermToggle(
                            'Digital Documents',
                            'Enable PDF and document sharing.',
                            Icons.description_rounded,
                            AppColors.haldi,
                            _permissions['files'] ?? true,
                            (v) => _updatePermission('files', v),
                          ),
                        ],
                      ),
                    ),
                    if (widget.group.visibility == 'public') ...[
                      const SizedBox(height: AppSpacing.s8),
                      _buildPublicWarning(),
                    ],
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildInsightCard() {
    return GamCard(
      surface: GamSurface.sand,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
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
                Text('Administrative Control',
                    style: AppTextStyles.title(context.clrInk)),
                const SizedBox(height: 4),
                Text(
                  'Guardians and high-level admins bypass these restrictions and maintain full access.',
                  style: AppTextStyles.bodySmall(context.clrInk3),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.06, end: 0);
  }

  Widget _buildPermToggle(
    String title,
    String subtitle,
    IconData icon,
    Color color,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return SwitchListTile(
      value: value,
      onChanged: onChanged,
      activeTrackColor: AppColors.primary,
      inactiveTrackColor: context.clrSand100,
      contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s4, vertical: AppSpacing.s2),
      title: Row(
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
        ],
      ),
    );
  }

  Widget _buildPublicWarning() {
    return GamCard(
      surface: GamSurface.sand,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.haldiSoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.public_rounded,
                color: AppColors.haldi, size: 18),
          ),
          const SizedBox(width: AppSpacing.s4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Public Network Warning',
                    style: AppTextStyles.title(context.clrInk)),
                const SizedBox(height: 4),
                Text(
                  'As a public community, these restrictions affect all visiting members.',
                  style: AppTextStyles.bodySmall(context.clrInk3),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 400.ms);
  }
}
