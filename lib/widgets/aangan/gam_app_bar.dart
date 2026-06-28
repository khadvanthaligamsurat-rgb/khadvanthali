import 'package:flutter/material.dart';
import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';
import 'gam_toran.dart';
import 'gam_theme_toggle.dart';

class GamAppBar extends StatelessWidget implements PreferredSizeWidget {
  const GamAppBar({
    super.key,
    required this.englishTitle,
    required this.gujaratiTitle,
    this.leading,
    this.automaticallyImplyLeading = true,
    this.actions = const [],
    this.bottomDivider = true,
    this.titleWidget,
    this.backgroundColor,
    this.textColor,
    this.iconColor,
    this.gujaratiColor,
    this.toranColor,
  });

  final String englishTitle;
  final String gujaratiTitle;
  final Widget? leading;
  final bool automaticallyImplyLeading;
  final List<Widget> actions;
  final bool bottomDivider;
  final Widget? titleWidget;
  final Color? backgroundColor;
  final Color? textColor;
  final Color? iconColor;
  final Color? gujaratiColor;
  final Color? toranColor;

  @override
  Size get preferredSize => const Size.fromHeight(80); // 18 for Toran + 62 for Toolbar

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = textColor ?? (dark ? AppColors.darkInk : context.clrInk);
    final parchment = backgroundColor ?? (dark ? AppColors.darkParchment : context.clrParchment);
    final border = dark ? AppColors.darkBorder : context.clrBorder;
    final defaultIconColor = textColor ?? (dark ? AppColors.darkInk : context.clrInk);

    return Container(
      color: parchment,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Elegant traditional marigold/saffron Toran at the very top of all screens
          GamToran(height: 18, color: toranColor),
          
          // Main navigation bar area
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4.0),
              child: NavigationToolbar(
                centerMiddle: false,
                leading: leading ?? (automaticallyImplyLeading && Navigator.of(context).canPop()
                    ? IconButton(
                        icon: Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: defaultIconColor),
                        onPressed: () => Navigator.of(context).pop(),
                      )
                    : null),
                middle: titleWidget != null
                    ? Align(
                        alignment: Alignment.centerLeft,
                        child: titleWidget,
                      )
                    : Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (gujaratiTitle.isNotEmpty)
                              Text(
                                gujaratiTitle,
                                style: AppTextStyles.gujarati(gujaratiColor ?? AppColors.saffron600, size: 9.5)
                                    .copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.5),
                              ),
                            if (gujaratiTitle.isNotEmpty) const SizedBox(height: 1),
                            Text(
                              englishTitle,
                              style: AppTextStyles.title(ink).copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 17.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GamThemeToggle(iconColor: textColor),
                    ...actions,
                    const SizedBox(width: 8),
                  ],
                ),
              ),
            ),
          ),
          
          if (bottomDivider)
            Container(height: 1, color: border),
        ],
      ),
    );
  }
}
