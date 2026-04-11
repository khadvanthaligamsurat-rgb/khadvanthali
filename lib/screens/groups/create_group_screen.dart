import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/auth_provider.dart';
import '../../providers/group_provider.dart';
import '../../services/group_service.dart';
import '../../models/enums.dart';
import '../../models/user_model.dart';
import '../../services/user_service.dart';
import '../../config/app_colors.dart';
import '../../widgets/custom/app_button.dart';
import '../../widgets/custom/app_text_field.dart';
import '../../widgets/custom/app_loading.dart';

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

  @override
  void initState() {
    super.initState();
    _loadAvailableUsers();
  }

  Future<void> _loadAvailableUsers() async {
    setState(() => _isLoadingUsers = true);
    try {
      final users = await _userService.getApprovedUsers();
      final currentUserId = context.read<AuthProvider>().currentUser!.id;
      if (mounted) {
        setState(() {
          _availableUsers = users.where((u) => u.id != currentUserId).toList();
          _isLoadingUsers = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingUsers = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _createGroup() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedVisibility == GroupVisibility.limited && _selectedMemberIds.isEmpty) {
      _showToast('Please select at least one member for your limited community.', isError: true);
      return;
    }

    setState(() => _isCreating = true);

    final authProvider = context.read<AuthProvider>();
    final groupProvider = context.read<GroupProvider>();

    try {
      await _groupService.createGroupWithVisibility(
        name: _nameController.text.trim(),
        createdBy: authProvider.currentUser!.id,
        visibility: _selectedVisibility.value,
        description: _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
        memberIds: _selectedVisibility == GroupVisibility.limited ? _selectedMemberIds.toList() : null,
      );

      if (!mounted) return;

      await groupProvider.loadUserGroups(authProvider.currentUser!.id);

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
        backgroundColor: isError ? AppColors.error : AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Forge community',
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
      body: Form(
        key: _formKey,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          children: [
            _buildSectionHeader('Identity'),
            const SizedBox(height: 16),
            _buildInputCard([
              AppTextField(
                label: 'Community Name',
                controller: _nameController,
                hint: 'e.g. Surat Entrepreneurs',
                validator: (v) => v?.isEmpty ?? true ? 'Name is required' : null,
              ),
              const SizedBox(height: 20),
              AppTextField(
                label: 'Mission Description',
                controller: _descriptionController,
                hint: 'What is this community about?',
                maxLines: 3,
              ),
            ]),
            const SizedBox(height: 32),
            _buildSectionHeader('Privacy & Access'),
            const SizedBox(height: 16),
            _buildVisibilityCard(),
            const SizedBox(height: 32),
            if (_selectedVisibility == GroupVisibility.limited) ...[
              _buildSectionHeader('Invite Guardians'),
              const SizedBox(height: 16),
              _buildMemberSelector(),
              const SizedBox(height: 32),
            ],
            const SizedBox(height: 16),
            AppButton(
              text: 'Establish Community',
              isLoading: _isCreating,
              onPressed: _isCreating ? null : _createGroup,
            ),
            const SizedBox(height: 40),
          ],
        ),
      ).animate().fadeIn(duration: 500.ms),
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
    );
  }

  Widget _buildInputCard(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.border.withAlpha(40)),
        boxShadow: [
          BoxShadow(color: Colors.black.withAlpha(5), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(children: children),
    ).animate().slideY(begin: 0.1, end: 0, duration: 400.ms);
  }

  Widget _buildVisibilityCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.border.withAlpha(30)),
      ),
      child: Column(
        children: [
          _buildVisibilityOption(
            GroupVisibility.public,
            Icons.public_rounded,
            const Color(0xFF3B82F6),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 64),
            child: Divider(height: 1, color: AppColors.border.withAlpha(30)),
          ),
          _buildVisibilityOption(
            GroupVisibility.limited,
            Icons.lock_person_rounded,
            const Color(0xFF8B5CF6),
          ),
        ],
      ),
    );
  }

  Widget _buildVisibilityOption(GroupVisibility visibility, IconData icon, Color color) {
    return InkWell(
      onTap: () => setState(() {
        _selectedVisibility = visibility;
        if (visibility == GroupVisibility.public) _selectedMemberIds.clear();
      }),
      borderRadius: BorderRadius.circular(28),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withAlpha(15),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    visibility.displayName,
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    visibility.description,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            Radio<GroupVisibility>(
              value: visibility,
              groupValue: _selectedVisibility,
              activeColor: AppColors.primary,
              onChanged: (v) => setState(() {
                _selectedVisibility = v!;
                if (v == GroupVisibility.public) _selectedMemberIds.clear();
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMemberSelector() {
    if (_isLoadingUsers) {
      return Center(child: Padding(padding: const EdgeInsets.all(32), child: AppLoading.circular()));
    }

    if (_availableUsers.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Center(
          child: Text(
            'No other approved users to invite.',
            style: GoogleFonts.plusJakartaSans(color: AppColors.textMuted),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.border.withAlpha(40)),
        boxShadow: [
          BoxShadow(color: Colors.black.withAlpha(5), blurRadius: 15, offset: const Offset(0, 8)),
        ],
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _availableUsers.length,
        separatorBuilder: (context, index) => Padding(
          padding: const EdgeInsets.only(left: 72),
          child: Divider(height: 1, color: AppColors.border.withAlpha(30)),
        ),
        itemBuilder: (context, index) {
          final user = _availableUsers[index];
          final isSelected = _selectedMemberIds.contains(user.id);
          return CheckboxListTile(
            value: isSelected,
            activeColor: AppColors.primary,
            checkboxShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            onChanged: (v) {
              setState(() {
                if (v == true) {
                  _selectedMemberIds.add(user.id);
                } else {
                  _selectedMemberIds.remove(user.id);
                }
              });
            },
            title: Text(
              user.fullName ?? user.email,
              style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
            subtitle: Text(user.email, style: GoogleFonts.plusJakartaSans(fontSize: 12)),
            secondary: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(15),
                shape: BoxShape.circle,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: user.profileImageUrl != null
                    ? Image.network(user.profileImageUrl!, fit: BoxFit.cover)
                    : Center(
                        child: Text(
                          (user.fullName ?? user.email)[0].toUpperCase(),
                          style: GoogleFonts.outfit(color: AppColors.primary, fontWeight: FontWeight.bold),
                        ),
                      ),
              ),
            ),
          );
        },
      ),
    );
  }
}
