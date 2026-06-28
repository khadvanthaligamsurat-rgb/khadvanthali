import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/app_colors.dart';
import '../../config/app_sizes.dart';
import '../../config/app_spacing.dart';
import '../../config/app_text_styles.dart';
import '../../providers/approval_provider.dart';
import '../../utils/responsive.dart';
import '../../widgets/aangan/aangan.dart';
import 'approval_queue_screen.dart';
import 'admin_members_screen.dart';
import 'admin_surname_requests_screen.dart';
import 'admin_village_requests_screen.dart';
import 'celebration_management_screen.dart';
import 'app_builds_management_screen.dart';

class AdminManagementScreen extends StatefulWidget {
  const AdminManagementScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<AdminManagementScreen> createState() => _AdminManagementScreenState();
}

class _AdminManagementScreenState extends State<AdminManagementScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ApprovalProvider>().loadPendingApprovals();
      context.read<ApprovalProvider>().loadApprovalStats();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ApprovalProvider>();
    final hPad = Responsive.horizontalPadding(context);
    final pendingCount = provider.pendingApprovals.length;
    final isWide = Responsive.isTabletOrDesktop(context);

    final body = CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: _AdminHeader(
            pending: pendingCount,
            stats: provider.stats,
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(hPad, 24, hPad, 48),
          sliver: SliverToBoxAdapter(
            child: ContentConstraint(
              maxWidth: kMaxContentWidth,
              child: isWide
                  ? _buildWideLayout(context, pendingCount)
                  : _buildNarrowLayout(context, pendingCount),
            ),
          ),
        ),
      ],
    );

    return Scaffold(
      backgroundColor: context.clrParchment,
      appBar: GamAppBar(
        englishTitle: 'Admin Management',
        gujaratiTitle: 'વ્યવસ્થાપક',
        automaticallyImplyLeading: !widget.embedded,
        bottomDivider: false,
      ),
      body: body,
    );
  }

  Widget _buildWideLayout(BuildContext context, int pendingCount) {
    final isDesktop = Responsive.isDesktop(context);
    final cols = isDesktop ? 2 : 2;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionLabel(text: 'Management Tools'),
        const SizedBox(height: AppSpacing.s4),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: isDesktop ? 2.0 : 1.85,
          ),
          itemCount: _buildTools(context, pendingCount).length,
          itemBuilder: (_, i) => _AdminToolCard(
            tool: _buildTools(context, pendingCount)[i],
            delay: 80 + i * 60,
          ),
        ),
      ],
    );
  }

  Widget _buildNarrowLayout(BuildContext context, int pendingCount) {
    final tools = _buildTools(context, pendingCount);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionLabel(text: 'Management Tools'),
        const SizedBox(height: AppSpacing.s4),
        ...tools.asMap().entries.map(
          (e) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.s3),
            child: _AdminToolCard(tool: e.value, delay: 80 + e.key * 60),
          ),
        ),
      ],
    );
  }

  List<_AdminTool> _buildTools(BuildContext context, int pendingCount) => [
        _AdminTool(
          title: 'Approval Queue',
          subtitle: pendingCount > 0
              ? '$pendingCount pending request${pendingCount == 1 ? '' : 's'}'
              : 'No pending requests',
          icon: Icons.how_to_reg_rounded,
          accentTone: _ToolTone.haldi,
          badge: pendingCount > 0 ? '$pendingCount' : null,
          onTap: () => Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute(builder: (_) => const ApprovalQueueScreen()),
          ),
        ),
        _AdminTool(
          title: 'All Members',
          subtitle: 'Search and manage family members',
          icon: Icons.people_alt_rounded,
          accentTone: _ToolTone.indigo,
          onTap: () => Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute(builder: (_) => const AdminMembersScreen()),
          ),
        ),
        _AdminTool(
          title: 'Surname Requests',
          subtitle: 'Review surname addition requests',
          icon: Icons.text_fields_rounded,
          accentTone: _ToolTone.peacock,
          onTap: () => Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute(builder: (_) => const AdminSurnameRequestsScreen()),
          ),
        ),
        _AdminTool(
          title: 'Village Requests',
          subtitle: 'Review village addition requests',
          icon: Icons.location_city_rounded,
          accentTone: _ToolTone.mehndi,
          onTap: () => Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute(builder: (_) => const AdminVillageRequestsScreen()),
          ),
        ),
        _AdminTool(
          title: 'Celebrations',
          subtitle: 'Add & manage celebration banners',
          icon: Icons.celebration_rounded,
          accentTone: _ToolTone.saffron,
          onTap: () => Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute(builder: (_) => const CelebrationManagementScreen()),
          ),
        ),
        _AdminTool(
          title: 'App Builds',
          subtitle: 'Publish APK builds for download',
          icon: Icons.android_rounded,
          accentTone: _ToolTone.mehndi,
          onTap: () => Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute(builder: (_) => const AppBuildsManagementScreen()),
          ),
        ),
      ];
}

