import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/auth_provider.dart';
import '../../utils/responsive.dart';
import 'package:go_router/go_router.dart';
import '../../config/app_constants.dart';
import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';
import '../../config/app_spacing.dart';
import '../../widgets/aangan/aangan.dart';
import '../../services/message_service.dart';
import 'about_app_screen.dart';
import '../family/family_management_screen.dart';
import 'package:gam/l10n/app_localizations.dart';
import '../../providers/locale_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.embedded = false});
  final bool embedded;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late TextEditingController _nameController;
  bool _isEditing = false;
  final _messageService = MessageService();

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().currentUser;
    _nameController = TextEditingController(text: user?.fullName ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512, maxHeight: 512, imageQuality: 75,
    );
    if (image == null) return;

    final bytes = await image.readAsBytes();
    if (!mounted) return;

    final authProvider = context.read<AuthProvider>();
    final userName = authProvider.currentUser?.fullName ??
        authProvider.currentUser?.email.split('@')[0] ?? 'Someone';
    final userId = authProvider.currentUser?.id;
    final success = await authProvider.updateProfileImage(bytes, image.name);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text(AppConstants.profileUpdated),
        backgroundColor: AppColors.mehndi,
        behavior: SnackBarBehavior.floating,
      ));
      if (userId != null) {
        unawaited(_messageService.broadcastSystemMessageToUserGroups(
          userId: userId,
          content: '$userName updated their profile photo.',
        ));
      }
    }
  }

  Future<void> _saveProfile() async {
    final authProvider = context.read<AuthProvider>();
    final oldName  = authProvider.currentUser?.fullName ?? '';
    final newName  = _nameController.text.trim();
    final userId   = authProvider.currentUser?.id;

    final success = await authProvider.updateProfile(fullName: newName);
    if (!success || !mounted) return;

    setState(() => _isEditing = false);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text(AppConstants.profileUpdated),
      backgroundColor: AppColors.mehndi,
      behavior: SnackBarBehavior.floating,
    ));
    if (userId != null && newName.isNotEmpty && newName != oldName) {
      unawaited(_messageService.broadcastSystemMessageToUserGroups(
        userId: userId,
        content: oldName.isEmpty
            ? '$newName set their display name.'
            : '$oldName changed their name to $newName.',
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.currentUser;
    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final isDesktop = Responsive.isDesktop(context);
    final hPad = Responsive.horizontalPadding(context);
    final vPad = Responsive.verticalPadding(context);

    return Scaffold(
      backgroundColor: context.clrParchment,
      appBar: GamAppBar(
        englishTitle: AppLocalizations.of(context)?.myAccount ?? 'My Account',
        gujaratiTitle: '',
        automaticallyImplyLeading: !widget.embedded,
        bottomDivider: false,
        actions: [
          if (!_isEditing)
            IconButton(
              tooltip: AppLocalizations.of(context)?.editProfile ?? 'Edit Profile',
              icon: const Icon(Icons.edit_outlined, size: 20),
              color: AppColors.saffron600,
              onPressed: () => setState(() => _isEditing = true),
            )
          else ...[
            IconButton(
              tooltip: AppLocalizations.of(context)?.saveDetails ?? 'Save Details',
              icon: const Icon(Icons.check_rounded, size: 20),
              color: AppColors.mehndi,
              onPressed: _saveProfile,
            ),
            IconButton(
              tooltip: AppLocalizations.of(context)?.cancel ?? 'Cancel',
              icon: const Icon(Icons.close_rounded, size: 20),
              color: context.clrInk3,
              onPressed: () => setState(() => _isEditing = false),
            ),
          ],
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: isDesktop ? 1100 : 640),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(hPad, vPad, hPad, 80),
                  child: isDesktop
                      ? _desktopBody(user)
                      : _narrowBody(user),
                ),
              ),
            ),
          ),
          if (authProvider.isLoading)
            Positioned.fill(
              child: Container(
                color: context.clrParchment.withValues(alpha: 0.7),
                child: const Center(
                  child: CircularProgressIndicator(color: AppColors.saffron500),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _desktopBody(dynamic user) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 320,
          child: Column(
            children: [
              _AvatarCard(user: user, onPickImage: _pickImage),
              if (user.isFamilyHead == true) ...[
                const SizedBox(height: 16),
                const _FamilyHeadBadge(),
              ],
              const SizedBox(height: 16),
              const _SignOutButton(),
            ],
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _DetailsCard(
                user: user,
                isEditing: _isEditing,
                nameController: _nameController,
              ),
              const SizedBox(height: 16),
              const _FamilyOptionCard(),
              const SizedBox(height: 16),
              const _AppOptionsCard(),
              const SizedBox(height: 16),
              const _DownloadAppCard(),
              const SizedBox(height: 16),
              const _LanguageOptionCard(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _narrowBody(dynamic user) {
    return Column(
      children: [
        _AvatarCard(user: user, onPickImage: _pickImage),
        const SizedBox(height: 16),
        _DetailsCard(user: user, isEditing: _isEditing, nameController: _nameController),
        const SizedBox(height: 16),
        const _FamilyOptionCard(),
        const SizedBox(height: 16),
        const _AppOptionsCard(),
        const SizedBox(height: 16),
        const _DownloadAppCard(),
        const SizedBox(height: 16),
        const _LanguageOptionCard(),
        if (user.isFamilyHead == true) ...[
          const SizedBox(height: 16),
          const _FamilyHeadBadge(),
        ],
        const SizedBox(height: 20),
        const _SignOutButton(),
      ],
    );
  }
}

// ─── Avatar Card ──────────────────────────────────────────────────────────────

class _AvatarCard extends StatelessWidget {
  const _AvatarCard({required this.user, required this.onPickImage});
  final dynamic user;
  final VoidCallback onPickImage;

  @override
  Widget build(BuildContext context) {
    final name = (user.fullName as String?)?.isNotEmpty == true
        ? user.fullName as String
        : (user.email as String).split('@')[0];

    return GamCard(
      surface: GamSurface.paper,
      elevation: 2,
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft, end: Alignment.bottomRight,
                    colors: [AppColors.saffron300, AppColors.saffron600],
                  ),
                ),
                child: GamAvatar(
                  name: name,
                  imageUrl: user.profileImageUrl as String?,
                  size: 80,
                  hue: 30,
                ),
              ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),
              Positioned(
                bottom: 0, right: 0,
                child: GestureDetector(
                  onTap: onPickImage,
                  child: Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: AppColors.saffron500,
                      shape: BoxShape.circle,
                      border: Border.all(color: context.clrPaper, width: 2.5),
                      boxShadow: AppShadows.level2,
                    ),
                    child: const Icon(Icons.camera_alt_rounded, size: 14, color: Colors.white),
                  ),
                ).animate().fadeIn(delay: 400.ms).scale(),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s5),
          Text(name, style: AppTextStyles.headline(context.clrInk).copyWith(fontSize: 20),
              textAlign: TextAlign.center),
          const SizedBox(height: 3),
          Text(user.email as String,
              style: AppTextStyles.bodySmall(context.clrInk4), textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.s4),
          Wrap(
            spacing: 8, runSpacing: 6, alignment: WrapAlignment.center,
            children: [
              GamChip(
                (user.role.value as String).toUpperCase(),
                tone: _roleTone(user.role),
                compact: true,
              ),
              GamChip(
                (user.status.value as String).toUpperCase(),
                tone: _statusTone(user.status),
                compact: true,
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0);
  }

  GamChipTone _roleTone(dynamic role) {
    final v = role.value as String;
    if (v.contains('super') || v.contains('admin')) return GamChipTone.haldi;
    if (v.contains('head')) return GamChipTone.saffron;
    return GamChipTone.neutral;
  }

  GamChipTone _statusTone(dynamic status) {
    final v = status.value as String;
    if (v.contains('active') || v.contains('approved')) return GamChipTone.mehndi;
    if (v.contains('pending')) return GamChipTone.haldi;
    if (v.contains('rejected')) return GamChipTone.sindoor;
    return GamChipTone.neutral;
  }
}

// ─── Details Card ─────────────────────────────────────────────────────────────

class _DetailsCard extends StatelessWidget {
  const _DetailsCard({
    required this.user,
    required this.isEditing,
    required this.nameController,
  });
  final dynamic user;
  final bool isEditing;
  final TextEditingController nameController;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GamCard(
      surface: GamSurface.paper,
      elevation: 1,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GamEyebrow(l10n?.accountDetails ?? 'Account Details', color: AppColors.saffron600),
          const SizedBox(height: AppSpacing.s5),
          _ProfileItem(
            icon: Icons.person_outline_rounded,
            label: l10n?.fullName ?? 'Full Name',
            value: (user.fullName as String?)?.isNotEmpty == true
                ? user.fullName as String
                : l10n?.notSet ?? 'Not set',
            isEditing: isEditing,
            controller: nameController,
          ),
          const GamDottedDivider(),
          _ProfileItem(
            icon: Icons.email_outlined,
            label: l10n?.emailAddress ?? 'Email Address',
            value: user.email as String,
          ),
          const GamDottedDivider(),
          _ProfileItem(
            icon: Icons.shield_outlined,
            label: l10n?.role ?? 'Role',
            value: (user.role.value as String).toUpperCase(),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1, end: 0);
  }
}

// ─── Family Head Badge ────────────────────────────────────────────────────────

class _FamilyHeadBadge extends StatelessWidget {
  const _FamilyHeadBadge();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GamCard(
      surface: GamSurface.sand,
      elevation: 0,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: AppColors.saffron100,
              borderRadius: AppRadii.card,
            ),
            child: const Icon(Icons.family_restroom_rounded,
                color: AppColors.saffron700, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n?.familyHead ?? 'Family Head',
                    style: AppTextStyles.labelLarge(AppColors.saffron700)),
                const SizedBox(height: 2),
                Text(l10n?.familyHeadDesc ?? 'You have administrative rights for your family.',
                    style: AppTextStyles.bodySmall(context.clrInk3)),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 400.ms);
  }
}

// ─── Sign Out Button ──────────────────────────────────────────────────────────

class _SignOutButton extends StatelessWidget {
  const _SignOutButton();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GamButton(
      l10n?.signOut ?? 'Sign Out',
      variant: GamButtonStyle.destructive,
      size: GamButtonSize.large,
      icon: Icons.logout_rounded,
      fullWidth: true,
      onPressed: () {
        context.read<AuthProvider>().signOut();
        Navigator.of(context).popUntil((route) => route.isFirst);
      },
    ).animate().fadeIn(delay: 600.ms);
  }
}

