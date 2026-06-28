import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'dart:ui';
import '../../config/app_colors.dart';
import '../../config/app_spacing.dart';
import '../../config/app_text_styles.dart';
import '../../providers/result_provider.dart';
import '../../models/result_model.dart';
import '../../widgets/aangan/aangan.dart';
import 'upload_result_screen.dart';
import 'result_detail_screen.dart';

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ResultProvider>().loadRankings();
    });
  }

  Future<void> _openUpload() async {
    final provider = context.read<ResultProvider>();
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const UploadResultScreen()),
    );
    if (mounted) provider.loadRankings();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ResultProvider>();
    final currentYear = DateTime.now().year;
    final years = List.generate(6, (i) => currentYear - i);

    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Premium background gradient
    final bgGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: isDark
          ? [AppColors.darkParchment, const Color(0xFF140D07)]
          : [AppColors.parchment, const Color(0xFFF3E8D5)],
    );

    final body = Container(
      decoration: BoxDecoration(gradient: bgGradient),
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildPremiumAppBar(context, isDark),

          if (provider.allTimeRankings.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: _buildSectionHeader(
                'Hall of Fame',
                'All-Time Top Performers',
                Icons.stars_rounded,
                context,
              ),
            ),
            SliverToBoxAdapter(
              child: _buildAllTimeRankings(provider.allTimeRankings, isDark),
            ),
          ],

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.s4),
              child: _buildYearlyHeader(provider, years, context, isDark),
            ),
          ),

          if (provider.isLoading)
            const SliverFillRemaining(
              child: Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            )
          else if (provider.rankings.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _buildEmptyState(context),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s4,
                AppSpacing.s3,
                AppSpacing.s4,
                AppSpacing.s6,
              ),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  return _PremiumRankCard(
                        result: provider.rankings[index],
                        rank: index + 1,
                        isDark: isDark,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ResultDetailScreen(
                              result: provider.rankings[index],
                            ),
                          ),
                        ),
                      )
                      .animate()
                      .fadeIn(delay: Duration(milliseconds: index * 50))
                      .slideX(begin: 0.05, end: 0, curve: Curves.easeOutQuad);
                }, childCount: provider.rankings.length),
              ),
            ),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: Colors.transparent, // Background handled by Container
      body: body,
      floatingActionButton: FloatingActionButton(
        onPressed: _openUpload,
        backgroundColor: AppColors.primary,
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(
          Icons.add_chart_rounded,
          color: Colors.white,
          size: 28,
        ),
      ).animate().scale(delay: 400.ms, curve: Curves.easeOutBack),
    );
  }

  Widget _buildPremiumAppBar(BuildContext context, bool isDark) {
    if (widget.embedded) {
      return const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.s6));
    }

    return SliverAppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      pinned: true,
      expandedHeight: 120,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s4,
          vertical: AppSpacing.s3,
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'પરિણામ',
                  style: AppTextStyles.gujarati(
                    AppColors.saffron500,
                    size: 10,
                  ).copyWith(fontWeight: FontWeight.w800, letterSpacing: 0.5),
                ).animate().fadeIn(delay: 100.ms).slideX(begin: -0.2),
                Text(
                  'Results & Rankings',
                  style:
                      AppTextStyles.title(
                        isDark ? Colors.white : AppColors.ink,
                      ).copyWith(
                        fontWeight: FontWeight.w800,
                        fontSize: 22,
                        letterSpacing: -0.5,
                      ),
                ).animate().fadeIn(delay: 200.ms).slideX(begin: -0.1),
              ],
            ),
          ],
        ),
        background: Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              right: -30,
              top: -20,
              child:
                  Icon(
                    Icons.emoji_events_rounded,
                    size: 140,
                    color: AppColors.saffron500.withOpacity(0.05),
                  ).animate().rotate(
                    begin: -0.1,
                    end: 0.05,
                    duration: 2.seconds,
                    curve: Curves.easeInOutSine,
                  ),
            ),
          ],
        ),
      ),
      actions: const [
        Padding(
          padding: EdgeInsets.only(right: AppSpacing.s2),
          child: GamThemeToggle(),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(
    String title,
    String subtitle,
    IconData icon,
    BuildContext context,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s4,
        AppSpacing.s4,
        AppSpacing.s4,
        AppSpacing.s3,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  gradient: AppColors.marigoldGlow,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.saffron500.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(icon, color: Colors.white, size: 18),
              ),
              const SizedBox(width: AppSpacing.s2),
              Text(
                title,
                style:
                    AppTextStyles.headline(
                      isDark ? Colors.white : AppColors.ink,
                    ).copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
              ),
            ],
          ).animate().fadeIn().slideX(begin: 0.1),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: AppTextStyles.bodyMedium(
              isDark ? AppColors.darkInk4 : AppColors.ink3,
            ),
          ).animate().fadeIn(delay: 100.ms),
        ],
      ),
    );
  }

  Widget _buildYearlyHeader(
    ResultProvider provider,
    List<int> years,
    BuildContext context,
    bool isDark,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s4,
        0,
        AppSpacing.s4,
        AppSpacing.s4,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Yearly Results',
                  style:
                      AppTextStyles.headline(
                        isDark ? Colors.white : AppColors.ink,
                      ).copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                ).animate().fadeIn(),
                const SizedBox(height: 4),
                Text(
                  'Explore rankings by academic year',
                  style: AppTextStyles.bodyMedium(
                    isDark ? AppColors.darkInk4 : AppColors.ink3,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ).animate().fadeIn(delay: 100.ms),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.s3),
          _buildPremiumYearDropdown(
            provider,
            years,
            context,
            isDark,
          ).animate().scale(delay: 200.ms),
        ],
      ),
    );
  }

  Widget _buildPremiumYearDropdown(
    ResultProvider provider,
    List<int> years,
    BuildContext context,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s3,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkPaper.withOpacity(0.8) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? Colors.white12
              : AppColors.borderStrong.withOpacity(0.5),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowColor.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: provider.selectedYear,
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: isDark ? Colors.white70 : AppColors.ink3,
          ),
          elevation: 8,
          borderRadius: BorderRadius.circular(16),
          style: AppTextStyles.bodyMedium(
            isDark ? Colors.white : AppColors.ink,
          ).copyWith(fontWeight: FontWeight.w700, fontSize: 16),
          dropdownColor: isDark ? AppColors.darkPaper : Colors.white,
          onChanged: (int? newValue) {
            if (newValue != null) {
              provider.setYear(newValue);
              provider.loadRankings();
            }
          },
          items: years.map<DropdownMenuItem<int>>((int value) {
            return DropdownMenuItem<int>(value: value, child: Text('$value  '));
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildAllTimeRankings(List<ResultModel> allTimeRankings, bool isDark) {
    return SizedBox(
      height: 200,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s4,
          vertical: AppSpacing.s2,
        ),
        itemCount: allTimeRankings.length,
        itemBuilder: (context, index) {
          final result = allTimeRankings[index];
          return Padding(
            padding: const EdgeInsets.only(right: AppSpacing.s3),
            child:
                _PremiumAllTimeRankCard(
                      result: result,
                      rank: index + 1,
                      isDark: isDark,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ResultDetailScreen(result: result),
                        ),
                      ),
                    )
                    .animate()
                    .fadeIn(delay: Duration(milliseconds: index * 60))
                    .slideX(begin: 0.15, end: 0, curve: Curves.easeOutQuart),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isDark ? AppColors.darkPaper : Colors.white,
              boxShadow: [
                BoxShadow(
                  color: AppColors.saffron500.withOpacity(0.1),
                  blurRadius: 30,
                  spreadRadius: 10,
                ),
              ],
            ),
            child: SvgPicture.asset(
              'assets/svg/icon_trophy.svg',
              width: 80,
              height: 80,
              colorFilter: const ColorFilter.mode(
                AppColors.saffron300,
                BlendMode.srcIn,
              ),
            ).animate().scale(duration: 800.ms, curve: Curves.elasticOut),
          ),
          const SizedBox(height: AppSpacing.s5),
          Text(
            'No results yet',
            style: AppTextStyles.headline(
              isDark ? Colors.white : AppColors.ink,
            ).copyWith(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpacing.s2),
          Text(
            'Be the first to upload a result!',
            style: AppTextStyles.bodyMedium(
              isDark ? AppColors.darkInk4 : AppColors.ink3,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Premium All Time Rank Card ────────────────────────────────────────────────────────

class _PremiumAllTimeRankCard extends StatelessWidget {
  const _PremiumAllTimeRankCard({
    required this.result,
    required this.rank,
    required this.isDark,
    required this.onTap,
  });

  final ResultModel result;
  final int rank;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isFirst = rank == 1;
    final isSecond = rank == 2;
    final isThird = rank == 3;
    final isMedal = isFirst || isSecond || isThird;

    Gradient? bgGradient;
    Color borderColor = Colors.transparent;

    if (isFirst) {
      bgGradient = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFF7D6), Color(0xFFFFD700), Color(0xFFF9A826)],
      );
      borderColor = const Color(0xFFFFD700);
    } else if (isSecond) {
      bgGradient = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFF5F5F5), Color(0xFFC0C0C0), Color(0xFF9E9E9E)],
      );
      borderColor = const Color(0xFFC0C0C0);
    } else if (isThird) {
      bgGradient = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFDEBDE), Color(0xFFCD7F32), Color(0xFFA0522D)],
      );
      borderColor = const Color(0xFFCD7F32);
    } else {
      bgGradient = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? [AppColors.darkPaper, const Color(0xFF241910)]
            : [Colors.white, const Color(0xFFF9F7F2)],
      );
      borderColor = isDark ? Colors.white12 : AppColors.border.withOpacity(0.5);
    }

    final textColor = isMedal
        ? const Color(0xFF333333)
        : (isDark ? Colors.white : AppColors.ink);
    final subTextColor = isMedal
        ? const Color(0xFF666666)
        : (isDark ? Colors.white70 : AppColors.ink3);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 150,
        decoration: BoxDecoration(
          gradient: bgGradient,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: borderColor.withOpacity(0.5), width: 1.5),
          boxShadow: [
            if (isMedal)
              BoxShadow(
                color: borderColor.withOpacity(0.4),
                blurRadius: 15,
                offset: const Offset(0, 6),
              )
            else
              BoxShadow(
                color: AppColors.shadowColor.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              if (isMedal)
                Positioned(
                  right: -20,
                  top: -20,
                  child:
                      Icon(
                            Icons.star_rounded,
                            size: 100,
                            color: Colors.white.withOpacity(0.2),
                          )
                          .animate(onPlay: (controller) => controller.repeat())
                          .rotate(duration: 8.seconds, curve: Curves.linear),
                ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.s3),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: isMedal
                            ? Colors.white.withOpacity(0.4)
                            : (isDark ? Colors.white10 : AppColors.parchment),
                        shape: BoxShape.circle,
                        boxShadow: isMedal
                            ? [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                            : [],
                      ),
                      child: Center(
                        child: isMedal
                            ? Icon(
                                Icons.emoji_events_rounded,
                                color: borderColor,
                                size: 28,
                              )
                            : Text(
                                '#$rank',
                                style: AppTextStyles.numerals(
                                  textColor,
                                  size: 16,
                                  weight: FontWeight.w800,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s3),
                    Text(
                      result.studentName,
                      style: AppTextStyles.title(textColor).copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${result.standard} • ${result.year}',
                      style: AppTextStyles.bodySmall(
                        subTextColor,
                      ).copyWith(fontSize: 11, fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                    const Spacer(),
                    if (result.percentage != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isMedal
                              ? Colors.white.withOpacity(0.5)
                              : (isDark ? Colors.white10 : AppColors.saffron50),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${result.percentage!.toStringAsFixed(1)}%',
                          style: AppTextStyles.numerals(
                            isMedal
                                ? borderColor.withOpacity(0.9).withBlue(50)
                                : AppColors.primary,
                            size: 16,
                            weight: FontWeight.w900,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Premium Yearly Rank Card ────────────────────────────────────────────────────────

class _PremiumRankCard extends StatelessWidget {
  const _PremiumRankCard({
    required this.result,
    required this.rank,
    required this.isDark,
    required this.onTap,
  });

  final ResultModel result;
  final int rank;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isFirst = rank == 1;
    final isSecond = rank == 2;
    final isThird = rank == 3;
    final isMedal = isFirst || isSecond || isThird;

    Color medalColor = Colors.transparent;
    if (isFirst)
      medalColor = const Color(0xFFFFD700);
    else if (isSecond)
      medalColor = const Color(0xFFC0C0C0);
    else if (isThird)
      medalColor = const Color(0xFFCD7F32);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s3),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkPaper : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isMedal
                  ? medalColor.withOpacity(0.5)
                  : (isDark
                        ? Colors.white12
                        : AppColors.borderStrong.withOpacity(0.3)),
              width: isMedal ? 1.5 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: isMedal
                    ? medalColor.withOpacity(isDark ? 0.2 : 0.15)
                    : AppColors.shadowColor.withOpacity(0.04),
                blurRadius: isMedal ? 12 : 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              children: [
                if (isMedal)
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    width: 6,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [medalColor.withOpacity(0.5), medalColor],
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.s3),
                  child: Row(
                    children: [
                      const SizedBox(width: AppSpacing.s1),
                      _buildRankBadge(isMedal, medalColor),
                      const SizedBox(width: AppSpacing.s3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              result.studentName,
                              style:
                                  AppTextStyles.title(
                                    isDark ? Colors.white : AppColors.ink,
                                  ).copyWith(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.2,
                                  ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  Icons.school_rounded,
                                  size: 14,
                                  color: isDark
                                      ? AppColors.darkInk4
                                      : AppColors.ink3,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  result.standard,
                                  style: AppTextStyles.bodySmall(
                                    isDark
                                        ? AppColors.darkInk4
                                        : AppColors.ink3,
                                  ).copyWith(fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  width: 4,
                                  height: 4,
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? AppColors.darkInk4
                                        : AppColors.ink3,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${result.year}',
                                  style: AppTextStyles.bodySmall(
                                    isDark
                                        ? AppColors.darkInk4
                                        : AppColors.ink3,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (result.percentage != null) ...[
                        const SizedBox(width: AppSpacing.s2),
                        _buildPercentageIndicator(),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRankBadge(bool isMedal, Color medalColor) {
    if (isMedal) {
      return Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: medalColor.withOpacity(0.15),
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Text(
            '$rank',
            style: AppTextStyles.numerals(
              medalColor.withOpacity(0.9).withBlue(50),
              size: 18,
              weight: FontWeight.w900,
            ),
          ),
        ),
      );
    }

    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: isDark ? Colors.white10 : AppColors.sand50,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          '$rank',
          style: AppTextStyles.numerals(
            isDark ? AppColors.darkInk3 : AppColors.ink3,
            size: 16,
            weight: FontWeight.w800,
          ),
        ),
      ),
    );
  }

  Widget _buildPercentageIndicator() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              '${result.percentage!.toStringAsFixed(1)}',
              style: AppTextStyles.numerals(
                AppColors.primary,
                size: 20,
                weight: FontWeight.w900,
              ),
            ),
            Text(
              '%',
              style: AppTextStyles.numerals(
                AppColors.primary,
                size: 14,
                weight: FontWeight.w700,
              ),
            ),
          ],
        ),
        if (result.grade != null && result.grade!.isNotEmpty) ...[
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: _gradeColor(result.grade!).withOpacity(0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              'Grade ${result.grade}',
              style: AppTextStyles.bodySmall(
                _gradeColor(result.grade!),
              ).copyWith(fontSize: 10, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ],
    );
  }

  Color _gradeColor(String grade) {
    switch (grade.toUpperCase()) {
      case 'A+':
      case 'A':
        return AppColors.mehndi;
      case 'B+':
      case 'B':
        return AppColors.saffron500;
      case 'C':
        return AppColors.haldi;
      default:
        return AppColors.peacock;
    }
  }
}
