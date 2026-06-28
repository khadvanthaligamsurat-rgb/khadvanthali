import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../providers/app_build_provider.dart';
import '../../utils/role_helper.dart';
import '../../utils/responsive.dart';
import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';
import '../../config/app_spacing.dart';
import '../../widgets/aangan/aangan.dart';
import '../../widgets/app_update_checker.dart';
import 'package:gam/l10n/app_localizations.dart';

// ─── Nav Destination ──────────────────────────────────────────────────────────

class _Destination {
  const _Destination({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.gujaratiLabel,
    this.adminOnly = false,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final String gujaratiLabel;
  final bool adminOnly;
}

// ─── Main Shell ───────────────────────────────────────────────────────────────

class MainDashboardScreen extends StatefulWidget {
  final StatefulNavigationShell navigationShell;

  const MainDashboardScreen({super.key, required this.navigationShell});

  @override
  State<MainDashboardScreen> createState() => _MainDashboardScreenState();
}

class _MainDashboardScreenState extends State<MainDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppBuildProvider>().checkForUpdate();
    });
  }

  List<_Destination> _buildDestinations(dynamic user, AppLocalizations? l10n) {
    return <_Destination>[
      _Destination(
        icon: Icons.home_outlined,
        selectedIcon: Icons.home_rounded,
        label: l10n?.home ?? 'Home',
        gujaratiLabel: '',
      ),
      _Destination(
        icon: Icons.emoji_events_outlined,
        selectedIcon: Icons.emoji_events_rounded,
        label: l10n?.results ?? 'Results',
        gujaratiLabel: '',
      ),
      _Destination(
        icon: Icons.groups_2_outlined,
        selectedIcon: Icons.groups_2_rounded,
        label: l10n?.groups ?? 'Groups',
        gujaratiLabel: '',
      ),
      _Destination(
        icon: Icons.campaign_outlined,
        selectedIcon: Icons.campaign_rounded,
        label: l10n?.posts ?? 'Posts',
        gujaratiLabel: '',
      ),
      if (RoleHelper.canApproveUsers(user))
        _Destination(
          icon: Icons.admin_panel_settings_outlined,
          selectedIcon: Icons.admin_panel_settings_rounded,
          label: l10n?.admin ?? 'Admin',
          gujaratiLabel: '',
          adminOnly: true,
        ),
      _Destination(
        icon: Icons.person_outline_rounded,
        selectedIcon: Icons.person_rounded,
        label: l10n?.profile ?? 'Profile',
        gujaratiLabel: '',
      ),
    ];
  }

  void _onSelect(int index, bool isAdmin) {
    int branchIndex = index;
    if (!isAdmin && index >= 4) {
      branchIndex = index + 1; // Map Profile to branch 5 since Admin branch (4) is hidden in UI
    }
    
    if (widget.navigationShell.currentIndex == branchIndex) {
      widget.navigationShell.goBranch(
        branchIndex,
        initialLocation: branchIndex == widget.navigationShell.currentIndex,
      );
    } else {
      widget.navigationShell.goBranch(branchIndex);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    if (user == null) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    final destinations = _buildDestinations(user, l10n);
    final isAdmin = RoleHelper.canApproveUsers(user);

    int selectedIndex = widget.navigationShell.currentIndex;
    if (!isAdmin && selectedIndex == 5) {
      selectedIndex = 4; // Map branch 5 (Profile) back to UI index 4
    }

    return AppUpdateChecker(
      child: LayoutBuilder(builder: (context, constraints) {
        if (constraints.maxWidth >= kTabletBreakpoint) {
          return _DesktopShell(
            user: user,
            destinations: destinations,
            selectedIndex: selectedIndex,
            onSelect: (idx) => _onSelect(idx, isAdmin),
            navigationShell: widget.navigationShell,
          );
        }
        if (constraints.maxWidth >= kMobileBreakpoint) {
          return _TabletShell(
            destinations: destinations,
            selectedIndex: selectedIndex,
            onSelect: (idx) => _onSelect(idx, isAdmin),
            navigationShell: widget.navigationShell,
          );
        }
        return _MobileShell(
          destinations: destinations,
          selectedIndex: selectedIndex,
          onSelect: (idx) => _onSelect(idx, isAdmin),
          navigationShell: widget.navigationShell,
        );
      }),
    );
  }
}

