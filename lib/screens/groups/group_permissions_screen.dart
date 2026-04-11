import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/group_service.dart';
import '../../models/group_model.dart';
import '../../config/app_colors.dart';
import '../../widgets/custom/app_loading.dart';

class GroupPermissionsScreen extends StatefulWidget {
  final GroupModel group;

  const GroupPermissionsScreen({super.key, required this.group});

  @override
  State<GroupPermissionsScreen> createState() => _GroupPermissionsScreenState();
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
      final permissions = await _groupService.getGroupPermissions(widget.group.id);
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Community protections successfully updated'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      if (mounted) setState(() => _isSaving = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Update failed: $e'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _updatePermission(String key, bool value) {
    setState(() {
      _permissions[key] = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Group protections',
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
          if (!_isLoading)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: _isSaving
                  ? Center(child: Padding(padding: const EdgeInsets.all(12), child: AppLoading.circular(size: 20)))
                  : TextButton(
                      onPressed: _savePermissions,
                      child: Text(
                        'Apply',
                        style: GoogleFonts.outfit(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
            ),
        ],
      ),
      body: _isLoading
          ? Center(child: AppLoading.circular())
          : ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
              children: [
                _buildInsightCard(),
                const SizedBox(height: 32),
                _buildSectionHeader('Permitted Interactions'),
                const SizedBox(height: 16),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: AppColors.border.withAlpha(40)),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withAlpha(6), blurRadius: 20, offset: const Offset(0, 10)),
                    ],
                  ),
                  child: Column(
                    children: [
                       _buildPermToggle(
                        'Voice & Chat Messaging',
                        'Allow members to broadcast text messages.',
                        Icons.message_rounded,
                        const Color(0xFF3B82F6),
                        _permissions['messages'] ?? true,
                        (v) => _updatePermission('messages', v),
                      ),
                      _buildDivider(),
                      _buildPermToggle(
                        'Visual Images',
                        'Enable photo sharing within the community.',
                        Icons.image_rounded,
                        const Color(0xFF8B5CF6),
                        _permissions['media'] ?? true,
                        (v) => _updatePermission('media', v),
                      ),
                      _buildDivider(),
                      _buildPermToggle(
                        'Video Content',
                        'Allow members to upload and play video files.',
                        Icons.videocam_rounded,
                        const Color(0xFFEC4899),
                        _permissions['video'] ?? true,
                        (v) => _updatePermission('video', v),
                      ),
                      _buildDivider(),
                      _buildPermToggle(
                        'Digital Documents',
                        'Enable PDF and document sharing capability.',
                        Icons.description_rounded,
                        const Color(0xFFF59E0B),
                        _permissions['files'] ?? true,
                        (v) => _updatePermission('files', v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                if (widget.group.visibility == 'public') _buildPublicWarning(),
              ],
            ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title.toUpperCase(),
      style: GoogleFonts.outfit(
        fontSize: 12,
        fontWeight: FontWeight.w800,
        color: AppColors.textMuted,
        letterSpacing: 1.2,
      ),
    ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.05, end: 0);
  }

  Widget _buildInsightCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary.withAlpha(15),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.primary.withAlpha(30)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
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
                  'Administrative Control',
                  style: GoogleFonts.outfit(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Guardians and high-level admins bypass these restrictions and maintain full operational access.',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    color: AppColors.primary.withAlpha(200),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildPermToggle(String title, String subtitle, IconData icon, Color iconColor, bool value, ValueChanged<bool> onChanged) {
    return SwitchListTile(
      value: value,
      onChanged: onChanged,
      activeTrackColor: AppColors.primary,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: iconColor.withAlpha(15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: iconColor, size: 22),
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
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.only(left: 72),
      child: Divider(height: 1, color: AppColors.border.withAlpha(30)),
    );
  }

  Widget _buildPublicWarning() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.orange.withAlpha(15),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.orange.withAlpha(30)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.orange.withAlpha(20),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.public_rounded, color: Colors.orange, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Public Network Warning',
                  style: GoogleFonts.outfit(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'As a public community, these restrictions will influence the experience for all visiting members.',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    color: Colors.orange.withAlpha(200),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 500.ms);
  }
}
