import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';
import '../../config/app_spacing.dart';
import '../../providers/auth_provider.dart';
import '../../providers/celebration_provider.dart';
import '../../models/celebration_model.dart';
import '../../utils/responsive.dart';
import '../../utils/role_helper.dart';
import '../../widgets/aangan/aangan.dart';
import '../family/family_management_screen.dart';
import '../celebrations/celebration_gallery_screen.dart';
import 'package:gam/l10n/app_localizations.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.embedded = false, this.onNavigateTo});

  final bool embedded;
  final ValueChanged<int>? onNavigateTo;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    if (user == null) return const SizedBox.shrink();

    final dark = Theme.of(context).brightness == Brightness.dark;
    final hPad = Responsive.horizontalPadding(context);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: context.clrParchment,
      appBar: GamAppBar(
        englishTitle: l10n?.appTitle ?? 'Khadvanthali Family',
        gujaratiTitle: '',
        automaticallyImplyLeading: !embedded,
        bottomDivider: false,
        actions: [
          // Notification Action Button
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                tooltip: l10n?.notifications ?? 'Notifications',
                icon: Icon(
                  Icons.notifications_none_rounded,
                  color: dark ? AppColors.saffron400 : AppColors.saffron600,
                  size: 21,
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n?.noNewNotifications ?? 'No new notifications')),
                  );
                },
              ),
              Positioned(
                right: 12,
                top: 12,
                child: Container(
                  width: 7.5,
                  height: 7.5,
                  decoration: BoxDecoration(
                    color: AppColors.sindoor,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: dark ? AppColors.darkParchment : context.clrParchment,
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.sindoor.withValues(alpha: 0.7),
                        blurRadius: 4,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(child: _HeroBanner(user: user)),
          SliverToBoxAdapter(child: _CelebrationCarousel()),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(hPad, 24, hPad, 0),
            sliver: SliverToBoxAdapter(
              child: ContentConstraint(
                maxWidth: kMaxContentWidth,
                child: _buildBody(context, user),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 64)),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, dynamic user) {
    final isWide     = Responsive.isTabletOrDesktop(context);
    final isDesktop  = Responsive.isDesktop(context);
    final l10n = AppLocalizations.of(context);

    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GamEyebrow(l10n?.quickAccess ?? 'Quick Access', color: AppColors.saffron600),
                const SizedBox(height: 14),
                _QuickActionsGrid(user: user, cols: isDesktop ? 3 : 2, onNavigateTo: onNavigateTo),
              ],
            ),
          ),
          const SizedBox(width: 24),
          SizedBox(
            width: 272,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GamEyebrow(l10n?.highlights ?? 'Highlights', color: AppColors.saffron600),
                const SizedBox(height: 14),
                _HighlightCard(
                  icon: Icons.diversity_3_rounded,
                  color: AppColors.saffron600,
                  title: l10n?.communityNetwork ?? 'Community Network',
                  body: l10n?.communityNetworkDesc ?? 'Connect with family members, join groups, and share updates across the GAM community.',
                ),
                const SizedBox(height: 12),
                _HighlightCard(
                  icon: Icons.emoji_events_rounded,
                  color: AppColors.haldi,
                  title: l10n?.academicRankings ?? 'Academic Rankings',
                  body: l10n?.academicRankingsDesc ?? 'Celebrate achievements and track academic excellence within your community.',
                ),
                const SizedBox(height: 12),
                _HighlightCard(
                  icon: Icons.campaign_rounded,
                  color: AppColors.sindoor,
                  title: l10n?.communityPosts ?? 'Community Posts',
                  body: l10n?.communityPostsDesc ?? 'Post and discover announcements, services, and opportunities from members.',
                ),
              ],
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GamEyebrow(l10n?.quickAccess ?? 'Quick Access', color: AppColors.saffron600),
        const SizedBox(height: 14),
        _QuickActionsGrid(user: user, cols: 2, onNavigateTo: onNavigateTo),
        const SizedBox(height: 28),
        GamEyebrow(l10n?.aboutTheCommunity ?? 'About the Community', color: AppColors.saffron600),
        const SizedBox(height: 14),
        _HighlightCard(
          icon: Icons.diversity_3_rounded,
          color: AppColors.saffron600,
          title: l10n?.communityNetwork ?? 'Community Network',
          body: l10n?.communityNetworkDesc ?? 'Connect with family members, join groups, and share updates across the GAM community.',
        ),
        const SizedBox(height: 12),
        _HighlightCard(
          icon: Icons.emoji_events_rounded,
          color: AppColors.haldi,
          title: l10n?.academicRankings ?? 'Academic Rankings',
          body: l10n?.academicRankingsDesc ?? 'Celebrate achievements and track academic excellence within your community.',
        ),
        const SizedBox(height: 12),
        _HighlightCard(
          icon: Icons.campaign_rounded,
          color: AppColors.sindoor,
          title: l10n?.communityPosts ?? 'Community Posts',
          body: l10n?.communityPostsDesc ?? 'Post and discover announcements, services, and opportunities from members.',
        ),
      ],
    );
  }
}

