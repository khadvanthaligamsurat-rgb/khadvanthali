import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'app_constants.dart';

/// Supabase configuration and client management
class SupabaseConfig {
  static SupabaseClient? _client;

  /// Initialize Supabase
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: AppConstants.supabaseUrl,
      anonKey: AppConstants.supabaseAnonKey,
      authOptions: FlutterAuthClientOptions(
        // Fix: Use Implicit flow on Web to avoid "Code verifier not found" errors
        // PKCE is still used on Mobile for best security where state is more stable
        authFlowType: kIsWeb ? AuthFlowType.implicit : AuthFlowType.pkce,
        autoRefreshToken: true,
      ),
      // For web: ensure local storage is used for PKCE code verifier
      storageOptions: const StorageClientOptions(retryAttempts: 10),
    );
    _client = Supabase.instance.client;
  }

  /// Get Supabase client instance
  static SupabaseClient get client {
    if (_client == null) {
      throw Exception(
        'Supabase not initialized. Call SupabaseConfig.initialize() first.',
      );
    }
    return _client!;
  }

  /// Get current user
  static User? get currentUser => client.auth.currentUser;

  /// Get current user ID
  static String? get currentUserId => client.auth.currentUser?.id;

  /// Check if user is authenticated
  static bool get isAuthenticated => client.auth.currentUser != null;
}
