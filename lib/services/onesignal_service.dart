import 'package:onesignal_flutter/onesignal_flutter.dart';
import '../config/app_constants.dart';
import 'package:flutter/foundation.dart';

/// Service to handle OneSignal notifications
class OneSignalService {
  static final OneSignalService _instance = OneSignalService._internal();
  factory OneSignalService() => _instance;
  OneSignalService._internal();

  /// Initialize OneSignal
  Future<void> initialize() async {
    // Basic setup
    OneSignal.Debug.setLogLevel(OSLogLevel.verbose);
    
    // Replace with your OneSignal App ID
    OneSignal.initialize(AppConstants.oneSignalAppId);

    // Request permission for notifications
    // On web, this will show the browser's native permission prompt
    if (!kIsWeb) {
      await OneSignal.Notifications.requestPermission(true);
    }
  }

  /// Set external user ID (use Supabase User ID)
  Future<void> setExternalUserId(String userId) async {
    try {
      await OneSignal.login(userId);
    } catch (e) {
      debugPrint('Error setting external user ID: $e');
    }
  }

  /// Remove external user ID on logout
  Future<void> removeExternalUserId() async {
    try {
      await OneSignal.logout();
    } catch (e) {
      debugPrint('Error removing external user ID: $e');
    }
  }

  /// Add tags to user for targeted notifications
  Future<void> sendTags(Map<String, String> tags) async {
    try {
      await OneSignal.User.addTags(tags);
    } catch (e) {
      debugPrint('Error sending tags: $e');
    }
  }
}
