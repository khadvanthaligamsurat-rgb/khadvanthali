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

class PendingApprovalScreen extends StatefulWidget {
  const PendingApprovalScreen({super.key});

  @override
  State<PendingApprovalScreen> createState() => _PendingApprovalScreenState();
}

class _PendingApprovalScreenState extends State<PendingApprovalScreen> {
  bool _isRefreshing = false;

  Future<void> _handleRefresh() async {
    setState(() => _isRefreshing = true);
    try {
      await context.read<AuthProvider>().refreshUser();
      if (!mounted) return;
      // The provider will trigger a rebuild and the app will navigate away
      // if status changes
    } finally {
      if (mounted) setState(() => _isRefreshing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: context.clrParchment,
      body: Stack(
        children: [
          // Faint kolam — top right
          Positioned(
            top: -40,
            right: -40,
            child: GamKolamCorner(
              size: 240,
              color: AppColors.saffron400,
              opacity: 0.10,
            ),
          ).animate().fadeIn(duration: 1200.ms),

          // Faint marigold — bottom left
          Positioned(
            bottom: -50,
            left: -50,
            child: Opacity(
              opacity: 0.07,
              child: GamMarigold(
                size: 200,
                color: AppColors.haldi,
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
                          GamLogo(size: 32, color: AppColors.saffron500),
                          const SizedBox(width: AppSpacing.s3),
                          Expanded(
                            child: Text(
                              l10n?.accountStatus ?? 'Account Status',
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

                      // ── Hero marigold card ───────────────────────────────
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
                            // Animated marigold
                            GamMarigold(
                              size: 80,
                              color: AppColors.saffron500,
                              center: AppColors.saffron100,
                            )
                                .animate(
                                  onPlay: (controller) => controller.repeat(),
                                )
                                .shimmer(
                                  delay: 1.seconds,
                                  duration: 2.seconds,
                                  color: AppColors.saffron200,
                                ),

                            const SizedBox(height: AppSpacing.s6),

                            // Eyebrow
                            GamEyebrow(
                              l10n?.awaitingReview ?? 'Awaiting Review',
                              color: AppColors.haldi,
                            ),

                            const SizedBox(height: AppSpacing.s3),

                            // Headline
                            Text(
                              l10n?.approvalPending ?? 'Approval Pending',
                              style: AppTextStyles.headline(context.clrInk),
                              textAlign: TextAlign.center,
                            )
                                .animate()
                                .fadeIn(delay: 200.ms)
                                .slideY(begin: 0.2, end: 0),

                            const SizedBox(height: AppSpacing.s2),

                            // Gujarati label
                            Text(
                              l10n?.approvalPendingGu ?? 'મંજૂરી બાકી',
                              style: AppTextStyles.gujarati(
                                context.clrInk3,
                                size: 15,
                                weight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.center,
                            )
                                .animate()
                                .fadeIn(delay: 320.ms),

                            const SizedBox(height: AppSpacing.s5),

                            // Body text
                            Text(
                              l10n?.approvalPendingDesc ?? 'Your account is currently being reviewed by our administrators. '
                              'You will be able to access the community once your request is approved.',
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

                      // Dotted divider
                      GamDottedDivider(
                        color: context.clrBorder,
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.s3,
                        ),
                      ),

                      const SizedBox(height: AppSpacing.s6),

                      // ── Refresh card ─────────────────────────────────────
                      GamCard(
                        surface: GamSurface.paper,
                        elevation: 1,
                        borderRadius: AppRadii.cardLarge,
                        padding: const EdgeInsets.all(AppSpacing.s8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              l10n?.wantToCheckAgain ?? 'Want to check again?',
                              style: AppTextStyles.title(context.clrInk),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppSpacing.s2),
                            Text(
                              l10n?.refreshStatusDesc ?? 'Tap below to refresh your approval status.',
                              style: AppTextStyles.bodyMedium(context.clrInk4),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppSpacing.s6),
                            GamButton(
                              _isRefreshing
                                  ? (l10n?.refreshing ?? 'Refreshing…')
                                  : (l10n?.refreshStatus ?? 'Refresh Status'),
                              variant: GamButtonStyle.primary,
                              size: GamButtonSize.large,
                              icon: Icons.refresh_rounded,
                              isLoading: _isRefreshing,
                              fullWidth: true,
                              onPressed:
                                  _isRefreshing ? null : _handleRefresh,
                            ),
                          ],
                        ),
                      )
                          .animate()
                          .fadeIn(delay: 600.ms)
                          .scale(begin: const Offset(0.98, 0.98)),

                      const SizedBox(height: AppSpacing.s10),

                      // Footer support text
                      Text(
                        l10n?.contactSupportText ?? 'Need help? Contact support@khadvanthali.com',
                        style: AppTextStyles.bodySmall(context.clrInk4),
                        textAlign: TextAlign.center,
                      ).animate().fadeIn(delay: 800.ms),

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
