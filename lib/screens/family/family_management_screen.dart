import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/auth_provider.dart';
import '../../providers/family_provider.dart';
import '../../models/family_member_model.dart';
import '../../models/family_model.dart';
import '../../config/app_colors.dart';
import '../../config/app_spacing.dart';
import '../../config/app_text_styles.dart';
import '../../utils/responsive.dart';
import '../../widgets/aangan/aangan.dart';
import 'add_family_member_screen.dart';
import 'family_head_form_screen.dart';

class FamilyManagementScreen extends StatefulWidget {
  const FamilyManagementScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<FamilyManagementScreen> createState() => _FamilyManagementScreenState();
}

class _FamilyManagementScreenState extends State<FamilyManagementScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final authProvider = context.read<AuthProvider>();
    final familyProvider = context.read<FamilyProvider>();
    final user = authProvider.currentUser;
    if (user == null) return;

    try {
      final familyHeadId = (user.isFamilyHead == true) ? user.id : (user.familyHeadId ?? user.id);
      await familyProvider.loadFamilyByUserId(familyHeadId);
      if (familyProvider.currentFamily != null) {
        await familyProvider.loadFamilyMembers(familyProvider.currentFamily!.userId);
      }
    } catch (e) {
      if (mounted) _showError('Failed to load family data: $e');
    }
  }

  Future<void> _deleteMember(FamilyMemberModel member) async {
    final familyProvider = context.read<FamilyProvider>();

    final hasCouple = member.coupleId != null;
    FamilyMemberModel? partner;
    if (hasCouple) {
      partner = await familyProvider.getPartner(member.id);
    }

    if (!mounted) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: context.clrPaper,
        surfaceTintColor: context.clrPaper,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.cardLarge),
        title: Text('Remove Member', style: AppTextStyles.headline(context.clrInk)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Are you sure you want to remove ${member.fullName} from your family?',
              style: AppTextStyles.bodyMedium(context.clrInk3),
            ),
            if (hasCouple && partner != null) ...[
              const SizedBox(height: AppSpacing.s3),
              Container(
                padding: const EdgeInsets.all(AppSpacing.s3),
                decoration: BoxDecoration(
                  color: AppColors.haldiSoft,
                  borderRadius: AppRadii.card,
                  border: Border.all(color: AppColors.haldi.withValues(alpha: 0.4)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.favorite_border_rounded, color: AppColors.haldi, size: 16),
                    const SizedBox(width: AppSpacing.s2),
                    Expanded(
                      child: Text(
                        'This will also unlink their spouse ${partner.fullName} and set their status to unmarried.',
                        style: AppTextStyles.bodySmall(context.clrInk2),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.s4, 0, AppSpacing.s4, AppSpacing.s3),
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
                    'Remove',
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

    if (confirm != true) return;

    if (hasCouple) {
      await familyProvider.unlinkCouple(member.id);
    }

    final success = await familyProvider.deleteFamilyMember(member.id);
    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Family member removed', style: AppTextStyles.bodyMedium(Colors.white)),
        backgroundColor: AppColors.mehndi,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.card),
      ));
    } else {
      _showError('Failed: ${familyProvider.error}');
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: AppTextStyles.bodyMedium(Colors.white)),
      backgroundColor: AppColors.error,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: AppRadii.card),
    ));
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
        automaticallyImplyLeading: !widget.embedded,
        leading: widget.embedded
            ? null
            : IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                color: AppColors.saffron500,
                onPressed: () => Navigator.pop(context),
              ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('પરિવાર', style: AppTextStyles.gujarati(AppColors.saffron600, size: 9).copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.3)),
            Text('My Family', style: AppTextStyles.title(context.clrInk).copyWith(fontWeight: FontWeight.w700, fontSize: 17)),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: context.clrBorder),
        ),
      
        actions: [const GamThemeToggle()],),
      body: Consumer<FamilyProvider>(
        builder: (context, fp, _) {
          if (fp.isLoading && fp.currentFamily == null) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.saffron500),
            );
          }

          if (fp.currentFamily == null) {
            return _buildEmptyState('Your family profile is not set up yet.');
          }

          final family = fp.currentFamily!;
          final members = fp.familyMembers;
          final hPad = Responsive.horizontalPadding(context);

          return RefreshIndicator(
            color: AppColors.saffron500,
            backgroundColor: context.clrPaper,
            onRefresh: _loadData,
            child: ListView(
              padding: EdgeInsets.fromLTRB(hPad, AppSpacing.s4, hPad, AppSpacing.s10),
              physics: const BouncingScrollPhysics(),
              children: [
                ContentConstraint(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeadCard(family),
                      const SizedBox(height: AppSpacing.s6),
                      _buildSectionHeader(family, members.length),
                      const SizedBox(height: AppSpacing.s4),
                      if (members.isEmpty)
                        _buildEmptyMembers()
                      else
                        ...members.asMap().entries
                            .map((e) => _buildMemberCard(family, e.value, e.key)),
                      const SizedBox(height: AppSpacing.s5),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeadCard(FamilyModel family) {
    return GamCard(
      surface: GamSurface.ink,
      padding: const EdgeInsets.all(AppSpacing.s5),
      borderless: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: GamAvatar(
                  name: family.fullName,
                  imageUrl: family.profileImageUrl,
                  size: 56,
                  hue: 30,
                ),
              ),
              const SizedBox(width: AppSpacing.s5),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(family.fullName,
                        style: AppTextStyles.headline(context.clrCream)),
                    const SizedBox(height: AppSpacing.s1),
                    GamChip(
                      'Family Head',
                      tone: GamChipTone.saffron,
                      compact: true,
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => FamilyHeadFormScreen(editFamily: family)),
                  );
                  _loadData();
                },
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: AppRadii.card,
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.2)),
                  ),
                  child: const Icon(Icons.edit_rounded,
                      color: Colors.white, size: 18),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s4),
          GamDottedDivider(
            color: Colors.white.withValues(alpha: 0.2),
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.s2),
          ),
          const SizedBox(height: AppSpacing.s2),
          _infoRow(Icons.phone_iphone_rounded, family.mobileNumber),
          const SizedBox(height: AppSpacing.s2),
          _infoRow(Icons.location_on_rounded, [
            if (family.villageText?.isNotEmpty == true) family.villageText!,
            if (family.addressLine1?.isNotEmpty == true) family.addressLine1!,
            if (family.city.isNotEmpty) family.city,
            if (family.state.isNotEmpty) family.state,
          ].join(', ')),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.06, end: 0);
  }

  Widget _infoRow(IconData icon, String value) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 14, color: context.clrSand100),
          const SizedBox(width: AppSpacing.s3),
          Expanded(
            child: Text(value,
                style: AppTextStyles.bodySmall(context.clrSand100)),
          ),
        ],
      );

  Widget _buildSectionHeader(FamilyModel family, int count) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Family Members',
                style: AppTextStyles.title(context.clrInk)),
            Text('$count member${count == 1 ? '' : 's'}',
                style: AppTextStyles.bodySmall(context.clrInk4)),
          ],
        ),
        GamButton(
          'Add Member',
          icon: Icons.add_rounded,
          size: GamButtonSize.small,
          onPressed: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) =>
                      AddFamilyMemberScreen(familyHeadId: family.userId)),
            );
            _loadData();
          },
        ),
      ],
    ).animate().fadeIn(delay: 200.ms);
  }

  Widget _buildMemberCard(
      FamilyModel family, FamilyMemberModel member, int index) {
    final isSelf = member.relationship == 'Self';
    final isMarried = member.coupleId != null;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s3),
      child: GamCard(
        surface: GamSurface.cream,
        elevation: 1,
        padding: AppSpacing.listRowPadding,
        onTap: isSelf
            ? null
            : () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddFamilyMemberScreen(
                      familyHeadId: family.userId,
                      memberToEdit: member.toJson(),
                    ),
                  ),
                );
                _loadData();
              },
        child: Row(
          children: [
            GamAvatar(
              name: member.fullName,
              imageUrl: member.profileImageUrl,
              size: 44,
              hue: isSelf ? 30 : 200,
            ),
            const SizedBox(width: AppSpacing.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(member.fullName,
                      style: AppTextStyles.title(context.clrInk)),
                  const SizedBox(height: 2),
                  Text(member.relationship,
                      style: AppTextStyles.bodySmall(context.clrInk3)),
                  if (isMarried)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: GamChip(
                        'Coupled',
                        tone: GamChipTone.sindoor,
                        icon: Icons.favorite_rounded,
                        compact: true,
                      ),
                    ),
                ],
              ),
            ),
            if (isSelf)
              GamChip('You', tone: GamChipTone.saffron, compact: true)
            else
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _actionBtn(
                    icon: Icons.edit_rounded,
                    color: AppColors.saffron500,
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AddFamilyMemberScreen(
                            familyHeadId: family.userId,
                            memberToEdit: member.toJson(),
                          ),
                        ),
                      );
                      _loadData();
                    },
                  ),
                  const SizedBox(width: AppSpacing.s2),
                  _actionBtn(
                    icon: Icons.delete_outline_rounded,
                    color: AppColors.error,
                    onPressed: () => _deleteMember(member),
                  ),
                ],
              ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: (300 + index * 60).ms).slideX(
        begin: 0.04, end: 0, curve: Curves.easeOutQuart);
  }

  Widget _actionBtn(
      {required IconData icon,
      required Color color,
      required VoidCallback onPressed}) {
    return InkWell(
      onTap: onPressed,
      borderRadius: AppRadii.card,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.s2),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: AppRadii.card,
        ),
        child: Icon(icon, size: 17, color: color),
      ),
    );
  }

  Widget _buildEmptyMembers() {
    return GamCard(
      surface: GamSurface.sand,
      padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.s10, horizontal: AppSpacing.s8),
      child: Column(
        children: [
          SvgPicture.asset('assets/svg/empty_rangoli.svg', width: 100),
          const SizedBox(height: AppSpacing.s5),
          Text('No members yet',
              style: AppTextStyles.title(context.clrInk),
              textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.s2),
          Text('Add family members using the button above.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall(context.clrInk3)),
        ],
      ),
    ).animate().fadeIn(delay: 400.ms);
  }

  Widget _buildEmptyState(String msg) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset('assets/svg/empty_rangoli.svg', width: 120),
            const SizedBox(height: AppSpacing.s8),
            Text('Family unavailable',
                style: AppTextStyles.headline(context.clrInk),
                textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.s3),
            Text(msg,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium(context.clrInk3)),
          ],
        ),
      ),
    ).animate().fadeIn();
  }
}
