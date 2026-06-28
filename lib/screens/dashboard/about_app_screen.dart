import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';
import '../../widgets/aangan/aangan.dart';
import '../../utils/responsive.dart';

class AboutAppScreen extends StatelessWidget {
  const AboutAppScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? AppColors.darkInk : context.clrInk;
    final ink3 = dark ? AppColors.darkInk3 : context.clrInk3;
    final ink4 = dark ? AppColors.darkInk4 : context.clrInk4;

    return Scaffold(
      backgroundColor: context.clrParchment,
      appBar: const GamAppBar(
        englishTitle: 'About App',
        gujaratiTitle: 'એપ્લિકેશન વિશે',
        automaticallyImplyLeading: true,
        bottomDivider: false,
      ),
      body: ResponsivePageBody(
        maxWidth: kNarrowContentWidth,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 10),

            // ── Hero Banner ──
            Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Decorative Marigold Blossoms
                  Positioned(
                    left: -20,
                    top: -10,
                    child: GamMarigold(
                      size: 20,
                      color: AppColors.saffron400.withValues(alpha: 0.3),
                    ),
                  ),
                  Positioned(
                    right: -20,
                    bottom: -10,
                    child: GamMarigold(
                      size: 24,
                      color: AppColors.saffron500.withValues(alpha: 0.3),
                    ),
                  ),

                  // Brand Logo Hexagon
                  const GamLogo(size: 84)
                      .animate()
                      .scale(duration: 650.ms, curve: Curves.elasticOut)
                      ..rotate(begin: -0.2, end: 0, duration: 650.ms, curve: Curves.elasticOut),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ── App Titles ──
            Text(
              'Aangan',
              style: AppTextStyles.displayMedium(ink).copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ).animate().fadeIn(delay: 200.ms),
            const SizedBox(height: 2),
            Text(
              'આંગણ · Khadvanthali Family',
              style: AppTextStyles.gujarati(AppColors.saffron600, size: 14)
                  .copyWith(fontWeight: FontWeight.w600),
            ).animate().fadeIn(delay: 300.ms),
            const SizedBox(height: 4),
            Text(
              'Version 1.0.0 (Build 1)',
              style: AppTextStyles.bodySmall(ink4),
            ).animate().fadeIn(delay: 400.ms),

            const SizedBox(height: 28),
            const GamDottedDivider(),
            const SizedBox(height: 16),

            // ── Mission Card ──
            GamCard(
              surface: GamSurface.paper,
              elevation: 1,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const GamPaisley(size: 18, color: AppColors.saffron600),
                      const SizedBox(width: 8),
                      Text(
                        'Our Mission',
                        style: AppTextStyles.labelLarge(ink),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Aangan serves as the dedicated digital courtyard for the Khadvanthali Family. Designed with the core intent of unifying, celebrating, and empowering, it acts as a digital bridge to keep families connected across generations and geography.',
                    style: AppTextStyles.bodyMedium(ink3).copyWith(height: 1.5),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.08, end: 0),

            const SizedBox(height: 20),

            // ── Features Heading ──
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 4),
                child: GamEyebrow('Core Modules', color: AppColors.saffron600),
              ),
            ),
            const SizedBox(height: 12),

            // ── Features List ──
            _FeatureRow(
              icon: Icons.family_restroom_rounded,
              color: AppColors.mehndi,
              title: 'Family Directory (પરિવાર નેટવર્ક)',
              description: 'A completely managed and verified register of family heads and members keeping our roots organized.',
              delay: 450,
            ),
            const SizedBox(height: 10),
            _FeatureRow(
              icon: Icons.emoji_events_rounded,
              color: AppColors.haldi,
              title: 'Academic Achievements (પરિણામો)',
              description: 'A dedicated ranking showcase for student marksheets, encouraging academics and honoring student excellence.',
              delay: 500,
            ),
            const SizedBox(height: 10),
            _FeatureRow(
              icon: Icons.campaign_rounded,
              color: AppColors.sindoor,
              title: 'Community Announcements (જાહેરાતો)',
              description: 'A public bulletin board where community members post updates, services, and opportunities.',
              delay: 550,
            ),
            const SizedBox(height: 10),
            _FeatureRow(
              icon: Icons.groups_2_rounded,
              color: AppColors.peacock,
              title: 'Secure Group Chats (સુરક્ષિત સંચાર)',
              description: 'Verified messaging spaces allowing heads and groups to collaborate, coordinate, and interact safely.',
              delay: 600,
            ),

            const SizedBox(height: 32),
            const GamDottedDivider(),
            const SizedBox(height: 28),

            // ── Developer Credits Section ──
            // develop by hetvin katiriya
            GamCard(
              surface: GamSurface.sand,
              elevation: 1,
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text(
                  'develop by hetvin katiriya',
                  style: AppTextStyles.labelLarge(AppColors.saffron700).copyWith(
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ).animate().fadeIn(delay: 700.ms),

            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
    required this.delay,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String description;
  final int delay;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? AppColors.darkInk : context.clrInk;
    final ink3 = dark ? AppColors.darkInk3 : context.clrInk3;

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
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.labelLarge(ink).copyWith(fontSize: 13),
                ),
                const SizedBox(height: 3),
                Text(
                  description,
                  style: AppTextStyles.bodySmall(ink3).copyWith(height: 1.45),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: delay.ms).slideX(begin: 0.04, end: 0, curve: Curves.easeOutQuart);
  }
}