// ─── Tone enum for tool card accents ─────────────────────────────────────────

enum _ToolTone { saffron, indigo, peacock, mehndi, haldi }

// ─── Section Label ────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return GamEyebrow(text, color: AppColors.saffron700, fontSize: 11);
  }
}

// ─── Admin Header ─────────────────────────────────────────────────────────────

class _AdminHeader extends StatelessWidget {
  const _AdminHeader({required this.pending, required this.stats});

  final int pending;
  final Map<String, int> stats;

  @override
  Widget build(BuildContext context) {
    final hPad = Responsive.horizontalPadding(context);
    final isWide = Responsive.isTabletOrDesktop(context);

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.saffron600, AppColors.saffron800, AppColors.saffron900],
          stops: [0.0, 0.55, 1.0],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(hPad, 20, hPad, 20),
        child: ContentConstraint(
          maxWidth: kMaxContentWidth,
          child: isWide ? _buildWide(context) : _buildNarrow(context),
        ),
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildNarrow(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.admin_panel_settings_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Admin Overview',
                  style: AppTextStyles.headline(Colors.white),
                ),
                Text(
                  'Manage your community',
                  style: AppTextStyles.bodySmall(Colors.white).copyWith(
                    color: Colors.white.withValues(alpha: 0.72),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s5),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _StatPill(
                label: 'Pending',
                value: '$pending',
                icon: Icons.hourglass_top_rounded,
                highlight: pending > 0,
              ),
              const SizedBox(width: 10),
              _StatPill(
                label: 'Approved',
                value: '${stats['approved'] ?? 0}',
                icon: Icons.check_circle_outline_rounded,
              ),
              const SizedBox(width: 10),
              _StatPill(
                label: 'Rejected',
                value: '${stats['rejected'] ?? 0}',
                icon: Icons.cancel_outlined,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWide(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.admin_panel_settings_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Admin Overview',
                        style: AppTextStyles.displayMedium(Colors.white),
                      ),
                      Text(
                        'Manage your community members and requests',
                        style: AppTextStyles.bodyMedium(Colors.white).copyWith(
                          color: Colors.white.withValues(alpha: 0.72),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 24),
        Row(
          children: [
            _StatCard(
              label: 'Pending',
              value: '$pending',
              icon: Icons.hourglass_top_rounded,
              highlight: pending > 0,
            ),
            const SizedBox(width: 10),
            _StatCard(
              label: 'Approved',
              value: '${stats['approved'] ?? 0}',
              icon: Icons.check_circle_outline_rounded,
            ),
            const SizedBox(width: 10),
            _StatCard(
              label: 'Rejected',
              value: '${stats['rejected'] ?? 0}',
              icon: Icons.cancel_outlined,
            ),
          ],
        ),
      ],
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.label,
    required this.value,
    required this.icon,
    this.highlight = false,
  });

