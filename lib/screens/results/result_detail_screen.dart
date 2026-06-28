import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../config/app_colors.dart';
import '../../config/app_spacing.dart';
import '../../config/app_text_styles.dart';
import '../../models/result_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/result_provider.dart';
import '../../utils/role_helper.dart';
import '../../widgets/aangan/aangan.dart';

import '../../models/family_member_model.dart';
import '../../config/supabase_config.dart';
import '../admin/admin_member_detail_screen.dart';

class ResultDetailScreen extends StatefulWidget {
  const ResultDetailScreen({super.key, required this.result});

  final ResultModel result;

  @override
  State<ResultDetailScreen> createState() => _ResultDetailScreenState();
}

class _ResultDetailScreenState extends State<ResultDetailScreen> {
  FamilyMemberModel? _studentMember;
  bool _loadingMember = true;

  @override
  void initState() {
    super.initState();
    _loadStudentMember();
  }

  Future<void> _loadStudentMember() async {
    try {
      final client = SupabaseConfig.client;
      // 1. Try to load by studentUserId
      if (widget.result.studentUserId != null) {
        final data = await client
            .from('family_members')
            .select()
            .eq('user_id', widget.result.studentUserId!)
            .maybeSingle();
        if (data != null) {
          if (mounted) {
            setState(() {
              _studentMember = FamilyMemberModel.fromJson(data);
              _loadingMember = false;
            });
            return;
          }
        }
      }

      // 2. Try to load by matching studentName
      final name = widget.result.studentName.trim();
      final parts = name.split(RegExp(r'\s+'));
      if (parts.isNotEmpty) {
        final first = parts.first;
        final last = parts.last;
        dynamic data;
        if (parts.length >= 2) {
          final list = await client
              .from('family_members')
              .select()
              .or('and(first_name.ilike.%$last%,surname_text.ilike.%$first%),and(first_name.ilike.%$first%,surname_text.ilike.%$last%),and(first_name.ilike.%$first%,father_name.ilike.%$last%)')
              .limit(1);
          if (list != null && list.isNotEmpty) {
            data = list.first;
          }
        } else {
          final list = await client
              .from('family_members')
              .select()
              .ilike('first_name', '%$first%')
              .limit(1);
          if (list != null && list.isNotEmpty) {
            data = list.first;
          }
        }

        if (data != null && mounted) {
          setState(() {
            _studentMember = FamilyMemberModel.fromJson(data);
          });
        }
      }
    } catch (e) {
      debugPrint('Error loading student member: $e');
    } finally {
      if (mounted) {
        setState(() => _loadingMember = false);
      }
    }
  }

  ResultModel get result => widget.result;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final isOwnerOrAdmin = user != null &&
        (user.id == result.uploadedById || RoleHelper.canApproveUsers(user));

