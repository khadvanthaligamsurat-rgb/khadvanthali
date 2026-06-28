import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../config/app_colors.dart';
import '../../config/app_spacing.dart';
import '../../config/app_text_styles.dart';
import '../../providers/result_provider.dart';
import '../../models/result_model.dart';
import '../../utils/responsive.dart';
import '../../widgets/aangan/aangan.dart';
import '../results/upload_result_screen.dart';
import '../results/result_detail_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  static const _standards = [
    'All', '1st', '2nd', '3rd', '4th', '5th', '6th', '7th', '8th',
    '9th', '10th SSC', '11th', '12th HSC',
  ];

  bool _showRankingsOnly = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    final provider = context.read<ResultProvider>();
    provider.loadRankings();
    provider.loadResults();
  }

  Future<void> _openUpload() async {
    await Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(builder: (_) => const UploadResultScreen()),
    );
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ResultProvider>();
    final currentYear = DateTime.now().year;
    final years = List.generate(6, (i) => currentYear - i);

    return Scaffold(
      backgroundColor: context.clrParchment,
      appBar: GamAppBar(
        englishTitle: 'Results & Rankings',
        gujaratiTitle: 'પરિણામ',
        automaticallyImplyLeading: !widget.embedded,
        bottomDivider: false,
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── Header Banner ────────────────────────────────────────
          SliverToBoxAdapter(
            child: _RankingHeader(
              year: provider.selectedYear,
              totalCount: provider.rankings.length,
              onUpload: _openUpload,
            ),
          ),

          // ── Year Filter ──────────────────────────────────────────
          SliverToBoxAdapter(
            child: _YearFilter(
              years: years,
              selected: provider.selectedYear,
              onSelect: (y) {
                provider.setYear(y);
                _loadData();
              },
            ),
          ),

          // ── Standard Filter ──────────────────────────────────────
          SliverToBoxAdapter(
            child: _StandardFilter(
              standards: _standards,
              selected: provider.selectedStandard,
              onSelect: (s) {
                provider.setStandard(s);
                _loadData();
              },
            ),
          ),

          // ── Segmented Control (Rankings vs All Results) ─────────
          SliverToBoxAdapter(
            child: Container(
              color: context.clrPaper,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4, vertical: AppSpacing.s2),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _showRankingsOnly = true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: _showRankingsOnly ? AppColors.saffron50 : Colors.transparent,
                          borderRadius: AppRadii.card,
                          border: Border.all(
                            color: _showRankingsOnly ? AppColors.saffron200 : Colors.transparent,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.emoji_events_rounded,
                              size: 16,
                              color: _showRankingsOnly ? AppColors.saffron700 : context.clrInk3,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Rankings',
                              style: AppTextStyles.labelLarge(
                                _showRankingsOnly ? AppColors.saffron700 : context.clrInk3,
                              ).copyWith(fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _showRankingsOnly = false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: !_showRankingsOnly ? AppColors.saffron50 : Colors.transparent,
                          borderRadius: AppRadii.card,
                          border: Border.all(
                            color: !_showRankingsOnly ? AppColors.saffron200 : Colors.transparent,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.list_alt_rounded,
                              size: 16,
                              color: !_showRankingsOnly ? AppColors.saffron700 : context.clrInk3,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'All Results',
                              style: AppTextStyles.labelLarge(
                                !_showRankingsOnly ? AppColors.saffron700 : context.clrInk3,
                              ).copyWith(fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Divider(height: 1, color: context.clrBorder),
          ),

          // ── Content ──────────────────────────────────────────────
          if (provider.isLoading)
            const SliverFillRemaining(
              child: Center(
                  child: CircularProgressIndicator(
                      color: AppColors.primary)),
            )
          else if (_showRankingsOnly) ...[
            if (provider.rankings.isEmpty)
              SliverFillRemaining(child: _buildEmpty())
            else ...[
              if (provider.rankings.isNotEmpty)
                SliverToBoxAdapter(
                  child: _Podium(top: provider.rankings.take(3).toList()),
                ),
              if (provider.rankings.length > 3)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpacing.s4, AppSpacing.s2, AppSpacing.s4,
                      AppSpacing.s6),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (_, i) {
                        final rank = i + 4;
                        final result = provider.rankings[i + 3];
                        return _RankRow(
                          result: result,
                          rank: rank,
                          delay: i * 40,
                          onTap: () => Navigator.of(context, rootNavigator: true).push(
                            MaterialPageRoute(
                                builder: (_) =>
                                    ResultDetailScreen(result: result)),
                          ),
                        );
                      },
                      childCount: provider.rankings.length - 3,
                    ),
                  ),
                ),
            ],
          ] else ...[
            if (provider.results.isEmpty)
              SliverFillRemaining(child: _buildEmpty())
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.s4, AppSpacing.s4, AppSpacing.s4,
                    AppSpacing.s6),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) {
                      final result = provider.results[i];
                      return _AllResultsFeedRow(
                        result: result,
                        delay: i * 40,
                        onTap: () => Navigator.of(context, rootNavigator: true).push(
                          MaterialPageRoute(
                              builder: (_) =>
                                  ResultDetailScreen(result: result)),
                        ),
                      );
                    },
                    childCount: provider.results.length,
                  ),
                ),
              ),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.s8)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openUpload,
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.upload_rounded, color: Colors.white),
        label: Text('Upload Result',
            style: AppTextStyles.labelLarge(Colors.white)),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(
            'assets/svg/icon_trophy.svg',
            width: 72,
            height: 72,
            colorFilter: const ColorFilter.mode(
                AppColors.saffron200, BlendMode.srcIn),
          ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),
          const SizedBox(height: AppSpacing.s4),
          Text('No results yet',
              style: AppTextStyles.headline(context.clrInk)),
          const SizedBox(height: AppSpacing.s2),
          Text('Be the first to upload a result!',
              style: AppTextStyles.bodyMedium(context.clrInk3)),
        ],
      ),
    );
  }
}