// ─── Mobile Shell ─────────────────────────────────────────────────────────────

class _MobileShell extends StatelessWidget {
  const _MobileShell({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelect,
    required this.navigationShell,
  });

  final List<_Destination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final Widget navigationShell;

  @override
  Widget build(BuildContext context) {
    final isKeyboardVisible = MediaQuery.of(context).viewInsets.bottom > 0;
    return Scaffold(
      backgroundColor: context.clrParchment,
      body: navigationShell,
      bottomNavigationBar: isKeyboardVisible
          ? null
          : Container(
              decoration: BoxDecoration(
                color: context.clrPaper,
                border: Border(top: BorderSide(color: context.clrBorder, width: 1)),
                boxShadow: AppShadows.level2,
              ),
              child: NavigationBar(
                selectedIndex: selectedIndex,
                onDestinationSelected: onSelect,
                backgroundColor: context.clrPaper,
                elevation: 0,
                indicatorColor: AppColors.saffron50,
                labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                destinations: destinations.map((d) {
                  final isAdmin = d.adminOnly;
                  return NavigationDestination(
                    icon: Icon(d.icon,
                        color: isAdmin ? AppColors.saffron700.withValues(alpha: 0.55) : context.clrInk4),
                    selectedIcon: Icon(d.selectedIcon,
                        color: isAdmin ? AppColors.saffron700 : AppColors.saffron600),
                    label: d.label,
                  );
                }).toList(),
              ),
            ),
    );
  }
}

// ─── Tablet Shell ─────────────────────────────────────────────────────────────

class _TabletShell extends StatelessWidget {
  const _TabletShell({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelect,
    required this.navigationShell,
  });

