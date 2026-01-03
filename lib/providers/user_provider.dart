import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../models/enums.dart';
import '../services/user_service.dart';

/// User management provider
class UserProvider with ChangeNotifier {
  final UserService _userService = UserService();

  List<UserModel> _users = [];
  UserModel? _selectedUser;
  bool _isLoading = false;
  String? _error;

  List<UserModel> get users => _users;
  UserModel? get selectedUser => _selectedUser;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Get all approved users
  Future<void> loadApprovedUsers() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _users = await _userService.getApprovedUsers();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Get user by ID
  Future<void> loadUserById(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _selectedUser = await _userService.getUserById(userId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Update user role
  Future<bool> updateUserRole(String userId, String newRole) async {
    _error = null;
    try {
      await _userService.updateUserRole(userId, UserRole.fromString(newRole));

      // Update in local list if exists
      final index = _users.indexWhere((u) => u.id == userId);
      if (index != -1) {
        await loadApprovedUsers(); // Refresh list
      }

      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Update user status
  Future<bool> updateUserStatus(String userId, String newStatus) async {
    _error = null;
    try {
      await _userService.updateUserStatus(
        userId,
        ApprovalStatus.fromString(newStatus),
      );

      // Update in local list if exists
      final index = _users.indexWhere((u) => u.id == userId);
      if (index != -1) {
        await loadApprovedUsers(); // Refresh list
      }

      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Clear selected user
  void clearSelectedUser() {
    _selectedUser = null;
    notifyListeners();
  }
}
