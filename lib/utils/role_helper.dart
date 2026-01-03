import 'package:flutter/material.dart';
import '../models/enums.dart';
import '../models/user_model.dart';

/// Helper functions for role-based access control
class RoleHelper {
  /// Check if user can approve/reject other users
  static bool canApproveUsers(UserModel user) {
    return user.role.isHigherOrEqualTo(UserRole.admin);
  }

  /// Check if user can create groups
  static bool canCreateGroups(UserModel user) {
    return user.role.isHigherOrEqualTo(UserRole.admin);
  }

  /// Check if user can create forms
  static bool canCreateForms(UserModel user) {
    return user.role == UserRole.developer;
  }

  /// Check if user can manage other users' roles
  static bool canManageRoles(UserModel user, UserModel targetUser) {
    return user.role.canManage(targetUser.role);
  }

  /// Check if user can delete groups
  static bool canDeleteGroups(UserModel user) {
    return user.role.isHigherOrEqualTo(UserRole.admin);
  }

  /// Check if user can view all users
  static bool canViewAllUsers(UserModel user) {
    return user.role.isHigherOrEqualTo(UserRole.admin);
  }

  /// Check if user can post advertisements
  static bool canPostAdvertisements(UserModel user) {
    return user.isApproved;
  }

  /// Check if user can submit forms
  static bool canSubmitForms(UserModel user) {
    return user.isApproved;
  }

  /// Check if user can view form responses
  static bool canViewFormResponses(UserModel user) {
    return user.role.isHigherOrEqualTo(UserRole.admin);
  }

  /// Check if user can delete form responses
  static bool canDeleteFormResponses(UserModel user) {
    return user.role == UserRole.developer;
  }

  /// Check if user can manage family members
  static bool canManageFamilyMembers(UserModel user) {
    return user.isFamilyHead ?? false;
  }

  /// Get role color for UI
  static Color getRoleColor(UserRole role) {
    switch (role) {
      case UserRole.developer:
        return const Color(0xFF9C27B0); // Purple
      case UserRole.headAdmin:
        return const Color(0xFFE91E63); // Pink
      case UserRole.admin:
        return const Color(0xFF2196F3); // Blue
      case UserRole.user:
        return const Color(0xFF4CAF50); // Green
    }
  }

  /// Get role icon
  static IconData getRoleIcon(UserRole role) {
    switch (role) {
      case UserRole.developer:
        return Icons.code;
      case UserRole.headAdmin:
        return Icons.admin_panel_settings;
      case UserRole.admin:
        return Icons.shield;
      case UserRole.user:
        return Icons.person;
    }
  }

  /// Get status color for UI
  static Color getStatusColor(ApprovalStatus status) {
    switch (status) {
      case ApprovalStatus.pending:
        return const Color(0xFFFF9800); // Orange
      case ApprovalStatus.approved:
        return const Color(0xFF4CAF50); // Green
      case ApprovalStatus.rejected:
        return const Color(0xFFF44336); // Red
    }
  }

  /// Get status icon
  static IconData getStatusIcon(ApprovalStatus status) {
    switch (status) {
      case ApprovalStatus.pending:
        return Icons.hourglass_empty;
      case ApprovalStatus.approved:
        return Icons.check_circle;
      case ApprovalStatus.rejected:
        return Icons.cancel;
    }
  }

  /// Get available roles that user can assign
  static List<UserRole> getAssignableRoles(UserModel currentUser) {
    // Developer can assign all roles
    if (currentUser.role == UserRole.developer) {
      return UserRole.values;
    }

    // Head Admin can assign Admin and User
    if (currentUser.role == UserRole.headAdmin) {
      return [UserRole.admin, UserRole.user];
    }

    // Admin can only assign User
    if (currentUser.role == UserRole.admin) {
      return [UserRole.user];
    }

    // Regular users cannot assign roles
    return [];
  }

  /// Check if user can edit their own profile
  static bool canEditOwnProfile(UserModel user) {
    return user.isApproved;
  }

  /// Check if user can delete their own account
  static bool canDeleteOwnAccount(UserModel user) {
    // Only users (not admins) can delete their own account
    return user.role == UserRole.user;
  }
}