// ─── Profile Item ─────────────────────────────────────────────────────────────

class _ProfileItem extends StatelessWidget {
  const _ProfileItem({
    required this.icon,
    required this.label,
    required this.value,
    this.isEditing = false,
    this.controller,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool isEditing;
  final TextEditingController? controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: context.clrSand50,
              borderRadius: AppRadii.card,
            ),
            child: Icon(icon, size: 18, color: AppColors.saffron600),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GamEyebrow(label, fontSize: 9),
                const SizedBox(height: 3),
                if (isEditing && controller != null)
                  TextField(
                    controller: controller,
                    style: AppTextStyles.title(context.clrInk),
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 6),
                      border: InputBorder.none,
                      enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: AppColors.saffron500)),
                      focusedBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: AppColors.saffron500, width: 1.5)),
                    ),
                  )
                else
                  Text(value, style: AppTextStyles.title(context.clrInk)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── App Options Card ─────────────────────────────────────────────────────────

class _AppOptionsCard extends StatelessWidget {
  const _AppOptionsCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GamCard(
      surface: GamSurface.paper,
      elevation: 1,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: context.clrSand50,
            borderRadius: AppRadii.card,
          ),
          child: const Icon(Icons.info_outline_rounded, size: 18, color: AppColors.saffron600),
        ),
        title: Text(l10n?.aboutApp ?? 'About Application', style: AppTextStyles.labelLarge(context.clrInk)),
        subtitle: Text(l10n?.aboutAppDesc ?? 'Developer credits and details', style: AppTextStyles.bodySmall(context.clrInk3)),
        trailing: Icon(Icons.chevron_right_rounded, color: context.clrInk4),
        onTap: () {
          Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute(builder: (_) => const AboutAppScreen()),
          );
        },
      ),
    ).animate().fadeIn(delay: 320.ms).slideY(begin: 0.1, end: 0);
  }
}