  final String label;
  final String value;
  final IconData icon;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: highlight
            ? AppColors.haldi.withValues(alpha: 0.25)
            : Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(12),
        border: highlight
            ? Border.all(color: AppColors.haldi.withValues(alpha: 0.5))
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white.withValues(alpha: 0.8)),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: AppTextStyles.numerals(Colors.white, size: 16, weight: FontWeight.w600),
              ),
              Text(
                label,
                style: AppTextStyles.bodySmall(Colors.white).copyWith(
                  color: Colors.white.withValues(alpha: 0.72),
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    this.highlight = false,
  });

  final String label;
  final String value;
  final IconData icon;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 90,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: highlight
            ? AppColors.haldi.withValues(alpha: 0.25)
            : Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(14),
        border: highlight
            ? Border.all(color: AppColors.haldi.withValues(alpha: 0.5))
            : Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 18, color: Colors.white.withValues(alpha: 0.8)),
          const SizedBox(height: 6),
          Text(
            value,
            style: AppTextStyles.numerals(Colors.white, size: 20, weight: FontWeight.w600),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTextStyles.bodySmall(Colors.white).copyWith(
              color: Colors.white.withValues(alpha: 0.72),
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Admin Tool Model ─────────────────────────────────────────────────────────

class _AdminTool {
  const _AdminTool({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentTone,
    required this.onTap,
    this.badge,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final _ToolTone accentTone;
  final VoidCallback onTap;
  final String? badge;
}

// ─── Admin Tool Card ──────────────────────────────────────────────────────────

class _AdminToolCard extends StatelessWidget {
  const _AdminToolCard({required this.tool, required this.delay});

  final _AdminTool tool;
  final int delay;

  Color get _accent => switch (tool.accentTone) {
        _ToolTone.saffron => AppColors.saffron500,
        _ToolTone.indigo  => AppColors.saffron700,
        _ToolTone.peacock => AppColors.saffron600,
        _ToolTone.mehndi  => AppColors.mehndi,
        _ToolTone.haldi   => AppColors.haldi,
      };

  Color _accentSoft(BuildContext context) => switch (tool.accentTone) {
        _ToolTone.saffron => AppColors.saffron50,
        _ToolTone.indigo  => AppColors.saffron100,
        _ToolTone.peacock => context.clrSand100,
        _ToolTone.mehndi  => AppColors.mehndiSoft,
        _ToolTone.haldi   => AppColors.haldiSoft,
      };

  @override
  Widget build(BuildContext context) {
    final isWide = Responsive.isTabletOrDesktop(context);

    return GamCard(
      surface: GamSurface.paper,
      elevation: 1,
      padding: EdgeInsets.all(AppSizes.cardPadding(context)),
      onTap: tool.onTap,
      child: isWide ? _buildWideContent(context) : _buildNarrowContent(context),
    ).animate().fadeIn(delay: Duration(milliseconds: delay)).slideY(
        begin: 0.06, end: 0, delay: Duration(milliseconds: delay));
  }

  Widget _buildNarrowContent(BuildContext context) {
    return Row(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: _accentSoft(context),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(tool.icon, color: _accent, size: 22),
            ),
            if (tool.badge != null)
              Positioned(
                top: -4,
                right: -4,
                child: _Badge(value: tool.badge!),
              ),
          ],
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                tool.title,
                style: AppTextStyles.title(context.clrInk),
              ),
              const SizedBox(height: 3),
              Text(
                tool.subtitle,
                style: AppTextStyles.bodySmall(context.clrInk3),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        Icon(
          Icons.chevron_right_rounded,
          size: 20,
          color: context.clrInk4,
        ),
      ],
    );
  }

  Widget _buildWideContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: _accentSoft(context),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(tool.icon, color: _accent, size: 22),
                ),
                if (tool.badge != null)
                  Positioned(
                    top: -4,
                    right: -4,
                    child: _Badge(value: tool.badge!),
                  ),
              ],
            ),
            const Spacer(),
            Icon(Icons.arrow_forward_rounded, size: 16, color: _accent),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tool.title, style: AppTextStyles.title(context.clrInk)),
            const SizedBox(height: 4),
            Text(
              tool.subtitle,
              style: AppTextStyles.bodySmall(context.clrInk3).copyWith(height: 1.4),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.value});
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.haldi,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        value,
        style: AppTextStyles.eyebrow(Colors.white).copyWith(fontSize: 9),
      ),
    );
  }
}
