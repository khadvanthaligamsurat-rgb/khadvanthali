import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_colors.dart';
import '../../providers/theme_provider.dart';

/// A compact icon button that toggles between light and dark mode.
/// Drop it into any AppBar's `actions` list.
class GamThemeToggle extends StatelessWidget {
  const GamThemeToggle({super.key, this.iconColor});
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
        final isDark = themeProvider.isDarkMode;
        return IconButton(
          tooltip: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, anim) => RotationTransition(
              turns: anim,
              child: ScaleTransition(scale: anim, child: child),
            ),
            child: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              key: ValueKey<bool>(isDark),
              color: iconColor ?? (isDark ? AppColors.haldi : context.clrInk3),
              size: 20,
            ),
          ),
          onPressed: () => themeProvider.toggleTheme(),
        );
      },
    );
  }
}
