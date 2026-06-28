import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/auth_provider.dart';
import '../../providers/group_provider.dart';
import '../../providers/file_upload_provider.dart';
import '../../services/group_service.dart';
import '../../models/enums.dart';
import '../../models/user_model.dart';
import '../../services/user_service.dart';
import '../../config/app_colors.dart';
import '../../config/app_spacing.dart';
import '../../config/app_text_styles.dart';
import '../../utils/responsive.dart';
import '../../widgets/aangan/aangan.dart';

class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _groupService = GroupService();
  final _userService = UserService();

  GroupVisibility _selectedVisibility = GroupVisibility.public;
  final Set<String> _selectedMemberIds = {};
  List<UserModel> _availableUsers = [];
  bool _isLoadingUsers = false;
  bool _isCreating = false;

  Uint8List? _selectedImageBytes;
  String? _selectedImageName;

  @override
  void initState() {
    super.initState();
    _loadAvailableUsers();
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
    if (image == null) return;
    final bytes = await image.readAsBytes();
    if (mounted) {
      setState(() {
        _selectedImageBytes = bytes;
        _selectedImageName = image.name;
      });
    }
  }

  Future<void> _loadAvailableUsers() async {
    setState(() => _isLoadingUsers = true);
    final currentUserId = context.read<AuthProvider>().currentUser!.id;
    try {
      final users = await _userService.getApprovedUsers();
      if (mounted) {
        setState(() {
          _availableUsers =
              users.where((u) => u.id != currentUserId).toList();
          _isLoadingUsers = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingUsers = false);
    }
  }

  Future<void> _createGroup() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedVisibility == GroupVisibility.limited &&
        _selectedMemberIds.isEmpty) {
      _showToast('Please select at least one member for your limited community.',
          isError: true);
      return;
    }
    setState(() => _isCreating = true);
    final authProvider = context.read<AuthProvider>();
    final groupProvider = context.read<GroupProvider>();
    final fileUploadProvider = context.read<FileUploadProvider>();
    try {
      final group = await _groupService.createGroupWithVisibility(
        name: _nameController.text.trim(),
        createdBy: authProvider.currentUser!.id,
        visibility: _selectedVisibility.value,
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        memberIds: _selectedVisibility == GroupVisibility.limited
            ? _selectedMemberIds.toList()
            : null,
      );
      if (_selectedImageBytes != null &&
          _selectedImageName != null &&
          mounted) {
        final imageUrl = await fileUploadProvider.uploadGroupImage(
          groupId: group.id,
          fileBytes: _selectedImageBytes!,
          fileName: _selectedImageName!,
        );
        if (imageUrl != null) {
          await _groupService.updateGroup(group.id, {'image_url': imageUrl});
        }
      }
      if (!mounted) return;
      await groupProvider.loadUserGroups(authProvider.currentUser!.id);
      if (!mounted) return;
      _showToast('Community created successfully!');
      Navigator.pop(context);
    } catch (e) {
      if (mounted) setState(() => _isCreating = false);
      if (!mounted) return;
      _showToast('Failed to create community: $e', isError: true);
    }
  }

  void _showToast(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? AppColors.error : AppColors.mehndi,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.card),
      ),
    );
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
            Text('નવું', style: AppTextStyles.gujarati(AppColors.saffron600, size: 9).copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.3)),
            Text('Create Group', style: AppTextStyles.title(context.clrInk).copyWith(fontWeight: FontWeight.w700, fontSize: 17)),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: context.clrBorder),
        ),
      
        actions: [const GamThemeToggle()],),
      body: Form(
        key: _formKey,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(maxWidth: kFormContentWidth),
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: Responsive.horizontalPadding(context),
                vertical: AppSpacing.s4,
              ),
              children: [
                _buildImagePicker(),
                const SizedBox(height: AppSpacing.s8),
                GamEyebrow('Identity'),
                const SizedBox(height: AppSpacing.s3),
                GamCard(
                  surface: GamSurface.paper,
                  elevation: 1,
                  child: Column(
                    children: [
                      GamInput(
                        label: 'Community Name',
                        controller: _nameController,
                        hint: 'e.g. Surat Entrepreneurs',
                        validator: (v) =>
                            (v?.isEmpty ?? true) ? 'Name is required' : null,
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      GamInput(
                        label: 'Description',
                        controller: _descriptionController,
                        hint: 'What is this community about?',
                        maxLines: 3,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.s8),
                GamEyebrow('Privacy & Access'),
                const SizedBox(height: AppSpacing.s3),
                GamCard(
                  surface: GamSurface.paper,
                  elevation: 1,
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _buildVisibilityOption(GroupVisibility.public,
                          Icons.public_rounded, AppColors.saffron600),
                      const GamDottedDivider(
                          padding: EdgeInsets.symmetric(horizontal: 16)),
                      _buildVisibilityOption(GroupVisibility.limited,
                          Icons.lock_person_rounded, AppColors.saffron700),
                    ],
                  ),
                ),
                if (_selectedVisibility == GroupVisibility.limited) ...[
                  const SizedBox(height: AppSpacing.s8),
                  GamEyebrow('Invite Members'),
                  const SizedBox(height: AppSpacing.s3),
                  _buildMemberSelector(),
                ],
                const SizedBox(height: AppSpacing.s8),
                GamButton(
                  'Establish Community',
                  variant: GamButtonStyle.primary,
                  size: GamButtonSize.large,
                  fullWidth: true,
                  isLoading: _isCreating,
                  onPressed: _isCreating ? null : _createGroup,
                ),
                const SizedBox(height: AppSpacing.s10),
              ],
            ).animate().fadeIn(duration: 400.ms),
          ),
        ),
      ),
    );
  }

  Widget _buildImagePicker() {
    return Center(
      child: GestureDetector(
        onTap: _pickGroupImage,
        child: Stack(
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.saffron50,
                border: Border.all(color: AppColors.saffron200, width: 2),
                image: _selectedImageBytes != null
                    ? DecorationImage(
                        image: MemoryImage(_selectedImageBytes!),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: _selectedImageBytes == null
                  ? const Icon(Icons.groups_rounded,
                      size: 44, color: AppColors.saffron400)
                  : null,
            ),
            Positioned(
              bottom: 0,
              right: 0,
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
          ],
        ),
      ),
    ).animate().scale(duration: 400.ms, curve: Curves.easeOut);
  }

  Widget _buildVisibilityOption(
      GroupVisibility visibility, IconData icon, Color color) {
    final isSelected = _selectedVisibility == visibility;
    return InkWell(
      onTap: () => setState(() {
        _selectedVisibility = visibility;
        if (visibility == GroupVisibility.public) _selectedMemberIds.clear();
      }),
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
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: AppSpacing.s4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(visibility.displayName,
                      style: AppTextStyles.title(context.clrInk)),
                  const SizedBox(height: 2),
                  Text(visibility.description,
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
                  color:
                      isSelected ? AppColors.primary : context.clrBorder,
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

  Widget _buildMemberSelector() {
    if (_isLoadingUsers) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.s8),
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }
    if (_availableUsers.isEmpty) {
      return GamCard(
        surface: GamSurface.sand,
        child: Center(
          child: Text('No other approved users to invite.',
              style: AppTextStyles.bodyMedium(context.clrInk4)),
        ),
      );
    }
    return GamCard(
      surface: GamSurface.paper,
      elevation: 1,
      padding: EdgeInsets.zero,
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _availableUsers.length,
        separatorBuilder: (_, _) => Divider(
            height: 1, color: context.clrBorder, indent: 64),
        itemBuilder: (context, index) {
          final user = _availableUsers[index];
          final isSelected = _selectedMemberIds.contains(user.id);
          return CheckboxListTile(
            value: isSelected,
            activeColor: AppColors.primary,
            checkboxShape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5)),
            onChanged: (v) {
              setState(() {
                if (v == true) {
                  _selectedMemberIds.add(user.id);
                } else {
                  _selectedMemberIds.remove(user.id);
                }
              });
            },
            title: Text(user.fullName ?? user.email,
                style: AppTextStyles.title(context.clrInk)),
            subtitle: Text(user.email,
                style: AppTextStyles.bodySmall(context.clrInk3)),
            secondary: GamAvatar(
              name: user.fullName ?? user.email,
              imageUrl: user.profileImageUrl,
              size: 40,
              hue: 30,
            ),
          );
        },
      ),
    );
  }
}
