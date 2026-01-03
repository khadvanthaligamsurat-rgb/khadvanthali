import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../config/app_constants.dart';
import '../models/user_model.dart';

/// Authentication service
class AuthService {
  final SupabaseClient _client = SupabaseConfig.client;
  // Platform-specific GoogleSignIn configuration
  // Web: Uses clientId from AppConstants
  // iOS: Will use iosClientId (to be added after obtaining from Firebase Console)
  // Android: Uses configuration from google-services.json automatically
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId: kIsWeb ? AppConstants.googleClientId : null,
    // TODO: Add iosClientId after obtaining from Firebase Console
    // iosClientId: 'YOUR_IOS_CLIENT_ID.apps.googleusercontent.com',
  );

  /// Sign in with Google
  Future<UserModel?> signInWithGoogle() async {
    try {
      // Trigger Google Sign-In
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        throw Exception('Google sign-in cancelled');
      }

      // Get authentication
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final String? accessToken = googleAuth.accessToken;
      final String? idToken = googleAuth.idToken;

      if (accessToken == null || idToken == null) {
        throw Exception('Failed to get Google tokens');
      }

      // Sign in to Supabase with Google
      final AuthResponse response = await _client.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: accessToken,
      );

      if (response.user == null) {
        throw Exception('Failed to sign in');
      }

      // Fetch user data from database
      final userData = await _client
          .from('users')
          .select()
          .eq('id', response.user!.id)
          .single();

      return UserModel.fromJson(userData);
    } catch (e) {
      // Provide more specific error messages for common issues
      if (e.toString().contains('redirect_uri_mismatch')) {
        throw Exception(
          'Google sign-in failed: Redirect URI mismatch. '
          'Please ensure the redirect URIs are properly configured in Google Cloud Console.',
        );
      } else if (e.toString().contains('popup_closed_by_user')) {
        throw Exception('Google sign-in cancelled by user');
      }
      throw Exception('Google sign-in failed: $e');
    }
  }

  /// Sign out
  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
      await _client.auth.signOut();
    } catch (e) {
      throw Exception('Sign out failed: $e');
    }
  }

  /// Get current user data
  Future<UserModel?> getCurrentUser() async {
    try {
      final user = _client.auth.currentUser;
      if (user == null) return null;

      final userData = await _client
          .from('users')
          .select()
          .eq('id', user.id)
          .single();

      return UserModel.fromJson(userData);
    } catch (e) {
      return null;
    }
  }

  /// Update last login timestamp
  Future<void> updateLastLogin() async {
    try {
      final userId = SupabaseConfig.currentUserId;
      if (userId == null) return;

      await _client
          .from('users')
          .update({'last_login_at': DateTime.now().toIso8601String()})
          .eq('id', userId);
    } catch (e) {
      // Silently fail - not critical
    }
  }

  /// Listen to auth state changes
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;
}
