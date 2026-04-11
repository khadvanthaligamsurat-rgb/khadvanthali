import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/auth_provider.dart';
import '../../config/app_colors.dart';
import '../../widgets/custom/app_button.dart';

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
      // The provider will trigger a rebuild and the app will navigate away if status changes
    } finally {
      if (mounted) setState(() => _isRefreshing = false);
    }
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
                    Colors.orange.withAlpha(20),
                    Colors.orange.withAlpha(0),
                  ],
                ),
              ),
            ),
          ).animate().fadeIn(duration: 1200.ms),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
              child: Column(
                children: [
                  // Custom Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Account Status',
                        style: GoogleFonts.outfit(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.logout_rounded, color: AppColors.textPrimary),
                        onPressed: () => context.read<AuthProvider>().signOut(),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 60),
                  
                  // Status Icon with Premium Shadow
                  Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.orange.withAlpha(30),
                          blurRadius: 40,
                          offset: const Offset(0, 20),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.orange.withAlpha(15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.hourglass_empty_rounded, 
                          size: 60, 
                          color: Colors.orange,
                        ).animate(onPlay: (controller) => controller.repeat())
                        .shimmer(delay: 1.seconds, duration: 2.seconds),
                      ),
                    ),
                  ).animate()
                    .scale(duration: 600.ms, curve: Curves.elasticOut)
                    .rotate(begin: 0.1, end: 0),
                  
                  const SizedBox(height: 48),
                  
                  Text(
                    'Approval Pending',
                    style: GoogleFonts.outfit(
                      fontSize: 30, 
                      fontWeight: FontWeight.bold, 
                      color: AppColors.textPrimary,
                      letterSpacing: -0.5,
                    ),
                    textAlign: TextAlign.center,
                  ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0),
                  
                  const SizedBox(height: 16),
                  
                  Text(
                    'Your account is currently being reviewed by our administrators. Please check back later.',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16, 
                      color: AppColors.textSecondary, 
                      height: 1.6,
                      letterSpacing: 0.1,
                    ),
                    textAlign: TextAlign.center,
                  ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2, end: 0),
                  
                  const SizedBox(height: 56),
                  
                  // Refresh Card
                  Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(color: AppColors.border.withAlpha(40)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(10),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Want to check again?',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 17,
                            fontWeight: FontWeight.bold, 
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 24),
                        AppButton(
                          text: _isRefreshing ? 'Refreshing...' : 'Refresh Status',
                          icon: Icons.refresh_rounded,
                          isLoading: _isRefreshing,
                          onPressed: _isRefreshing ? null : _handleRefresh,
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 600.ms).scale(begin: const Offset(0.98, 0.98)),
                  
                  const SizedBox(height: 40),
                  
                  Text(
                    'Need help? Contact support@khadvanthali.com',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13, 
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w500,
                    ),
                  ).animate().fadeIn(delay: 800.ms),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
