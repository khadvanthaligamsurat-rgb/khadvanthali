import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../config/app_colors.dart';
import '../../config/app_spacing.dart';
import '../../config/app_text_styles.dart';
import '../../utils/responsive.dart';
import '../../providers/auth_provider.dart';
import '../../providers/family_provider.dart';
import '../../models/enums.dart';
import '../../widgets/aangan/aangan.dart';
import 'add_family_member_screen.dart';

class FamilyMembersSetupScreen extends StatefulWidget {
  const FamilyMembersSetupScreen({super.key});

  @override
  State<FamilyMembersSetupScreen> createState() =>
      _FamilyMembersSetupScreenState();
}

class _FamilyMembersSetupScreenState extends State<FamilyMembersSetupScreen> {
  @override
  void initState() {
    super.initState();
    _loadMembers();
  }

  Future<void> _loadMembers() async {
    final familyProvider = context.read<FamilyProvider>();
    final auth = context.read<AuthProvider>();

    if (familyProvider.currentFamily == null && auth.currentUser != null) {
      await familyProvider.loadFamilyByUserId(auth.currentUser!.id);
    }

    if (familyProvider.currentFamily != null) {
      await familyProvider.loadFamilyMembers(
        familyProvider.currentFamily!.userId,
      );

      // Auto-add head as member if not present (check is inside the provider method)
      if (mounted) {
        await familyProvider.addFamilyHeadAsMember();
      }

      // Automatically pop up spouse addition if family head is married and spouse isn't added yet
      if (mounted) {
        final head = familyProvider.familyMembers
            .where((m) => m.relationship == 'Self')
            .firstOrNull;
        final isMarried = familyProvider.currentFamily?.maritalStatus == MaritalStatus.married;
        final spouseAdded = familyProvider.familyMembers
            .any((m) => m.relationship == 'Wife' || m.relationship == 'Husband');

        if (isMarried && !spouseAdded && familyProvider.familyMembers.length == 1 && head != null) {
          final spouseRel = head.gender == 'Male' ? 'Wife' : 'Husband';
          final prefilledGender = head.gender == 'Male' ? 'Female' : 'Male';

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddFamilyMemberScreen(
                familyHeadId: familyProvider.currentFamily!.userId,
                isInitialSetup: true,
                prefilledRelationship: spouseRel,
                prefilledSurnameId: head.surnameId,
                prefilledSurnameText: head.surnameText,
                prefilledGender: prefilledGender,
                coupleWithMemberId: head.id,
              ),
            ),
          ).then((_) => _loadMembers());
        }
      }
    }
  }

  void _navigateToAddFamilyMember() async {
    final familyProvider = context.read<FamilyProvider>();
    if (familyProvider.currentFamily == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please wait for family data to load',
              style: AppTextStyles.bodyMedium(Colors.white)),
          backgroundColor: context.clrInk3,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: AppRadii.card),
        ),
      );
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddFamilyMemberScreen(
          familyHeadId: familyProvider.currentFamily!.userId,
          isInitialSetup: false,
        ),
      ),
    );
    _loadMembers();
  }

  void _completeSetup() {
    final familyProvider = context.read<FamilyProvider>();
    final otherMembers = familyProvider.familyMembers
        .where((m) => m.relationship != 'Self')
        .toList();

    if (otherMembers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please add at least one other family member.',
              style: AppTextStyles.bodyMedium(Colors.white)),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: AppRadii.card),
        ),
      );
      return;
    }

    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final hPad = Responsive.horizontalPadding(context);

    return Scaffold(
      backgroundColor: context.clrParchment,
      appBar: AppBar(
        backgroundColor: context.clrParchment,
        foregroundColor: context.clrInk,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        automaticallyImplyLeading: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('સભ્ય', style: AppTextStyles.gujarati(AppColors.saffron600, size: 9).copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.3)),
            Text('Family Members', style: AppTextStyles.title(context.clrInk).copyWith(fontWeight: FontWeight.w700, fontSize: 17)),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: context.clrBorder),
        ),
      
        actions: [const GamThemeToggle()],),
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ──────────────────────────────────────────────
            _buildHeader(),

            // ── Body ────────────────────────────────────────────────
            Expanded(
              child: Consumer<FamilyProvider>(
                builder: (context, fp, _) {
                  if (fp.isLoading) {
                    return const Center(
                      child: CircularProgressIndicator(
                          color: AppColors.saffron500),
                    );
                  }

                  final members = fp.familyMembers;
                  if (members.isEmpty) {
                    return _buildEmptyState();
                  }

                  return ListView.separated(
                    padding: EdgeInsets.symmetric(
                        horizontal: hPad, vertical: AppSpacing.s4),
                    itemCount: members.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.s2),
                    itemBuilder: (context, index) {
                      final member = members[index];
                      final isSelf = member.relationship == 'Self';
                      return GamCard(
                        surface: GamSurface.cream,
                        elevation: 1,
                        padding: AppSpacing.listRowPadding,
                        child: Row(
                          children: [
                            GamAvatar(
                              name: member.fullName,
                              imageUrl: member.profileImageUrl,
                              size: 42,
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
                                      style: AppTextStyles.bodySmall(
                                          context.clrInk3)),
                                ],
                              ),
                            ),
                            if (isSelf)
                              GamChip('Head',
                                  tone: GamChipTone.saffron, compact: true)
                            else
                              GamChip('Member',
                                  tone: GamChipTone.saffron, compact: true),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            // ── Bottom action bar ────────────────────────────────────
            _buildActionBar(hPad),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      color: context.clrParchment,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GamToran(),
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.s6, AppSpacing.s4, AppSpacing.s6, AppSpacing.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GamEyebrow('Step 3 of 3'),
                const SizedBox(height: AppSpacing.s1),
                Text('Add Family Members',
                    style: AppTextStyles.headline(context.clrInk)),
                const SizedBox(height: AppSpacing.s2),
                Text(
                  'Please add all your family members to complete the setup.',
                  style: AppTextStyles.bodySmall(context.clrInk3),
                ),
              ],
            ),
          ),
          GamDottedDivider(padding: EdgeInsets.zero),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset('assets/svg/empty_rangoli.svg', width: 120),
            const SizedBox(height: AppSpacing.s6),
            Text('No members added yet',
                style: AppTextStyles.headline(context.clrInk),
                textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.s2),
            Text(
              'Tap "Add Family Member" below to get started.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall(context.clrInk3),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionBar(double hPad) {
    return Consumer<FamilyProvider>(
      builder: (context, fp, _) {
        final otherCount = fp.familyMembers
            .where((m) => m.relationship != 'Self')
            .length;

        return Container(
          padding: EdgeInsets.fromLTRB(
              hPad, AppSpacing.s3, hPad, AppSpacing.s6),
          decoration: BoxDecoration(
            color: context.clrParchment,
            border: Border(
              top: BorderSide(color: context.clrBorder, width: 1),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GamButton(
                'Add Family Member',
                variant: GamButtonStyle.secondary,
                size: GamButtonSize.large,
                icon: Icons.person_add_rounded,
                fullWidth: true,
                onPressed: _navigateToAddFamilyMember,
              ),
              const SizedBox(height: AppSpacing.s3),
              GamButton(
                otherCount > 0
                    ? 'Complete Setup ($otherCount added)'
                    : 'Complete Setup',
                size: GamButtonSize.large,
                fullWidth: true,
                trailing: Icons.check_circle_rounded,
                onPressed: _completeSetup,
              ),
            ],
          ),
        );
      },
    );
  }
}
