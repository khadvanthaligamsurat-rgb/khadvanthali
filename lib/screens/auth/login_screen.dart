import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../providers/auth_provider.dart';
import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';
import '../../config/app_spacing.dart';
import '../../utils/responsive.dart';
import '../../widgets/aangan/aangan.dart';
import 'package:gam/l10n/app_localizations.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);

    return Scaffold(
      backgroundColor: context.clrParchment,
      body: isDesktop ? _desktopLayout(context) : _mobileLayout(context),
    );
  }

  // ── Desktop: brand panel left + login card right ──────────────────────────

  Widget _desktopLayout(BuildContext context) {
    return Row(
      children: [
        Expanded(flex: 5, child: const _BrandPanel()),
        Expanded(
          flex: 4,
          child: Container(
            color: context.clrParchment,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s12,
                  vertical: AppSpacing.s12,
                ),
                child: const _LoginContent(maxCardWidth: 460),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Mobile / Tablet: centered card with decorative background ────────────

  Widget _mobileLayout(BuildContext context) {
    final isTablet = Responsive.isTablet(context);
    return Stack(
      children: [
        // Premium detailed vector mandala — top right
        Positioned(
          top: -100,
          right: -100,
          child: Opacity(
            opacity: 0.08,
            child: SvgPicture.asset(
              'assets/svg/motif_mandala.svg',
              width: 320,
              height: 320,
              colorFilter: const ColorFilter.mode(
                AppColors.saffron500,
                BlendMode.srcIn,
              ),
            ),
          ),
        ).animate().fadeIn(duration: 1200.ms),

        // Premium detailed traditional lotus — bottom left
        Positioned(
          bottom: -50,
          left: -50,
          child: Opacity(
            opacity: 0.08,
            child: SvgPicture.asset(
              'assets/svg/motif_lotus.svg',
              width: 200,
              height: 200,
              colorFilter: const ColorFilter.mode(
                AppColors.haldi,
                BlendMode.srcIn,
              ),
            ),
          ),
        ).animate().fadeIn(delay: 400.ms, duration: 1200.ms),

        SafeArea(
          child: Center(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: isTablet ? AppSpacing.s12 : AppSpacing.s6,
                vertical: isTablet ? AppSpacing.s12 : AppSpacing.s10,
              ),
              child: _LoginContent(
                maxCardWidth: isTablet ? 520 : double.infinity,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Brand Panel (desktop left) ───────────────────────────────────────────────

class _BrandPanel extends StatelessWidget {
  const _BrandPanel();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.inkPlate),
      child: Stack(
        children: [
          // Toran at top
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: GamToran(height: 28, color: AppColors.saffron400),
          ),

          // Kolam corner — top right
          Positioned(
            top: 24,
            right: 24,
            child: SvgPicture.asset(
              'assets/svg/motif_kolam_corner.svg',
              width: 140,
              height: 140,
              colorFilter: ColorFilter.mode(
                AppColors.saffron300.withValues(alpha: 0.15),
                BlendMode.srcIn,
              ),
            ),
          ),

          // Kolam corner — bottom left
          Positioned(
            bottom: 24,
            left: 24,
            child: SvgPicture.asset(
              'assets/svg/motif_kolam_corner.svg',
              width: 120,
              height: 120,
              colorFilter: ColorFilter.mode(
                AppColors.haldi.withValues(alpha: 0.12),
                BlendMode.srcIn,
              ),
            ),
          ),

          // Faint marigold motif — mid right edge
          Positioned(
            top: MediaQuery.sizeOf(context).height * 0.38,
            right: -30,
            child: Opacity(
              opacity: 0.10,
              child: SvgPicture.asset(
                'assets/svg/motif_marigold.svg',
                width: 180,
                height: 180,
                colorFilter: const ColorFilter.mode(
                  AppColors.saffron400,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.s16 - 8), // 56
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo
                  GamLogo(
                    size: 60,
                    color: AppColors.saffron500,
                    glyphColor: Colors.white,
                  )
                      .animate()
                      .fadeIn(duration: 700.ms)
                      .scale(
                        delay: 200.ms,
                        curve: Curves.elasticOut,
                      ),

                  const SizedBox(height: AppSpacing.s12),

                  // App name
                  Text(
                    l10n?.khadvanthaliFamilyEn ?? 'Khadvanthali\nFamily',
                    style: AppTextStyles.displayLarge(Colors.white),
                  ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2, end: 0),

                  const SizedBox(height: AppSpacing.s3),

                  // Gujarati subtitle
                  Text(
                    l10n?.khadvanthaliFamilyGu ?? 'ખડવંથલી પરિવાર',
                    style: AppTextStyles.gujarati(
                      Colors.white.withValues(alpha: 0.70),
                      size: 16,
                      weight: FontWeight.w400,
                    ),
                  ).animate().fadeIn(delay: 450.ms).slideY(begin: 0.2, end: 0),

                  const SizedBox(height: AppSpacing.s6),

                  Text(
                    l10n?.loginDesc ?? 'A unified platform to connect families,\nmanage communities, and stay in touch\nwith your roots.',
                    style: AppTextStyles.bodyLarge(
                      Colors.white.withValues(alpha: 0.72),
                    ),
                  ).animate().fadeIn(delay: 550.ms).slideY(begin: 0.2, end: 0),

                  const SizedBox(height: AppSpacing.s16 - 8), // ~56

                  // Feature list
                  ..._getFeatures(l10n).asMap().entries.map((e) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.s5),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(AppSpacing.s2 + 2), // 10
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(AppRadii.r3),
                            ),
                            child: Icon(
                              e.value.$1,
                              color: AppColors.saffron300,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.s4),
                          Text(
                            e.value.$2,
                            style: AppTextStyles.labelLarge(
                              Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      )
                          .animate()
                          .fadeIn(delay: (700 + e.key * 120).ms)
                          .slideX(begin: -0.1, end: 0),
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<(IconData, String)> _getFeatures(AppLocalizations? l10n) {
    return [
      (Icons.family_restroom_rounded, l10n?.feature1 ?? 'Family tree & member management'),
      (Icons.groups_rounded, l10n?.feature2 ?? 'Community groups & chat'),
      (Icons.campaign_rounded, l10n?.feature3 ?? 'Announcements & updates'),
      (Icons.verified_user_rounded, l10n?.feature4 ?? 'Secure admin approval system'),
    ];
  }
}

// ─── Login Content ────────────────────────────────────────────────────────────

class _LoginContent extends StatelessWidget {
  const _LoginContent({required this.maxCardWidth});
  final double maxCardWidth;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDesktop = Responsive.isDesktop(context);

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxCardWidth),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Mobile logo + wordmark (hidden on desktop, shown in brand panel)
          if (!isDesktop) ...[
            Center(
              child: Column(
                children: [
                  GamLogo(size: 64, color: AppColors.saffron500),
                  const SizedBox(height: AppSpacing.s3),
                  Text(
                    l10n?.khadvanthaliFamilyGu ?? 'ખડવંથલી',
                    style: AppTextStyles.gujarati(
                      context.clrInk3,
                      size: 15,
                      weight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            )
                .animate()
                .fadeIn(duration: 600.ms)
                .scale(delay: 200.ms, curve: Curves.elasticOut),
            const SizedBox(height: AppSpacing.s10),
          ],

          // Headline
          Text(
            isDesktop ? (l10n?.signInTitleDesktop ?? 'Sign in to your account') : (l10n?.signInTitleMobile ?? 'Welcome Back'),
            textAlign: isDesktop ? TextAlign.left : TextAlign.center,
            style: AppTextStyles.displayMedium(context.clrInk),
          ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2, end: 0),

          const SizedBox(height: AppSpacing.s3),

          Text(
            l10n?.signInSubtitle ?? 'Sign in to Khadvanthali Family\nand stay connected with your family.',
            textAlign: isDesktop ? TextAlign.left : TextAlign.center,
            style: AppTextStyles.bodyLarge(context.clrInk3),
          ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.2, end: 0),

          const SizedBox(height: AppSpacing.s6),

          // Decorative Traditional Divider with Diya / Lotus SVGs
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisAlignment: isDesktop ? MainAxisAlignment.start : MainAxisAlignment.center,
                children: [
                  Opacity(
                    opacity: 0.65,
                    child: SvgPicture.asset(
                      'assets/svg/motif_diya.svg',
                      width: 22,
                      height: 22,
                      colorFilter: const ColorFilter.mode(AppColors.haldi, BlendMode.srcIn),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 50,
                    height: 1,
                    color: context.clrBorder,
                  ),
                  const SizedBox(width: 8),
                  Opacity(
                    opacity: 0.65,
                    child: SvgPicture.asset(
                      'assets/svg/motif_lotus.svg',
                      width: 22,
                      height: 22,
                      colorFilter: const ColorFilter.mode(AppColors.saffron500, BlendMode.srcIn),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 50,
                    height: 1,
                    color: context.clrBorder,
                  ),
                  const SizedBox(width: 8),
                  Opacity(
                    opacity: 0.65,
                    child: SvgPicture.asset(
                      'assets/svg/motif_diya.svg',
                      width: 22,
                      height: 22,
                      colorFilter: const ColorFilter.mode(AppColors.haldi, BlendMode.srcIn),
                    ),
                  ),
                ],
              ),
            ),
          ).animate().fadeIn(delay: 750.ms),

          const SizedBox(height: AppSpacing.s8),

          // Login card
          GamCard(
            surface: GamSurface.paper,
            elevation: isDesktop ? 2 : 2,
            borderRadius: AppRadii.cardLarge,
            padding: const EdgeInsets.all(AppSpacing.s8),
            child: Consumer<AuthProvider>(
              builder: (context, authProvider, _) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Card eyebrow
                    Center(child: GamEyebrow(l10n?.communityLogin ?? 'Community Login')),
                    const SizedBox(height: AppSpacing.s4),

                    Text(
                      l10n?.continueWithGoogle ?? 'Continue with Google',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.title(context.clrInk),
                    ),

                    const SizedBox(height: AppSpacing.s6),

                    // Google sign-in button
                    GamButton(
                      kIsWeb ? (l10n?.loginWithGoogle ?? 'Login with Google') : (l10n?.signInWithGoogle ?? 'Sign in with Google'),
                      variant: GamButtonStyle.secondary,
                      size: GamButtonSize.large,
                      icon: Icons.g_mobiledata_rounded,
                      isLoading: authProvider.isLoading,
                      fullWidth: true,
                      onPressed: authProvider.isLoading
                          ? null
                          : () async {
                              authProvider.clearError();
                              final success =
                                  await authProvider.signInWithGoogle();
                              if (!context.mounted) return;
                              if (success) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      l10n?.signedInSuccess ?? 'Successfully signed in!',
                                    ),
                                    backgroundColor: AppColors.mehndi,
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: AppRadii.button,
                                    ),
                                  ),
                                );
                              }
                            },
                    ),

                    // Error banner
                    if (authProvider.error != null) ...[
                      const SizedBox(height: AppSpacing.s5),
                      _ErrorBanner(
                        message: authProvider.error!
                            .replaceAll('Exception: ', ''),
                        onDismiss: authProvider.clearError,
                      ).animate().shake(),
                    ],
                  ],
                );
              },
            ),
          )
              .animate()
              .fadeIn(delay: 800.ms)
              .scale(begin: const Offset(0.98, 0.98)),

          const SizedBox(height: AppSpacing.s8),

          Text(
            l10n?.tosAgreement ?? 'By continuing, you agree to our Terms of Service and Privacy Policy.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall(context.clrInk4),
          ).animate().fadeIn(delay: 1000.ms),
        ],
      ),
    );
  }
}

// ─── Error Banner ─────────────────────────────────────────────────────────────

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message, required this.onDismiss});
  final String message;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s3 + 2), // ~14
      decoration: BoxDecoration(
        color: AppColors.sindoor.withValues(alpha: 0.07),
        borderRadius: AppRadii.card,
        border: Border.all(
          color: AppColors.sindoor.withValues(alpha: 0.20),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: AppColors.sindoor,
            size: 17,
          ),
          const SizedBox(width: AppSpacing.s2 + 2),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.labelLarge(AppColors.sindoor).copyWith(
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
          ),
          GestureDetector(
            onTap: onDismiss,
            child: const Icon(
              Icons.close_rounded,
              size: 16,
              color: AppColors.sindoor,
            ),
          ),
        ],
      ),
    );
  }
}