    return Scaffold(
      backgroundColor: context.clrParchment,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: result.imageUrl != null ? 260 : 0,
            pinned: true,
            backgroundColor: AppColors.saffron700,
            surfaceTintColor: Colors.transparent,
            foregroundColor: context.clrCream,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'વિગત',
                  style: AppTextStyles.gujarati(AppColors.saffron200, size: 9)
                      .copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.3),
                ),
                Text(
                  'Result Details',
                  style: AppTextStyles.title(context.clrCream)
                      .copyWith(fontWeight: FontWeight.w700, fontSize: 17),
                ),
              ],
            ),
            bottom: PreferredSize(
              preferredSize: Size.fromHeight(1),
              child: Divider(height: 1, color: context.clrBorder),
            ),
            leading: IconButton(
              icon: Icon(Icons.arrow_back_rounded,
                  color: context.clrCream),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              const GamThemeToggle(),
              IconButton(
                icon: Icon(Icons.share_rounded, color: context.clrCream),
                onPressed: () => Share.share(
                  'Check out ${result.studentName}\'s result: '
                  '${result.percentage?.toStringAsFixed(1) ?? ''}% '
                  'in ${result.standard} (${result.year})',
                ),
              ),
              if (isOwnerOrAdmin)
                PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert_rounded,
                      color: context.clrCream),
                  color: context.clrPaper,
                  shape: RoundedRectangleBorder(
                      borderRadius: AppRadii.cardLarge),
                  onSelected: (val) => _handleAction(context, val),
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'edit',
                      child: Text('Edit',
                          style: AppTextStyles.bodyMedium(context.clrInk)),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text('Delete',
                          style:
                              AppTextStyles.bodyMedium(AppColors.error)),
                    ),
                  ],
                ),
            ],
            flexibleSpace: result.imageUrl != null
                ? FlexibleSpaceBar(
                    background: CachedNetworkImage(
                      imageUrl: result.imageUrl!,
                      fit: BoxFit.cover,
                      placeholder: (_, _) =>
                          Container(color: AppColors.saffron700),
                      errorWidget: (_, _, _) => Container(
                        color: AppColors.saffron700,
                        child: const Icon(Icons.broken_image_rounded,
                            color: AppColors.saffron200, size: 48),
                      ),
                    ),
                  )
                : null,
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.s5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeroCard(context),
                  const SizedBox(height: AppSpacing.s4),
                  _buildStudentProfileSection(context),
                  const SizedBox(height: AppSpacing.s4),
                  if (result.percentage != null) ...[
                    _buildPercentageCard(context),
                    const SizedBox(height: AppSpacing.s4),
                  ],
                  if (result.subjects.isNotEmpty) ...[
                    _buildSubjectsTable(context),
                    const SizedBox(height: AppSpacing.s4),
                  ],
                  if (result.schoolName != null)
                    _buildInfoRow(context, Icons.school_rounded, 'School',
                        result.schoolName!),
                  const SizedBox(height: AppSpacing.s12),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentProfileSection(BuildContext context) {
    if (_loadingMember) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.s4),
          child: CircularProgressIndicator(color: AppColors.saffron500),
        ),
      );
    }

    if (_studentMember == null) return const SizedBox.shrink();

    final m = _studentMember!;
    final name = m.fullNameWithFather;
    final relationship = m.relationship;
    final gender = m.gender;
    final bloodGroup = m.bloodGroup?.value;
    final village = m.villageText ?? m.city ?? 'Native';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GamEyebrow('Student Profile', color: AppColors.saffron700, fontSize: 10),
        const SizedBox(height: AppSpacing.s2),
        GamCard(
          surface: GamSurface.paper,
          elevation: 2,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AdminMemberDetailScreen(member: m.toJson()),
              ),
            );
          },
          padding: const EdgeInsets.all(AppSpacing.s4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  GamAvatar(
                    name: name,
                    imageUrl: m.profileImageUrl,
                    size: 52,
                    hue: 30,
                  ),
                  const SizedBox(width: AppSpacing.s4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                name,
                                style: AppTextStyles.title(context.clrInk).copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.verified_rounded,
                              color: AppColors.mehndi,
                              size: 16,
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Relationship: $relationship',
                          style: AppTextStyles.bodySmall(context.clrInk3),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: context.clrInk4,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s3),
              const GamDottedDivider(padding: EdgeInsets.zero),
              const SizedBox(height: AppSpacing.s3),
              Wrap(
                spacing: AppSpacing.s2,
                runSpacing: AppSpacing.s2,
                children: [
                  if (gender != null)
                    GamChip(
                      gender,
                      tone: GamChipTone.neutral,
                      icon: gender.toLowerCase() == 'male'
                          ? Icons.male_rounded
                          : gender.toLowerCase() == 'female'
                              ? Icons.female_rounded
                              : Icons.transgender_rounded,
                      compact: true,
                    ),
                  if (bloodGroup != null)
                    GamChip(
                      'Blood: $bloodGroup',
                      tone: GamChipTone.sindoor,
                      icon: Icons.bloodtype_rounded,
                      compact: true,
                    ),
                  if (village.isNotEmpty)
                    GamChip(
                      village,
                      tone: GamChipTone.saffron,
                      icon: Icons.location_on_rounded,
                      compact: true,
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeroCard(BuildContext context) {
    final rank = result.rank;
    return GamCard(
      surface: GamSurface.ink,
      elevation: 2,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(result.studentName,
                    style: AppTextStyles.headline(context.clrCream)),
                const SizedBox(height: AppSpacing.s2),
                Text(
                  '${result.standard} • ${result.year}',
                  style: AppTextStyles.bodyMedium(context.clrInk3
                      .withValues(alpha: 0.6)),
                ),
              ],
            ),
          ),
          if (rank != null) ...[
            const SizedBox(width: AppSpacing.s4),
            _buildRankBadge(rank),
          ],
        ],
      ),
    );
  }

  Widget _buildRankBadge(int rank) {
    final medalColors = [
      const Color(0xFFFFD700),
      const Color(0xFFC0C0C0),
      const Color(0xFFCD7F32),
    ];
    final color = rank <= 3 ? medalColors[rank - 1] : AppColors.saffron400;

    return Column(
      children: [
        if (rank <= 3)
          SvgPicture.asset(
            'assets/svg/icon_trophy.svg',
            width: 36,
            height: 36,
            colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
          )
        else
          Icon(Icons.emoji_events_rounded, color: color, size: 36),
        const SizedBox(height: 4),
        Text(
          'Rank #$rank',
          style: AppTextStyles.numerals(color,
              size: 13, weight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildPercentageCard(BuildContext context) {
    final pct = result.percentage!.clamp(0.0, 100.0) / 100.0;
    final tone = pct >= 0.75
        ? GamChipTone.mehndi
        : pct >= 0.5
            ? GamChipTone.saffron
            : GamChipTone.haldi;
    final color = pct >= 0.75
        ? AppColors.mehndi
        : pct >= 0.5
            ? AppColors.primary
            : AppColors.haldi;

    return GamCard(
      surface: GamSurface.paper,
      elevation: 2,
      child: Row(
        children: [
          SizedBox(
            width: 80,
            height: 80,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: pct,
                  strokeWidth: 8,
                  backgroundColor: context.clrSand100,
                  color: color,
                ),
                Center(
                  child: Text(
                    '${result.percentage!.toStringAsFixed(0)}%',
                    style: AppTextStyles.numerals(color,
                        size: 15, weight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.s5),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Overall Performance',
                    style: AppTextStyles.bodySmall(context.clrInk3)),
                const SizedBox(height: 4),
                Text(
                  '${result.percentage!.toStringAsFixed(2)}%',
                  style: AppTextStyles.numerals(context.clrInk,
                      size: 24, weight: FontWeight.w600),
                ),
                if (result.grade != null) ...[
                  const SizedBox(height: 6),
                  GamChip('Grade: ${result.grade}', tone: tone),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubjectsTable(BuildContext context) {
    return GamCard(
      surface: GamSurface.paper,
      elevation: 1,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.s4,
                AppSpacing.s4, AppSpacing.s4, AppSpacing.s2),
            child: Text('Subjects',
                style: AppTextStyles.title(context.clrInk)),
          ),
          Divider(height: 1, color: context.clrBorder),
          ...result.subjects.asMap().entries.map((e) {
            final idx = e.key;
            final s = e.value;
            final isLast = idx == result.subjects.length - 1;
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s4,
                      vertical: AppSpacing.s3),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(s.subject,
                            style:
                                AppTextStyles.bodyMedium(context.clrInk)),
                      ),
                      if (s.marksObtained != null && s.totalMarks != null)
                        Text(
                          '${s.marksObtained}/${s.totalMarks}',
                          style: AppTextStyles.numerals(AppColors.primary,
                              size: 13, weight: FontWeight.bold),
                        ),
                      if (s.grade != null) ...[
                        const SizedBox(width: AppSpacing.s2),
                        GamChip(s.grade!,
                            tone: GamChipTone.saffron, compact: true),
                      ],
                    ],
                  ),
                ),
                if (!isLast)
                  Divider(
                      height: 1,
                      indent: AppSpacing.s4,
                      endIndent: AppSpacing.s4,
                      color: context.clrBorder),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s3),
      child: Row(
        children: [
          Icon(icon, size: 16, color: context.clrInk4),
          const SizedBox(width: AppSpacing.s2),
          Text('$label: ',
              style: AppTextStyles.bodyMedium(context.clrInk3)),
          Expanded(
            child: Text(value,
                style: AppTextStyles.bodyMedium(context.clrInk)
                    .copyWith(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  void _handleAction(BuildContext context, String action) {
    if (action == 'delete') {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: context.clrPaper,
          shape:
              RoundedRectangleBorder(borderRadius: AppRadii.hero),
          title: Text('Delete Result',
              style: AppTextStyles.headline(context.clrInk)),
          content: Text('Are you sure you want to delete this result?',
              style: AppTextStyles.bodyMedium(context.clrInk3)),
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
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s3),
                  Expanded(
                    child: GamButton(
                      'Delete',
                      variant: GamButtonStyle.destructive,
                      fullWidth: true,
                      onPressed: () async {
                        Navigator.pop(ctx);
                        await context
                            .read<ResultProvider>()
                            .loadResults();
                        if (context.mounted) Navigator.pop(context);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
  }
}