// ─── Language Option Card ───────────────────────────────────────────────────────

class _LanguageOptionCard extends StatelessWidget {
  const _LanguageOptionCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeProvider = context.watch<LocaleProvider>();
    final isGujarati = localeProvider.locale.languageCode == 'gu';

    return GamCard(
      surface: GamSurface.paper,
      elevation: 1,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: AppColors.saffron50,
            borderRadius: AppRadii.card,
          ),
          child: const Icon(Icons.language_rounded, size: 18, color: AppColors.saffron600),
        ),
        title: Text(l10n?.language ?? 'Language', style: AppTextStyles.labelLarge(context.clrInk)),
        subtitle: Text(l10n?.languageDesc ?? 'Change app language', style: AppTextStyles.bodySmall(context.clrInk3)),
        trailing: Switch(
          value: isGujarati,
          activeColor: AppColors.saffron600,
          onChanged: (value) {
            final newLocale = value ? const Locale('gu') : const Locale('en');
            context.read<LocaleProvider>().setLocale(newLocale);
          },
        ),
      ),
    ).animate().fadeIn(delay: 380.ms).slideY(begin: 0.1, end: 0);
  }
}

// ─── Family Option Card ───────────────────────────────────────────────────────

class _FamilyOptionCard extends StatelessWidget {
  const _FamilyOptionCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GamCard(
      surface: GamSurface.paper,
      elevation: 1,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: context.clrSand50,
            borderRadius: AppRadii.card,
          ),
          child: const Icon(Icons.family_restroom_rounded, size: 18, color: AppColors.saffron600),
        ),
        title: Text(l10n?.manageFamily ?? 'Manage Family', style: AppTextStyles.labelLarge(context.clrInk)),
        subtitle: Text(l10n?.manageFamilyDesc ?? 'Add, edit, or view family members', style: AppTextStyles.bodySmall(context.clrInk3)),
        trailing: Icon(Icons.chevron_right_rounded, color: context.clrInk4),
        onTap: () {
          Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute(builder: (_) => const FamilyManagementScreen()),
          );
        },
      ),
    ).animate().fadeIn(delay: 250.ms).slideY(begin: 0.1, end: 0);
  }
}