// ─── Header Banner ────────────────────────────────────────────────────────────

class _RankingHeader extends StatelessWidget {
  const _RankingHeader({
    required this.year,
    required this.totalCount,
    required this.onUpload,
  });

  final int year;
  final int totalCount;
  final VoidCallback onUpload;

  @override
  Widget build(BuildContext context) {
    final hPad = Responsive.horizontalPadding(context);

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: AppColors.marigoldGlow,
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(hPad, AppSpacing.s4, hPad, AppSpacing.s5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Academic Achievements',
                    style: AppTextStyles.headline(Colors.white).copyWith(fontSize: 16),
                  ),
                  const SizedBox(height: AppSpacing.s2),
                  Row(
                    children: [
                      _StatChip(
                          icon: Icons.calendar_today_rounded,
                          label: 'Year $year'),
                      if (totalCount > 0) ...[
                        const SizedBox(width: AppSpacing.s2),
                        _StatChip(
                            icon: Icons.people_rounded,
                            label: '$totalCount ranked'),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            Opacity(
              opacity: 0.18,
              child: SvgPicture.asset(
                'assets/svg/motif_mandala.svg',
                width: 56,
                height: 56,
                colorFilter: const ColorFilter.mode(
                    Colors.white, BlendMode.srcIn),
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 400.ms);
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: AppRadii.chip,
        border:
            Border.all(color: Colors.white.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon,
              size: 11, color: Colors.white.withValues(alpha: 0.9)),
          const SizedBox(width: 5),
          Text(label,
              style: AppTextStyles.bodySmall(Colors.white)
                  .copyWith(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

// ─── Year Filter ──────────────────────────────────────────────────────────────

class _YearFilter extends StatelessWidget {
  const _YearFilter({
    required this.years,
    required this.selected,
    required this.onSelect,
  });

  final List<int> years;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: context.clrPaper,
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.s4, AppSpacing.s3, AppSpacing.s4, AppSpacing.s2),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: years.map((year) {
            final sel = selected == year;
            return Padding(
              padding: const EdgeInsets.only(right: AppSpacing.s2),
              child: GamChip(
                '$year',
                tone: sel ? GamChipTone.saffron : GamChipTone.neutral,
                onTap: () => onSelect(year),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

// ─── Standard Filter ──────────────────────────────────────────────────────────

class _StandardFilter extends StatelessWidget {
  const _StandardFilter({
    required this.standards,
    required this.selected,
    required this.onSelect,
  });

  final List<String> standards;
  final String? selected;
  final ValueChanged<String?> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: context.clrPaper,
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.s4, 0, AppSpacing.s4, AppSpacing.s3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Divider(height: 1, color: context.clrBorder),
          const SizedBox(height: AppSpacing.s2),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: standards.map((std) {
                final value = std == 'All' ? null : std;
                final sel = selected == value;
                return Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.s2),
                  child: GamChip(
                    std,
                    tone: sel
                        ? GamChipTone.saffron
                        : GamChipTone.neutral,
                    compact: true,
                    onTap: () => onSelect(value),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Podium (Top 3) ───────────────────────────────────────────────────────────

class _Podium extends StatelessWidget {
  const _Podium({required this.top});
  final List<ResultModel> top;

  @override
  Widget build(BuildContext context) {
    final first = top[0];
    final second = top.length > 1 ? top[1] : null;
    final third = top.length > 2 ? top[2] : null;

    return Container(
      color: context.clrPaper,
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.s4, AppSpacing.s5, AppSpacing.s4, AppSpacing.s5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.s4),
            child: Row(
              children: [
                SvgPicture.asset(
                  'assets/svg/icon_trophy.svg',
                  width: 14,
                  height: 14,
                  colorFilter: const ColorFilter.mode(
                      AppColors.saffron500, BlendMode.srcIn),
                ),
                const SizedBox(width: AppSpacing.s2),
                GamEyebrow('Top Performers'),
              ],
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (second != null)
                Expanded(
                  child: _PodiumSlot(
                    result: second,
                    rank: 2,
                    height: 100,
                    medalColor: const Color(0xFFC0C0C0),
                  ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.15, end: 0),
                )
              else
                const Expanded(child: SizedBox()),
              const SizedBox(width: AppSpacing.s2),
              Expanded(
                child: _PodiumSlot(
                  result: first,
                  rank: 1,
                  height: 130,
                  medalColor: const Color(0xFFFFD700),
                  isFirst: true,
                )
                    .animate()
                    .fadeIn(duration: 400.ms)
                    .slideY(begin: 0.15, end: 0),
              ),
              const SizedBox(width: AppSpacing.s2),
              if (third != null)
                Expanded(
                  child: _PodiumSlot(
                    result: third,
                    rank: 3,
                    height: 88,
                    medalColor: const Color(0xFFCD7F32),
                  ).animate().fadeIn(delay: 160.ms).slideY(begin: 0.15, end: 0),
                )
              else
                const Expanded(child: SizedBox()),
            ],
          ),
        ],
      ),
    );
  }
}

class _PodiumSlot extends StatelessWidget {
  const _PodiumSlot({
    required this.result,
    required this.rank,
    required this.height,
    required this.medalColor,
    this.isFirst = false,
  });

  final ResultModel result;
  final int rank;
  final double height;
  final Color medalColor;
  final bool isFirst;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute(
            builder: (_) => ResultDetailScreen(result: result)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: medalColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: medalColor.withValues(alpha: 0.4),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: Text(
                '$rank',
                style: AppTextStyles.numerals(Colors.white,
                    size: 12, weight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s2),
          Container(
            height: height,
            decoration: BoxDecoration(
              color: medalColor.withValues(alpha: 0.08),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
              border: Border.all(
                  color: medalColor.withValues(alpha: 0.35)),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(6, 10, 6, 8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GamAvatar(
                    name: result.studentName,
                    size: isFirst ? 42 : 34,
                    hue: rank == 1
                        ? 40.0
                        : rank == 2
                            ? 200.0
                            : 20.0,
                  ),
                  Text(
                    result.studentName,
                    style: AppTextStyles.bodySmall(context.clrInk)
                        .copyWith(
                            fontWeight: FontWeight.w700,
                            fontSize: isFirst ? 12 : 10),
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (result.percentage != null)
                    Text(
                      '${result.percentage!.toStringAsFixed(1)}%',
                      style: AppTextStyles.numerals(medalColor,
                          size: isFirst ? 14 : 11,
                          weight: FontWeight.bold),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Rank Row (4th place and below) ──────────────────────────────────────────

class _RankRow extends StatelessWidget {
  const _RankRow({
    required this.result,
    required this.rank,
    required this.delay,
    required this.onTap,
  });

  final ResultModel result;
  final int rank;
  final int delay;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s2),
      child: GamCard(
        surface: GamSurface.paper,
        elevation: 1,
        onTap: onTap,
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s4, vertical: AppSpacing.s3),
        child: Row(
          children: [
            SizedBox(
              width: 32,
              child: Text(
                '#$rank',
                style: AppTextStyles.numerals(context.clrInk4,
                    size: 13, weight: FontWeight.w600),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(width: AppSpacing.s3),
            GamAvatar(name: result.studentName, size: 36, hue: 30),
            const SizedBox(width: AppSpacing.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    result.studentName,
                    style: AppTextStyles.title(context.clrInk),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    [
                      result.standard,
                      if (result.schoolName != null) result.schoolName!,
                    ].join(' • '),
                    style: AppTextStyles.bodySmall(context.clrInk3),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (result.percentage != null) ...[
                    const SizedBox(height: 5),
                    _PercentBar(value: result.percentage!),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.s3),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (result.percentage != null)
                  Text(
                    '${result.percentage!.toStringAsFixed(1)}%',
                    style: AppTextStyles.numerals(AppColors.primary,
                        size: 14, weight: FontWeight.bold),
                  ),
                if (result.grade != null) ...[
                  const SizedBox(height: 4),
                  GamChip(result.grade!,
                      tone: _gradeTone(result.grade!), compact: true),
                ],
              ],
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(
            delay: Duration(milliseconds: delay), duration: 280.ms)
        .slideY(
            begin: 0.05,
            end: 0,
            delay: Duration(milliseconds: delay),
            curve: Curves.easeOut);
  }

  GamChipTone _gradeTone(String grade) {
    switch (grade.toUpperCase()) {
      case 'A+':
      case 'A':
        return GamChipTone.mehndi;
      case 'B+':
      case 'B':
        return GamChipTone.saffron;
      case 'C':
        return GamChipTone.haldi;
      default:
        return GamChipTone.neutral;
    }
  }
}

class _PercentBar extends StatelessWidget {
  const _PercentBar({required this.value});
  final double value;

  @override
  Widget build(BuildContext context) {
    final fraction = (value / 100).clamp(0.0, 1.0);
    final color = value >= 75
        ? AppColors.mehndi
        : value >= 50
            ? AppColors.primary
            : AppColors.haldi;

    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: LinearProgressIndicator(
        value: fraction,
        minHeight: 3,
        backgroundColor: context.clrBorder,
        valueColor: AlwaysStoppedAnimation<Color>(color),
      ),
    );
  }
}

class _AllResultsFeedRow extends StatelessWidget {
  const _AllResultsFeedRow({
    required this.result,
    required this.delay,
    required this.onTap,
  });

  final ResultModel result;
  final int delay;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isLinked = result.studentUserId != null;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s3),
      child: GamCard(
        surface: GamSurface.paper,
        elevation: 1,
        onTap: onTap,
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s4, vertical: AppSpacing.s3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                GamAvatar(name: result.studentName, size: 40, hue: 30),
                const SizedBox(width: AppSpacing.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              result.studentName,
                              style: AppTextStyles.title(context.clrInk).copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isLinked) ...[
                            const SizedBox(width: 6),
                            GamChip(
                              'Family',
                              tone: GamChipTone.mehndi,
                              icon: Icons.people_rounded,
                              compact: true,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${result.standard} • ${result.year}',
                        style: AppTextStyles.bodySmall(context.clrInk3),
                      ),
                    ],
                  ),
                ),
                if (result.percentage != null) ...[
                  const SizedBox(width: AppSpacing.s3),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${result.percentage!.toStringAsFixed(1)}%',
                        style: AppTextStyles.numerals(AppColors.primary,
                            size: 15, weight: FontWeight.bold),
                      ),
                      if (result.grade != null) ...[
                        const SizedBox(height: 2),
                        GamChip(
                          result.grade!,
                          tone: _gradeTone(result.grade!),
                          compact: true,
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
            if (result.schoolName != null && result.schoolName!.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.s2),
              Row(
                children: [
                  Icon(Icons.school_rounded, size: 12, color: context.clrInk4),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      result.schoolName!,
                      style: AppTextStyles.bodySmall(context.clrInk4).copyWith(
                        fontStyle: FontStyle.italic,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
            if (result.percentage != null) ...[
              const SizedBox(height: AppSpacing.s3),
              _PercentBar(value: result.percentage!),
            ],
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(
            delay: Duration(milliseconds: delay), duration: 280.ms)
        .slideY(
            begin: 0.05,
            end: 0,
            delay: Duration(milliseconds: delay),
            curve: Curves.easeOut);
  }

  GamChipTone _gradeTone(String grade) {
    switch (grade.toUpperCase()) {
      case 'A+':
      case 'A':
        return GamChipTone.mehndi;
      case 'B+':
      case 'B':
        return GamChipTone.saffron;
      case 'C':
        return GamChipTone.haldi;
      default:
        return GamChipTone.neutral;
    }
  }
}
