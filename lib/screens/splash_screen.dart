import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../config/app_colors.dart';
import '../config/app_text_styles.dart';
import '../config/app_spacing.dart';
import '../widgets/aangan/gam_toran.dart';
import '../widgets/aangan/gam_kolam.dart';
import '../widgets/aangan/gam_logo.dart';
import 'package:gam/l10n/app_localizations.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback onFinish;
  const SplashScreen({super.key, required this.onFinish});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 3200), widget.onFinish);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.clrParchment,
      body: Stack(
        children: [
          // Kolam corner decorations
          Positioned(top: -20, left: -20,
            child: GamKolamCorner(size: 160, color: AppColors.saffron500, opacity: 0.12)
                .animate().fadeIn(duration: 1400.ms)),
          Positioned(bottom: -20, right: -20,
            child: GamKolamCorner(size: 160, color: AppColors.saffron600, opacity: 0.10)
                .animate().fadeIn(delay: 300.ms, duration: 1400.ms)),

          // Mandala SVG faint bg
          Positioned.fill(
            child: Center(
              child: SvgPicture.asset(
                'assets/svg/motif_mandala.svg',
                width: 340,
                colorFilter: ColorFilter.mode(
                  AppColors.saffron500.withValues(alpha: 0.06),
                  BlendMode.srcIn,
                ),
              ).animate().fadeIn(delay: 200.ms, duration: 1600.ms)
                .scale(begin: const Offset(0.85, 0.85), end: const Offset(1, 1), duration: 1800.ms),
            ),
          ),

          // Top toran
          const Positioned(top: 0, left: 0, right: 0, child: GamToran(height: 24)),

          // Center content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // GAM hex logo
                GamLogo(size: 88, color: AppColors.saffron500)
                    .animate()
                    .scale(duration: 800.ms, curve: Curves.elasticOut, begin: const Offset(0.6, 0.6))
                    .fadeIn(duration: 400.ms),

                const SizedBox(height: AppSpacing.s8),

                // App name
                Text(
                  'Khadvanthali Family',
                  style: AppTextStyles.displayMedium(context.clrInk).copyWith(
                    letterSpacing: 2,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                )
                .animate()
                .fadeIn(delay: 400.ms, duration: 600.ms)
                .slideY(begin: 0.15, end: 0, delay: 400.ms, duration: 500.ms),

                const SizedBox(height: AppSpacing.s2),

                // Dotted rule
                Container(
                  width: 48, height: 1.5,
                  color: AppColors.saffron500,
                ).animate().scaleX(delay: 600.ms, duration: 500.ms),

                const SizedBox(height: AppSpacing.s3),

                // Gujarati subtitle
                Text(
                  'ખડવંથલી પરિવાર',
                  style: AppTextStyles.gujarati(context.clrInk3, size: 16).copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                )
                .animate()
                .fadeIn(delay: 800.ms, duration: 600.ms),
              ],
            ),
          ),

          // Bottom loading indicator
          Positioned(
            bottom: 52,
            left: 0, right: 0,
            child: Column(
              children: [
                SizedBox(
                  width: 22, height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.saffron500.withValues(alpha: 0.6),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  AppLocalizations.of(context)?.loading ?? 'Loading…',
                  style: AppTextStyles.bodySmall(context.clrInk4),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 1400.ms),

          // Bottom toran (flipped)
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: Transform.flip(
              flipY: true,
              child: const GamToran(height: 24),
            ),
          ),
        ],
      ),
    );
  }
}
