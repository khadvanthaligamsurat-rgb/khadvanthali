import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'services/family_service.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/pending_approval_screen.dart';
import 'screens/auth/rejected_screen.dart';
import 'screens/family/family_head_form_screen.dart';
import 'screens/family/family_members_setup_screen.dart';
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

// Authentication gate - routes based on auth state
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        // Loading state
        if (authProvider.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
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
          return FutureBuilder<bool>(
            // Use service directly to avoid side effects during build
            future: _checkFamilyExists(user.id),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }

              final familyExists = snapshot.data ?? false;

              // If family data exists, user has already registered - go to dashboard
              if (familyExists) {
                return const MainDashboardScreen();
              }

              // No family data - show registration form
              return const FamilyHeadFormScreen();
            },
          );
        }

        // If user is a family head, check if they have added any family members
        if (user.isFamilyHead == true) {
          return FutureBuilder<int>(
            // Use service directly to avoid side effects during build
            future: _checkFamilyMembersCount(user.id),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }

              final memberCount = snapshot.data ?? 0;

              // If only head exists (or no one), prompt to add family members
              // We check <= 1 because the head is now added as a member automatically
              if (memberCount <= 1) {
                return const FamilyMembersSetupScreen();
              }

              // Has members or something went wrong - go to dashboard
              return const MainDashboardScreen();
            },
          );
        }

        // Approved - show dashboard
        return const MainDashboardScreen();
      },
    );
  }

  Future<bool> _checkFamilyExists(String userId) async {
    final service = FamilyService();
    final family = await service.getFamilyByUserId(userId);
    return family != null;
  }

  Future<int> _checkFamilyMembersCount(String userId) async {
    final service = FamilyService();
    final family = await service.getFamilyByUserId(userId);
    if (family == null) return 0;

    final members = await service.getFamilyMembers(family.userId);
    return members.length;
  }
}
