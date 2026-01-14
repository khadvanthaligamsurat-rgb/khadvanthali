import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

/// Authentication state provider
class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  StreamSubscription? _authStateSubscription;

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _error;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _currentUser != null;

  AuthProvider() {
    _initialize();
    _listenToAuthChanges();
  }

  @override
  void dispose() {
    _authStateSubscription?.cancel();
    super.dispose();
  }

  /// Listen to auth state changes (handles OAuth redirects)
  void _listenToAuthChanges() {
    _authStateSubscription = _authService.authStateChanges.listen(
      (authState) async {
        if (authState.event.name == 'SIGNED_IN' && authState.session != null) {
          _isLoading = true;
          notifyListeners();

          try {
            // For OAuth redirect (web), we need to ensure user exists in database
            // The session has the authenticated user, but we need to create/fetch the user record
            _currentUser = await _authService.ensureUserExistsAfterOAuth(
              authState.session!.user,
            );

            if (_currentUser != null) {
              await _authService.updateLastLogin();
            }
            _error = null;
          } catch (e) {
            _error = 'Failed to load user data: ${e.toString()}';
          } finally {
            _isLoading = false;
            notifyListeners();
          }
        } else if (authState.event.name == 'SIGNED_OUT') {
          _currentUser = null;
          _error = null;
          _isLoading = false;
          notifyListeners();
        } else if (authState.event.name == 'TOKEN_REFRESHED') {
          // Session refreshed successfully - just notify
          notifyListeners();
        }
      },
      onError: (error) {
        _error = 'Authentication error: ${error.toString()}';
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  /// Initialize and check existing session
  Future<void> _initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      final currentAuthUser = _authService.getCurrentAuthUser();
      if (currentAuthUser != null) {
        // User is authenticated, ensure they exist in database
        _currentUser = await _authService.ensureUserExistsAfterOAuth(
          currentAuthUser,
        );
        if (_currentUser != null) {
          await _authService.updateLastLogin();
        }
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Sign in with Google
  Future<bool> signInWithGoogle() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _currentUser = await _authService.signInWithGoogle();

      // For web, user will be null (OAuth redirect)
      // For mobile, user will be populated
      if (_currentUser != null) {
        await _authService.updateLastLogin();
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Sign out
  Future<void> signOut() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authService.signOut();
      _currentUser = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Refresh current user data
  Future<void> refreshUser() async {
    _isLoading = true;
    notifyListeners();

    try {
      final currentAuthUser = _authService.getCurrentAuthUser();
      if (currentAuthUser != null) {
        // Fetch fresh user data from database
        _currentUser = await _authService.ensureUserExistsAfterOAuth(
          currentAuthUser,
        );
      }
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
