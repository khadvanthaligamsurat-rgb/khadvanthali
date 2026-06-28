import 'package:flutter/material.dart';

// Breakpoints
const double kMobileBreakpoint = 600;
const double kTabletBreakpoint = 1024;
const double kMaxContentWidth = 1280.0;
const double kFormContentWidth = 720.0;
const double kNarrowContentWidth = 560.0;
const double kSidebarWidth = 260.0;
const double kNavRailWidth = 72.0;

class Responsive {
  Responsive._();

  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < kMobileBreakpoint;

  static bool isTablet(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return w >= kMobileBreakpoint && w < kTabletBreakpoint;
  }

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= kTabletBreakpoint;

  static bool isTabletOrDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= kMobileBreakpoint;

  static double horizontalPadding(BuildContext context) {
    if (isDesktop(context)) return 40;
    if (isTablet(context)) return 32;
    return 20;
  }

  static double verticalPadding(BuildContext context) {
    if (isDesktop(context)) return 40;
    if (isTablet(context)) return 32;
    return 24;
  }

  static int gridColumns(BuildContext context,
      {int mobile = 1, int tablet = 2, int desktop = 3}) {
    if (isDesktop(context)) return desktop;
    if (isTablet(context)) return tablet;
    return mobile;
  }

  static double fontSize(BuildContext context, double base) {
    if (isDesktop(context)) return base * 1.05;
    return base;
  }

  /// Returns one of three values based on current breakpoint.
  static T value<T>(
    BuildContext context, {
    required T mobile,
    required T tablet,
    required T desktop,
  }) {
    if (isDesktop(context)) return desktop;
    if (isTablet(context)) return tablet;
    return mobile;
  }

  /// Padding for full-page scrollable bodies.
  static EdgeInsets pagePadding(BuildContext context) => EdgeInsets.symmetric(
        horizontal: horizontalPadding(context),
        vertical: verticalPadding(context),
      );
}

/// Renders different widgets depending on screen width.
class ResponsiveLayout extends StatelessWidget {
  const ResponsiveLayout({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
  });

  final Widget mobile;
  final Widget? tablet;
  final Widget? desktop;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    if (w >= kTabletBreakpoint) return desktop ?? tablet ?? mobile;
    if (w >= kMobileBreakpoint) return tablet ?? mobile;
    return mobile;
  }
}

/// Centers content with a max-width cap. Use inside screen bodies.
class ContentConstraint extends StatelessWidget {
  const ContentConstraint({
    super.key,
    required this.child,
    this.maxWidth = kMaxContentWidth,
    this.padding,
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    Widget content = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    );
    if (padding != null) {
      content = Padding(padding: padding!, child: content);
    }
    return Align(alignment: Alignment.topCenter, child: content);
  }
}

/// Full-page scrollable body with responsive horizontal padding and max-width.
/// Drop-in replacement for SingleChildScrollView + ContentConstraint pattern.
class ResponsivePageBody extends StatelessWidget {
  const ResponsivePageBody({
    super.key,
    required this.child,
    this.maxWidth = kMaxContentWidth,
    this.physics,
    this.extraBottomPadding = 48,
  });

  final Widget child;
  final double maxWidth;
  final ScrollPhysics? physics;
  final double extraBottomPadding;

  @override
  Widget build(BuildContext context) {
    final hPad = Responsive.horizontalPadding(context);
    final vPad = Responsive.verticalPadding(context);
    return SingleChildScrollView(
      physics: physics ?? const BouncingScrollPhysics(),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Padding(
            padding: EdgeInsets.fromLTRB(hPad, vPad, hPad, extraBottomPadding),
            child: child,
          ),
        ),
      ),
    );
  }
}