// ─── Hero Banner ──────────────────────────────────────────────────────────────

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({required this.user});
  final dynamic user;

  String _greeting(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final h = DateTime.now().hour;
    if (h < 12) return l10n?.goodMorning ?? 'Good morning';
    if (h < 17) return l10n?.goodAfternoon ?? 'Good afternoon';
    return l10n?.goodEvening ?? 'Good evening';
  }

  String _welcomeName(dynamic user) {
    if (user.fullName != null && (user.fullName as String).trim().isNotEmpty) {
      return (user.fullName as String).trim().split(' ')[0];
    }
    final email = user.email as String;
    final prefix = email.split('@')[0];
    if (prefix.isEmpty) return 'Member';
    return prefix[0].toUpperCase() + prefix.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    final hPad   = Responsive.horizontalPadding(context);
    final isWide = Responsive.isTabletOrDesktop(context);

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0F172A),
            Color(0xFF1E293B),
            Color(0xFF334155),
          ],
        ),
      ),
      child: Stack(
        children: [
          // Faint mandala motif
          Positioned(
            right: -30, top: -30,
            child: SvgPicture.asset(
              'assets/svg/motif_mandala.svg', width: 200,
              colorFilter: ColorFilter.mode(
                AppColors.saffron500.withValues(alpha: 0.08), BlendMode.srcIn,
              ),
            ),
          ),
          Positioned(
            left: -20, bottom: -20,
            child: SvgPicture.asset(
              'assets/svg/motif_lotus.svg', width: 120,
              colorFilter: ColorFilter.mode(
                AppColors.saffron600.withValues(alpha: 0.08), BlendMode.srcIn,
              ),
            ),
          ),
          
          // Content
          Padding(
            padding: EdgeInsets.fromLTRB(hPad, 24, hPad, 28),
            child: ContentConstraint(
              maxWidth: kMaxContentWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Personalized Profile / Greeting row inside the hero banner
                  Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.saffron400.withValues(alpha: 0.8),
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.saffron400.withValues(alpha: 0.2),
                              blurRadius: 8,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: GamAvatar(
                          name: _welcomeName(user),
                          imageUrl: user.profileImageUrl,
                          size: 52,
                          hue: 30,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _greeting(context),
                              style: AppTextStyles.bodySmall(AppColors.saffron300).copyWith(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.2,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              user.fullName != null && (user.fullName as String).trim().isNotEmpty
                                  ? user.fullName as String
                                  : _welcomeName(user),
                              style: AppTextStyles.headline(Colors.white).copyWith(
                                fontSize: isWide ? 22 : 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    AppLocalizations.of(context)?.heroSubtitle1 ?? 'Connect, Celebrate & Grow',
                    style: AppTextStyles.displayMedium(Colors.white).copyWith(
                      fontSize: isWide ? 26 : 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppLocalizations.of(context)?.heroSubtitle2 ?? 'Welcome to Aangan — the digital courtyard of the GAM Community.',
                    style: AppTextStyles.bodySmall(Colors.white.withValues(alpha: 0.7)),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _RoleBadge(role: user.role.value as String),
                      _DateChip(),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 450.ms);
  }
}

// ─── Role Badge ───────────────────────────────────────────────────────────────

class _RoleBadge extends StatelessWidget {
  const _RoleBadge({required this.role});
  final String role;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.saffron500.withValues(alpha: 0.18),
        borderRadius: AppRadii.chip,
        border: Border.all(color: AppColors.saffron500.withValues(alpha: 0.35)),
      ),
      child: Text(
        role.toUpperCase(),
        style: AppTextStyles.eyebrow(AppColors.saffron200).copyWith(fontSize: 9),
      ),
    );
  }
}

// ─── Date Chip ────────────────────────────────────────────────────────────────

class _DateChip extends StatelessWidget {
  const _DateChip();

  @override
  Widget build(BuildContext context) {
    final date = DateFormat('EEE, d MMM yyyy').format(DateTime.now());
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: AppRadii.chip,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.calendar_today_rounded, size: 11,
              color: AppColors.darkInk3),
          const SizedBox(width: 5),
          Text(date, style: AppTextStyles.labelMedium(AppColors.darkInk3)
              .copyWith(fontSize: 11)),
        ],
      ),
    );
  }
}

