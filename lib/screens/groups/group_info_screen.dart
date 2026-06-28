import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/auth_provider.dart';
import '../../providers/file_upload_provider.dart';
import '../../services/group_service.dart';
import '../../models/group_model.dart';
import '../../config/app_colors.dart';
import '../../config/app_spacing.dart';
import '../../config/app_text_styles.dart';
import '../../utils/responsive.dart';
import '../../widgets/aangan/aangan.dart';
import 'group_control_panel_screen.dart';

class GroupInfoScreen extends StatefulWidget {
  final GroupModel group;

  const GroupInfoScreen({super.key, required this.group});

  @override
  State<GroupInfoScreen> createState() => _GroupInfoScreenState();
}

class _GroupInfoScreenState extends State<GroupInfoScreen> {
  final _groupService = GroupService();
  late GroupModel _currentGroup;
  List<Map<String, dynamic>> _members = [];
  bool _isLoading = true;
  bool _isAdmin = false;
  bool _isUploadingImage = false;

  @override
  void initState() {
    super.initState();
    _currentGroup = widget.group;
    _loadGroupInfo();
  }

  Future<void> _loadGroupInfo() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final currentUserId = context.read<AuthProvider>().currentUser!.id;
      final results = await Future.wait([
        _groupService.getGroupById(widget.group.id),
        _groupService.getGroupMembersWithRoles(widget.group.id),
        _groupService.isUserGroupAdmin(
            groupId: widget.group.id, userId: currentUserId),
      ]);
      if (mounted) {
        setState(() {
          if (results[0] != null) _currentGroup = results[0] as GroupModel;
          _members = results[1] as List<Map<String, dynamic>>;
          _isAdmin = results[2] as bool;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
      debugPrint('Error loading group info: $e');
    }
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
        await _loadGroupInfo();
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

  void _openControlPanel() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GroupControlPanelScreen(group: _currentGroup),
      ),
    ).then((_) => _loadGroupInfo());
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
            Text('માહિતી', style: AppTextStyles.gujarati(AppColors.saffron600, size: 9).copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.3)),
            Text('Group Info', style: AppTextStyles.title(context.clrInk).copyWith(fontWeight: FontWeight.w700, fontSize: 17)),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: context.clrBorder),
        ),
      
        actions: [const GamThemeToggle()],),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary))
          : CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints:
                          const BoxConstraints(maxWidth: kMaxContentWidth),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: Responsive.horizontalPadding(context),
                          vertical: AppSpacing.s4,
                        ),
                        child: Column(
                          children: [
                            _buildHeader(),
                            const SizedBox(height: AppSpacing.s8),
                            _buildStatsCard(),
                            const SizedBox(height: AppSpacing.s8),
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Members',
                                    style:
                                        AppTextStyles.headline(context.clrInk)),
                                GamChip('${_members.length}',
                                    tone: GamChipTone.saffron, compact: true),
                              ],
                            ).animate().fadeIn(delay: 300.ms),
                            const SizedBox(height: AppSpacing.s3),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.symmetric(
                      horizontal: Responsive.horizontalPadding(context)),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) =>
                          _buildMemberTile(_members[index], index),
                      childCount: _members.length,
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      Responsive.horizontalPadding(context),
                      AppSpacing.s6,
                      Responsive.horizontalPadding(context),
                      AppSpacing.s10,
                    ),
                    child: Column(
                      children: [
                        if (_isAdmin) _buildAdminControls(),
                        const SizedBox(height: AppSpacing.s8),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Hero(
              tag: 'group_avatar_${_currentGroup.id}',
              child: _isUploadingImage
                  ? Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: context.clrSand50,
                      ),
                      child: const Center(
                        child: CircularProgressIndicator(
                            color: AppColors.primary, strokeWidth: 2),
                      ),
                    )
                  : GamAvatar(
                      name: _currentGroup.name,
                      imageUrl: _currentGroup.imageUrl,
                      size: 96,
                      hue: 30,
                    ),
            ),
            if (_isAdmin && !_isUploadingImage)
              Positioned(
                bottom: 2,
                right: 2,
                child: GestureDetector(
                  onTap: _pickGroupImage,
                  child: Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: context.clrPaper, width: 2),
                    ),
                    child: const Icon(Icons.camera_alt_rounded,
                        size: 14, color: Colors.white),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.s4),
        Text(
          _currentGroup.name,
          textAlign: TextAlign.center,
          style: AppTextStyles.headline(context.clrInk),
        ),
        if (_currentGroup.description != null) ...[
          const SizedBox(height: AppSpacing.s2),
          Text(
            _currentGroup.description!,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium(context.clrInk3),
          ),
        ],
      ],
    ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.05, end: 0);
  }

  Widget _buildStatsCard() {
    return GamCard(
      surface: GamSurface.sand,
      elevation: 1,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          _buildInfoRow(
            Icons.public_rounded,
            'Visibility',
            _currentGroup.isPublic ? 'Public' : 'Private',
            AppColors.saffron600,
            true,
          ),
          _buildInfoRow(
            Icons.people_alt_rounded,
            'Members',
            '${_members.length} users',
            AppColors.mehndi,
            true,
          ),
          _buildInfoRow(
            Icons.verified_user_rounded,
            'Your Role',
            _isAdmin ? 'Guardian' : 'Member',
            AppColors.primary,
            false,
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms).scale(
        begin: const Offset(0.97, 0.97), end: const Offset(1, 1));
  }

  Widget _buildInfoRow(IconData icon, String label, String value,
      Color color, bool showDivider) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.s4),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: AppRadii.card,
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(width: AppSpacing.s4),
              Expanded(
                child: Text(label,
                    style: AppTextStyles.bodyMedium(context.clrInk3)),
              ),
              Text(value,
                  style: AppTextStyles.title(context.clrInk)),
            ],
          ),
        ),
        if (showDivider)
          Padding(
            padding: EdgeInsets.only(left: 56),
            child: Divider(height: 1, color: context.clrBorder),
          ),
      ],
    );
  }

  Widget _buildMemberTile(Map<String, dynamic> member, int index) {
    final user = member['users'];
    final role = member['role'] as String;
    final bool isUserAdmin = role == 'admin';

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s2),
      child: GamCard(
        surface: GamSurface.paper,
        elevation: 1,
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s4, vertical: AppSpacing.s3),
        child: Row(
          children: [
            GamAvatar(
              name: user['full_name'] ?? user['email'] ?? 'User',
              imageUrl: user['profile_image_url'] as String?,
              size: 44,
              hue: 30,
            ),
            const SizedBox(width: AppSpacing.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user['full_name'] ?? 'User',
                    style: AppTextStyles.title(context.clrInk),
                  ),
                  Text(
                    user['email'] ?? '',
                    style: AppTextStyles.bodySmall(context.clrInk3),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (isUserAdmin)
              const GamChip('Guardian',
                  tone: GamChipTone.saffron, compact: true),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(delay: (300 + index * 40).ms)
        .slideX(begin: 0.04, end: 0);
  }

  Widget _buildAdminControls() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GamButton(
          'Guardian Control Panel',
          variant: GamButtonStyle.ink,
          size: GamButtonSize.large,
          fullWidth: true,
          icon: Icons.admin_panel_settings_rounded,
          onPressed: _openControlPanel,
        ),
        const SizedBox(height: AppSpacing.s3),
        GamCard(
          surface: GamSurface.sand,
          child: Row(
            children: [
              const Icon(Icons.shield_rounded,
                  color: AppColors.primary, size: 16),
              const SizedBox(width: AppSpacing.s2),
              Expanded(
                child: Text(
                  'Administrative access granted to this community.',
                  style: AppTextStyles.bodySmall(context.clrInk3),
                ),
              ),
            ],
          ),
        ),
      ],
    ).animate().fadeIn(delay: 500.ms);
  }
}
