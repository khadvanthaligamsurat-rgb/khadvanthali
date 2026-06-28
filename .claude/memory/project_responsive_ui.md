---
name: GAM Responsive UI Architecture
description: Responsive UI system added — breakpoints, shell, embedded screens
type: project
---

Responsive UI implemented across all 3 form factors (mobile/tablet/desktop).

**Why:** UI was showing too large with no layout adaptation for wider screens.

**How to apply:** Follow existing patterns when adding new screens:
- Use `Responsive.isMobile/isTablet/isDesktop(context)` for conditional logic
- Use `ContentConstraint` widget to cap content width at `kMaxContentWidth`
- Use `ResponsiveLayout(mobile:, tablet:, desktop:)` for entirely different layouts
- All constants live in `lib/utils/responsive.dart`

## Shell architecture (`main_dashboard_screen.dart`)
- **Mobile**: `NavigationBar` (bottom) + `IndexedStack` of section Navigators
- **Tablet**: `NavigationRail` (left, 72px) + `IndexedStack`
- **Desktop**: Full sidebar (`_Sidebar`, 260px) + `IndexedStack`
- Each section has its own `GlobalKey<NavigatorState>` so detail pushes stay within the section

## `embedded` parameter pattern
Screens used inside the shell accept `embedded: bool` (default false).
When `embedded: true`, `automaticallyImplyLeading: false` hides the back button.
Screens with this param: FamilyManagementScreen, GroupsListScreen, AdvertisementFeedScreen, ProfileScreen, ApprovalQueueScreen, AdminMembersScreen, AdminSurnameRequestsScreen, AdminVillageRequestsScreen.

## Login screen
Three distinct layouts in `lib/screens/auth/login_screen.dart`:
- Mobile: centered card, decorative circles
- Tablet: centered card, max-width 520px
- Desktop: left brand panel (gradient) + right login card (split layout)