// ─── Celebration Carousel ─────────────────────────────────────────────────────

class _CelebrationCarousel extends StatefulWidget {
  @override
  State<_CelebrationCarousel> createState() => _CelebrationCarouselState();
}

class _CelebrationCarouselState extends State<_CelebrationCarousel> {
  final _pageCtrl = PageController();
  int _currentPage = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CelebrationProvider>().loadActive();
    });
  }

  void _startAutoPlay(int count) {
    _timer?.cancel();
    if (count <= 1) return;
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted) return;
      final next = (_currentPage + 1) % count;
      _pageCtrl.animateToPage(next,
          duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final celebrations = context.watch<CelebrationProvider>().active;
    if (celebrations.isEmpty) return const SizedBox.shrink();

    _startAutoPlay(celebrations.length);

    final hPad = Responsive.horizontalPadding(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(hPad, 20, hPad, 10),
          child: GamChip(AppLocalizations.of(context)?.celebrations ?? 'Celebrations',
              tone: GamChipTone.haldi, icon: Icons.celebration_rounded),
        ),
        SizedBox(
          height: 188,
          child: PageView.builder(
            controller: _pageCtrl,
            itemCount: celebrations.length,
            onPageChanged: (i) => setState(() => _currentPage = i),
            itemBuilder: (_, i) => _CelebrationCard(celebration: celebrations[i]),
          ),
        ),
        if (celebrations.length > 1)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(celebrations.length, (i) {
                final sel = i == _currentPage;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: sel ? 18 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: sel ? AppColors.haldi : context.clrBorder,
                    borderRadius: AppRadii.chip,
                  ),
                );
              }),
            ),
          ),
        const SizedBox(height: 4),
      ],
    ).animate().fadeIn(duration: 400.ms);
  }
}

class _CelebrationCard extends StatelessWidget {
  const _CelebrationCard({required this.celebration});
  final CelebrationModel celebration;

  @override
  Widget build(BuildContext context) {
    final hPad  = Responsive.horizontalPadding(context);
    final images = celebration.imageUrls;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: hPad),
      child: GestureDetector(
        onTap: () => Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute(builder: (_) => CelebrationGalleryScreen(celebration: celebration))),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: AppRadii.hero,
            border: Border.all(color: AppColors.haldi.withValues(alpha: 0.3)),
            boxShadow: AppShadows.level2,
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              images.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: images.first, fit: BoxFit.cover,
                      placeholder: (_, _) => Container(
                        color: AppColors.haldiSoft,
                        child: const Center(child: CircularProgressIndicator(color: AppColors.haldi)),
                      ),
                      errorWidget: (_, _, _) => Container(
                        color: AppColors.haldiSoft,
                        child: const Icon(Icons.celebration_rounded, color: AppColors.haldi, size: 48),
                      ),
                    )
                  : Container(
                      color: AppColors.haldiSoft,
                      child: const Icon(Icons.celebration_rounded, color: AppColors.haldi, size: 48),
                    ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter, end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.black.withValues(alpha: 0.65)],
                      stops: const [0.35, 1.0],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 14, right: 14, bottom: 12,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(celebration.title,
                          style: AppTextStyles.title(Colors.white),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                    ),
                    if (images.length > 1)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.40),
                          borderRadius: AppRadii.button,
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.photo_library_rounded, size: 12, color: Colors.white),
                            const SizedBox(width: 4),
                            Text('${images.length}',
                                style: AppTextStyles.labelMedium(Colors.white)),
                          ],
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

