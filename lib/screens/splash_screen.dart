import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/app_colors.dart';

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
    _startTimer();
  }

  void _startTimer() async {
    await Future.delayed(const Duration(milliseconds: 3000));
    widget.onFinish();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Background Decorative Elements
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.primary.withAlpha(20),
                    AppColors.primary.withAlpha(0),
                  ],
                ),
              ),
            ),
          ).animate().fadeIn(duration: 2.seconds).scale(begin: const Offset(0.5, 0.5)),

          Positioned(
            bottom: -50,
            left: -50,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.secondary.withAlpha(30),
                    AppColors.secondary.withAlpha(0),
                  ],
                ),
              ),
            ),
          ).animate().fadeIn(delay: 500.ms, duration: 2.seconds),

          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo Container with Premium Shadow
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withAlpha(40),
                        blurRadius: 40,
                        offset: const Offset(0, 20),
                      ),
                      BoxShadow(
                        color: Colors.white,
                        blurRadius: 0,
                        offset: const Offset(0, 0),
                        spreadRadius: -2,
                      ),
                    ],
                  ),
                  child: Container(
                    margin: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Icon(
                      Icons.account_balance_wallet_rounded,
                      color: Colors.white,
                      size: 48,
                    ),
                  ),
                )
                .animate()
                .scale(duration: 800.ms, curve: Curves.elasticOut)
                .shimmer(delay: 1.2.seconds, duration: 1.5.seconds),

                const SizedBox(height: 48),

                // App Name with Spacing and Modern Font
                Column(
                  children: [
                    Text(
                      'G.A.M.',
                      style: GoogleFonts.outfit(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 12,
                        color: AppColors.textPrimary,
                      ),
                    )
                    .animate()
                    .fadeIn(delay: 400.ms)
                    .slideY(begin: 0.2, end: 0, curve: Curves.easeOutCirc),
                    
                    const SizedBox(height: 12),
                    
                    Container(
                      height: 2,
                      width: 40,
                      color: AppColors.primary.withAlpha(100),
                    ).animate().scaleX(delay: 700.ms, duration: 600.ms),
                    
                    const SizedBox(height: 16),
                    
                    Text(
                      'KHAD-VANTHALI COMMUNITY',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                        letterSpacing: 2.5,
                      ),
                    )
                    .animate()
                    .fadeIn(delay: 800.ms)
                    .custom(
                      builder: (context, value, child) => Padding(
                        padding: EdgeInsets.only(top: value * 10),
                        child: child,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Bottom Version or Loading
          Positioned(
            bottom: 60,
            left: 0,
            right: 0,
            child: Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppColors.primary.withAlpha(100),
                  ),
                ),
              ),
            ),
          ).animate().fadeIn(delay: 1.5.seconds),
        ],
      ),
    );
  }
}