// ─── Download App Card ────────────────────────────────────────────────────────

class _DownloadAppCard extends StatelessWidget {
  const _DownloadAppCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GamCard(
      surface: GamSurface.paper,
      elevation: 1,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: AppColors.saffron50,
            borderRadius: AppRadii.card,
          ),
          child: const Icon(Icons.download_rounded, size: 18, color: AppColors.saffron600),
        ),
        title: Text(l10n?.downloadApp ?? 'Download App', style: AppTextStyles.labelLarge(context.clrInk)),
        subtitle: Text(l10n?.downloadAppDesc ?? 'Get the latest Android APK', style: AppTextStyles.bodySmall(context.clrInk3)),
        trailing: Icon(Icons.chevron_right_rounded, color: context.clrInk4),
        onTap: () {
          // Add back DownloadScreen import if needed, but keeping existing route
        },
      ),
    ).animate().fadeIn(delay: 350.ms).slideY(begin: 0.1, end: 0);
  }
}

// ─── SOS Option Card ────────────────────────────────────────────────────────
class _SosOptionCard extends StatelessWidget {
  const _SosOptionCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GamCard(
      surface: GamSurface.paper,
      elevation: 1,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: Colors.red.withOpacity(0.1),
            borderRadius: AppRadii.card,
          ),
          child: const Icon(Icons.health_and_safety_rounded, size: 18, color: Colors.red),
        ),
        title: Text(l10n?.safetyAndSos ?? 'Safety & SOS', style: AppTextStyles.labelLarge(context.clrInk)),
        subtitle: Text(l10n?.safetyAndSosDesc ?? 'Gam Guardian system and emergency help', style: AppTextStyles.bodySmall(context.clrInk3)),
        trailing: Icon(Icons.chevron_right_rounded, color: context.clrInk4),
        onTap: () {
          context.push('/sos');
        },
      ),
    ).animate().fadeIn(delay: 320.ms).slideY(begin: 0.1, end: 0);
  }
}