// ─── Quick Actions Grid ───────────────────────────────────────────────────────

class _QuickAction {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.gujarati,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String gujarati;
  final Color color;
  final VoidCallback onTap;
}

class _QuickActionsGrid extends StatelessWidget {
  const _QuickActionsGrid({
    required this.user,
    required this.cols,
    this.onNavigateTo,
  });
  final dynamic user;
  final int cols;
  final ValueChanged<int>? onNavigateTo;

  @override
  Widget build(BuildContext context) {
    final actions = _buildActions(context, user);
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cols,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: cols >= 3 ? 1.55 : 1.4,
      ),
      itemCount: actions.length,
      itemBuilder: (_, i) => _ActionCard(action: actions[i], delay: i * 55),
    );
  }

  List<_QuickAction> _buildActions(BuildContext context, dynamic user) {
    final isAdmin = RoleHelper.canApproveUsers(user);
    final l10n = AppLocalizations.of(context);

    return [
      _QuickAction(
        icon: Icons.emoji_events_rounded,
        label: l10n?.results ?? 'Results',
        gujarati: '',
        color: AppColors.haldi,
        onTap: () => onNavigateTo?.call(1),
      ),
      _QuickAction(
        icon: Icons.health_and_safety_rounded,
        label: l10n?.sos ?? 'SOS',
        gujarati: '',
        color: Colors.red,
        onTap: () => context.push('/sos'),
      ),
      _QuickAction(
        icon: Icons.groups_2_rounded,
        label: l10n?.groups ?? 'Groups',
        gujarati: '',
        color: AppColors.saffron600,
        onTap: () => onNavigateTo?.call(2),
      ),
      _QuickAction(
        icon: Icons.campaign_rounded,
        label: l10n?.posts ?? 'Posts',
        gujarati: '',
        color: AppColors.sindoor,
        onTap: () => onNavigateTo?.call(3),
      ),
      _QuickAction(
        icon: Icons.family_restroom_rounded,
        label: l10n?.family ?? 'Family',
        gujarati: '',
        color: AppColors.mehndi,
        onTap: () => Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute(builder: (_) => const FamilyManagementScreen())),
      ),
      if (isAdmin)
        _QuickAction(
          icon: Icons.admin_panel_settings_rounded,
          label: l10n?.admin ?? 'Admin',
          gujarati: '',
          color: AppColors.saffron700,
          onTap: () => onNavigateTo?.call(4),
        ),
    ];
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({required this.action, required this.delay});
  final _QuickAction action;
  final int delay;

  @override
  Widget build(BuildContext context) {
    return GamCard(
      surface: GamSurface.paper,
      elevation: 1,
      padding: const EdgeInsets.all(14),
      onTap: action.onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: action.color.withValues(alpha: 0.12),
              borderRadius: AppRadii.card,
            ),
            child: Icon(action.icon, color: action.color, size: 20),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(action.label, style: AppTextStyles.title(context.clrInk)
                  .copyWith(fontWeight: FontWeight.w600, fontSize: 14)),
              if (action.gujarati.isNotEmpty) ...[
                const SizedBox(height: 1),
                Text(action.gujarati,
                    style: AppTextStyles.gujarati(context.clrInk4, size: 11),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ],
            ],
          ),
        ],
      ),
    )
    .animate()
    .fadeIn(delay: Duration(milliseconds: delay), duration: 350.ms)
    .slideY(begin: 0.10, end: 0,
        delay: Duration(milliseconds: delay), curve: Curves.easeOutQuart);
  }
}

// ─── Highlight Card ───────────────────────────────────────────────────────────

class _HighlightCard extends StatelessWidget {
  const _HighlightCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return GamCard(
      surface: GamSurface.paper,
      elevation: 1,
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: AppRadii.card,
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.labelLarge(context.clrInk)),
                const SizedBox(height: 3),
                Text(body, style: AppTextStyles.bodySmall(context.clrInk3)
                    .copyWith(height: 1.45)),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.06, end: 0);
  }
}
