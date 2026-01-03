import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/family_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/pending_approval_screen.dart';
import 'screens/auth/rejected_screen.dart';
import 'screens/family/family_head_form_screen.dart';
import 'screens/dashboard/main_dashboard_screen.dart';
import 'config/theme.dart';

/// Root application widget
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Family & Community Management',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      debugShowCheckedModeBanner: false,
      home: const AuthGate(),
    );
  }
}

/// Authentication gate - routes based on auth state
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        // Loading state
        if (authProvider.isLoading) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // Not authenticated
        if (!authProvider.isAuthenticated || authProvider.currentUser == null) {
          return const LoginScreen();
        }

        final user = authProvider.currentUser!;

        // Pending approval
        if (user.isPending) {
          return const PendingApprovalScreen();
        }

        // Rejected
        if (user.isRejected) {
          return const RejectedScreen();
        }

        // Check if needs family head registration
        if (user.needsFamilyHeadRegistration) {
          return const FamilyHeadFormScreen();
        }

        // Approved - show dashboard
        return const MainDashboardScreen();
      },
    );
  }
}