  final List<_Destination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final Widget navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.clrParchment,
      body: Row(
        children: [
          Container(
            width: kNavRailWidth,
            decoration: BoxDecoration(
              color: context.clrCream,
              border: Border(right: BorderSide(color: context.clrBorder, width: 1)),
            ),
            child: Column(
              children: [
                const SizedBox(height: 16),
                GamLogo(size: 36, color: AppColors.saffron500),
                const SizedBox(height: 12),
                const GamDottedDivider(padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4)),
                Expanded(
                  child: NavigationRail(
                    selectedIndex: selectedIndex,
                    onDestinationSelected: onSelect,
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    minWidth: kNavRailWidth,
                    indicatorColor: AppColors.saffron50,
                    selectedIconTheme: const IconThemeData(color: AppColors.saffron600, size: 22),
                    unselectedIconTheme: IconThemeData(color: context.clrInk3, size: 20),
                    labelType: NavigationRailLabelType.none,
                    destinations: destinations.map((d) => NavigationRailDestination(
                      icon: Icon(d.icon),
                      selectedIcon: Icon(d.selectedIcon),
                      label: Text(d.label),
                    )).toList(),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ClipRect(
              child: navigationShell,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Desktop Shell ────────────────────────────────────────────────────────────

class _DesktopShell extends StatelessWidget {
  const _DesktopShell({
    required this.user,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelect,
    required this.navigationShell,
  });

  final dynamic user;
  final List<_Destination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final Widget navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.clrParchment,
      body: Row(
        children: [
          SizedBox(
            width: kSidebarWidth,
            child: _Sidebar(
              user: user,
              destinations: destinations,
              selectedIndex: selectedIndex,
              onSelect: onSelect,
            ),
          ),
          Container(width: 1, color: context.clrBorder),
          Expanded(
            child: ClipRect(
              child: navigationShell,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Sidebar (Desktop) ────────────────────────────────────────────────────────

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.user,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelect,
  });

  final dynamic user;
  final List<_Destination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final coreItems  = destinations.where((d) => !d.adminOnly).toList();
    final adminItems = destinations.where((d) => d.adminOnly).toList();

    return Container(
      color: context.clrCream,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Brand header with GamToran decoration
          const GamToran(height: 18),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(
              children: [
                GamLogo(size: 38, color: AppColors.saffron500),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('GAM', style: AppTextStyles.title(context.clrInk).copyWith(
                      fontWeight: FontWeight.w700, fontSize: 18,
                    )),
                    Text(AppLocalizations.of(context)?.community ?? 'Community', style: AppTextStyles.eyebrow(context.clrInk4)
                        .copyWith(fontSize: 9, letterSpacing: 1.5)),
                  ],
                ),
              ],
            ),
          ),

          const GamDottedDivider(padding: EdgeInsets.symmetric(horizontal: 16, vertical: 0)),
          const SizedBox(height: AppSpacing.s2),

          // User card
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: GamCard(
              surface: GamSurface.sand,
              padding: AppSpacing.cardPaddingTight,
              elevation: 0,
              child: Row(
                children: [
                  GamAvatar(
                    name: _displayName(user.email as String),
                    imageUrl: user.profileImageUrl as String?,
                    size: 34,
                    hue: 30,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _displayName(user.email as String),
                          style: AppTextStyles.labelLarge(context.clrInk),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 1),
                        GamEyebrow(user.role.value as String, fontSize: 9),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.s3),
          const GamDottedDivider(padding: EdgeInsets.symmetric(horizontal: 16, vertical: 0)),
          const SizedBox(height: AppSpacing.s2),

          // Navigation items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              children: [
                ...coreItems.map((dest) {
                  final index = destinations.indexOf(dest);
                  return _SidebarItem(
                    icon: selectedIndex == index ? dest.selectedIcon : dest.icon,
                    label: dest.label,
                    gujaratiLabel: dest.gujaratiLabel,
                    isSelected: selectedIndex == index,
                    onTap: () => onSelect(index),
                  );
                }),
                if (adminItems.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 16, 8, 6),
                    child: Row(
                      children: [
                        Expanded(child: Container(height: 1, color: context.clrBorder)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: GamEyebrow(AppLocalizations.of(context)?.admin?.toUpperCase() ?? 'ADMIN', color: AppColors.saffron700, fontSize: 9),
                        ),
                        Expanded(child: Container(height: 1, color: context.clrBorder)),
                      ],
                    ),
                  ),
                  ...adminItems.map((dest) {
                    final index = destinations.indexOf(dest);
                    return _SidebarItem(
                      icon: selectedIndex == index ? dest.selectedIcon : dest.icon,
                      label: dest.label,
                      gujaratiLabel: dest.gujaratiLabel,
                      isSelected: selectedIndex == index,
                      isAdmin: true,
                      onTap: () => onSelect(index),
                    );
                  }),
                ],
              ],
            ),
          ),

          const GamDottedDivider(padding: EdgeInsets.symmetric(horizontal: 16, vertical: 0)),

          // Sign out
          Padding(
            padding: const EdgeInsets.all(AppSpacing.s2),
            child: _SidebarItem(
              icon: Icons.logout_rounded,
              label: AppLocalizations.of(context)?.signOut ?? 'Sign Out',
              gujaratiLabel: '',
              isSelected: false,
              isDestructive: true,
              onTap: () => context.read<AuthProvider>().signOut(),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  String _displayName(String email) {
    final prefix = email.split('@')[0];
    if (prefix.isEmpty) return 'Member';
    return prefix[0].toUpperCase() + prefix.substring(1);
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.gujaratiLabel,
    required this.isSelected,
    required this.onTap,
    this.isDestructive = false,
    this.isAdmin = false,
  });

  final IconData icon;
  final String label;
  final String gujaratiLabel;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isDestructive;
  final bool isAdmin;

  @override
  Widget build(BuildContext context) {
    final Color activeColor = isDestructive
        ? AppColors.error
        : isAdmin
            ? AppColors.saffron700
            : AppColors.saffron600;
    final Color idleColor = isDestructive
        ? AppColors.error.withValues(alpha: 0.7)
        : context.clrInk3;
    final color = isSelected ? activeColor : idleColor;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Material(
        color: isSelected
            ? (isAdmin
                ? AppColors.saffron100
                : isDestructive
                    ? AppColors.sindoorSoft
                    : AppColors.saffron50)
            : Colors.transparent,
        borderRadius: AppRadii.card,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadii.card,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            child: Row(
              children: [
                Icon(icon, size: 18, color: color),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: AppTextStyles.labelLarge(color).copyWith(
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          fontSize: 13,
                        ),
                      ),
                      if (gujaratiLabel.isNotEmpty)
                        Text(
                          gujaratiLabel,
                          style: AppTextStyles.gujarati(
                            isSelected ? color.withValues(alpha: 0.8) : context.clrInk4,
                            size: 10,
                          ),
                        ),
                    ],
                  ),
                ),
                if (isSelected)
                  Container(
                    width: 4, height: 4,
                    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
