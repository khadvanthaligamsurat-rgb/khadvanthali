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
  // clientId is for web only; on iOS/Android the client ID comes from
  // GoogleService-Info.plist / google-services.json automatically.
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId: kIsWeb ? AppConstants.googleClientId : null,
  );

  /// Sign in with Google
  Future<UserModel?> signInWithGoogle() async {
    try {
      if (kIsWeb) {
        // Web: Use Supabase OAuth
        // Don't specify redirectTo - Supabase will use the Site URL configured in dashboard
        // This ensures correct redirect in both development and production
        final bool result = await _client.auth.signInWithOAuth(
          OAuthProvider.google,
        );

        if (!result) {
          throw Exception('Failed to initiate Google sign-in');
        }

        // OAuth will handle redirect, return null
        // User data will be loaded by auth state listener after redirect
        return null;
      } else {
        // Mobile: Use google_sign_in package (works perfectly on mobile)
        final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
        if (googleUser == null) {
          throw Exception('Google sign-in cancelled');
        }

        // Get authentication tokens
        final GoogleSignInAuthentication googleAuth =
            await googleUser.authentication;
        final String? accessToken = googleAuth.accessToken;
        final String? idToken = googleAuth.idToken;

        if (idToken == null) {
          throw Exception('Failed to get Google ID token');
        }

        // Sign in to Supabase with Google ID token
        final AuthResponse response = await _client.auth.signInWithIdToken(
          provider: OAuthProvider.google,
          idToken: idToken,
          accessToken: accessToken,
        );

        if (response.user == null) {
          throw Exception('Failed to sign in to Supabase');
        }

        // Fetch or create user data from database
        return await _ensureUserExists(response.user!);
      }
    } on AuthException catch (e) {
      // Handle Supabase-specific auth errors
      if (kIsWeb) {
        if (e.message.toLowerCase().contains('popup')) {
          throw Exception(
            'Popup blocked. Please allow popups for this site and try again.',
          );
        } else if (e.message.toLowerCase().contains('storage') ||
            e.message.toLowerCase().contains('cookie')) {
          throw Exception(
            'Cookies are disabled. Please enable cookies in your browser settings and try again.',
          );
        } else if (e.message.toLowerCase().contains('network')) {
          throw Exception(
            'Network error. Please check your internet connection and try again.',
          );
        }
      }
      throw Exception('Authentication failed: ${e.message}');
    } catch (e) {
      // Provide more specific error messages for common issues
      if (e.toString().contains('redirect_uri_mismatch')) {
        throw Exception(
          'Google sign-in failed: Redirect URI mismatch. '
          'Please ensure the redirect URIs are properly configured in Google Cloud Console.',
        );
      } else if (e.toString().contains('popup_closed_by_user')) {
        throw Exception('Google sign-in cancelled by user');
      } else if (e.toString().contains('Database error saving new user')) {
        throw Exception(
          'Database error: Failed to create user account. '
          'Please contact support if this persists.',
        );
      }
      throw Exception('Google sign-in failed: $e');
    }
  }

  /// Ensure user exists in database, create if missing (fallback for trigger failure)
  Future<UserModel> _ensureUserExists(User authUser) async {
    try {
      // Try to fetch existing user with retry
      for (int attempt = 0; attempt < 3; attempt++) {
        try {
          final response = await _client
              .from('users')
              .select()
              .eq('id', authUser.id)
              .maybeSingle();

          if (response != null) {
            return UserModel.fromJson(response);
          }

          // User doesn't exist yet, wait a bit for trigger to complete
          if (attempt < 2) {
            await Future.delayed(Duration(milliseconds: 500 * (attempt + 1)));
            continue;
          }
        } catch (e) {
          if (attempt < 2) {
            await Future.delayed(Duration(milliseconds: 500 * (attempt + 1)));
            continue;
          }
          rethrow;
        }
      }

      // After retries, user still doesn't exist - trigger failed, create manually
      if (authUser.email == null || authUser.email!.isEmpty) {
        throw Exception(
          'Cannot create user account: email is required. '
          'Please ensure your Google account has a verified email address.',
        );
      }

      // Create user record manually as fallback
      final newUserData = {
        'id': authUser.id,
        'email': authUser.email!,
        'role': 'user',
        'status': 'pending',
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      try {
        final insertResponse = await _client
            .from('users')
            .insert(newUserData)
            .select()
            .single();

        return UserModel.fromJson(insertResponse);
      } on PostgrestException catch (e) {
        // Handle specific database errors
        if (e.code == '23505') {
          // Duplicate key - user was created by trigger after all
          final response = await _client
              .from('users')
              .select()
              .eq('id', authUser.id)
              .single();
          return UserModel.fromJson(response);
        } else if (e.code == '42501') {
          // Permission denied
          throw Exception(
            'Database permission error. Please contact support. '
            'The database trigger may need to be fixed.',
          );
        }
        throw Exception(
          'Failed to create user account in database. '
          'Error: ${e.message}. Please try again or contact support.',
        );
      }
    } catch (e) {
      if (e is Exception) {
        rethrow;
      }
      throw Exception('Failed to verify user account: $e');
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

  /// Ensure user exists after OAuth redirect (public method for auth state listener)
  Future<UserModel> ensureUserExistsAfterOAuth(User authUser) async {
    return await _ensureUserExists(authUser);
  }

  /// Get current authenticated user from Supabase (without database lookup)
  User? getCurrentAuthUser() {
    return _client.auth.currentUser;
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

  /// Update user profile
  Future<UserModel> updateProfile({
    String? fullName,
    String? profileImageUrl,
  }) async {
    try {
      final userId = SupabaseConfig.currentUserId;
      if (userId == null) throw Exception('Not authenticated');

      final updates = {
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (fullName != null) updates['full_name'] = fullName;
      if (profileImageUrl != null) updates['profile_image_url'] = profileImageUrl;

      final response = await _client
          .from('users')
          .update(updates)
          .eq('id', userId)
          .select()
          .single();

      return UserModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to update profile: $e');
    }
  }

  /// Upload and update profile image
  Future<String> updateProfileImage(dynamic fileBytes, String fileName) async {
    try {
      final userId = SupabaseConfig.currentUserId;
      if (userId == null) throw Exception('Not authenticated');

      final String fileExtension = fileName.split('.').last;
      final String filePath = '$userId/profile.$fileExtension';

      // Upload to storage
      await _client.storage.from(AppConstants.profileImagesBucket).uploadBinary(
            filePath,
            fileBytes,
            fileOptions: const FileOptions(upsert: true),
          );

      // Get public URL
      final String publicUrl = _client.storage
          .from(AppConstants.profileImagesBucket)
          .getPublicUrl(filePath);

      // Update user record
      await updateProfile(profileImageUrl: publicUrl);

      return publicUrl;
    } catch (e) {
      throw Exception('Failed to update profile image: $e');
    }
  }

  /// Listen to auth state changes
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;
}
