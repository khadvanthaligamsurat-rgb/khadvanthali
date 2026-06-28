import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/auth_provider.dart';
import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';
import '../../config/app_spacing.dart';
import '../../utils/responsive.dart';
import '../../widgets/aangan/aangan.dart';
import 'package:gam/l10n/app_localizations.dart';

class RejectedScreen extends StatelessWidget {
  const RejectedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: context.clrParchment,
      body: Stack(
        children: [
          // Faint kolam — top right (sindoor tinted)
          Positioned(
            top: -40,
            right: -40,
            child: GamKolamCorner(
              size: 240,
              color: AppColors.sindoor,
              opacity: 0.08,
            ),
          ).animate().fadeIn(duration: 1200.ms),

          // Faint marigold — bottom left (sindoor tinted)
          Positioned(
            bottom: -50,
            left: -50,
            child: Opacity(
              opacity: 0.07,
              child: GamMarigold(
                size: 200,
                color: AppColors.sindoor,
              ),
            ),
          ).animate().fadeIn(delay: 600.ms, duration: 1200.ms),

          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(
                    horizontal: Responsive.horizontalPadding(context),
                    vertical: AppSpacing.s10,
                  ),
                  child: Column(
                    children: [
                      // ── Top bar ──────────────────────────────────────────
                      Row(
                        children: [
                          GamLogo(
                            size: 32,
                            color: AppColors.sindoor,
                            glyphColor: Colors.white,
                          ),
                          const SizedBox(width: AppSpacing.s3),
                          Expanded(
                            child: Text(
                              l10n?.accessRestricted ?? 'Access Restricted',
                              style: AppTextStyles.title(context.clrInk),
                            ),
                          ),
                          IconButton(
                            icon: Icon(
                              Icons.logout_rounded,
                              color: context.clrInk3,
                            ),
                            tooltip: l10n?.signOut ?? 'Sign out',
                            onPressed: () =>
                                context.read<AuthProvider>().signOut(),
                          ),
                        ],
                      ),

                      const SizedBox(height: AppSpacing.s16 - 8), // ~56

                      // ── Hero marigold card (sindoor theme) ───────────────
                      GamCard(
                        surface: GamSurface.cream,
                        elevation: 2,
                        borderRadius: AppRadii.hero,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s8,
                          vertical: AppSpacing.s12,
                        ),
                        child: Column(
                          children: [
                            // Sindoor-tinted marigold with shake animation
                            GamMarigold(
                              size: 80,
                              color: AppColors.sindoor,
                              center: AppColors.sindoorSoft,
                            )
                                .animate()
                                .scale(
                                  duration: 600.ms,
                                  curve: Curves.elasticOut,
                                )
                                .shake(delay: 500.ms),

                            const SizedBox(height: AppSpacing.s6),

                            // Eyebrow
                            GamEyebrow(
                              l10n?.requestDeclined ?? 'Request Declined',
                              color: AppColors.sindoor,
                            ),

                            const SizedBox(height: AppSpacing.s3),

                            // Headline
                            Text(
                              l10n?.accountRejected ?? 'Account Rejected',
                              style: AppTextStyles.headline(context.clrInk),
                              textAlign: TextAlign.center,
                            )
                                .animate()
                                .fadeIn(delay: 200.ms)
                                .slideY(begin: 0.2, end: 0),

                            const SizedBox(height: AppSpacing.s2),

                            // Gujarati label
                            Text(
                              l10n?.accountRejectedGu ?? 'ખાતું નકારવામાં આવ્યું',
                              style: AppTextStyles.gujarati(
                                context.clrInk3,
                                size: 15,
                                weight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.center,
                            ).animate().fadeIn(delay: 320.ms),

                            const SizedBox(height: AppSpacing.s5),

                            // Body text
                            Text(
                              l10n?.accountRejectedDesc ?? 'Unfortunately, your application for joining the community '
                              'has been rejected at this time. If you believe this is a '
                              'mistake, please reach out to our support team for assistance.',
                              style: AppTextStyles.bodyLarge(context.clrInk3),
                              textAlign: TextAlign.center,
                            )
                                .animate()
                                .fadeIn(delay: 400.ms)
                                .slideY(begin: 0.2, end: 0),
                          ],
                        ),
                      )
                          .animate()
                          .scale(
                            duration: 600.ms,
                            curve: Curves.elasticOut,
                          )
                          .fadeIn(),

                      const SizedBox(height: AppSpacing.s6),

                      // Dotted divider (sindoor-tinted)
                      GamDottedDivider(
                        color: AppColors.sindoor.withValues(alpha: 0.25),
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.s3,
                        ),
                      ),

                      const SizedBox(height: AppSpacing.s6),

                      // ── Contact card ─────────────────────────────────────
                      GamCard(
                        surface: GamSurface.paper,
                        elevation: 1,
                        borderRadius: AppRadii.cardLarge,
                        padding: const EdgeInsets.all(AppSpacing.s8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              l10n?.needClarification ?? 'Need Clarification?',
                              style: AppTextStyles.title(context.clrInk),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppSpacing.s3),
                            Text(
                              l10n?.contactSupportDesc ?? 'If you believe this is a mistake, please reach out to our '
                              'support team and we will review your case.',
                              style: AppTextStyles.bodyMedium(context.clrInk4),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppSpacing.s6),
                            GamButton(
                              l10n?.contactSupport ?? 'Contact Support',
                              variant: GamButtonStyle.destructive,
                              size: GamButtonSize.large,
                              icon: Icons.support_agent_rounded,
                              fullWidth: true,
                              onPressed: () {
                                // TODO: Implement contact support
                              },
                            ),
                          ],
                        ),
                      )
                          .animate()
                          .fadeIn(delay: 600.ms)
                          .scale(begin: const Offset(0.98, 0.98)),

                      const SizedBox(height: AppSpacing.s10),

                      const SizedBox(height: AppSpacing.s4),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
