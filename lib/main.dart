import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:gam/firebase_options.dart';
import 'package:provider/provider.dart';
import 'config/supabase_config.dart';
import 'providers/auth_provider.dart';
import 'providers/user_provider.dart';
import 'providers/family_provider.dart';
import 'providers/approval_provider.dart';
import 'providers/group_provider.dart';
import 'providers/chat_provider.dart';
import 'providers/advertisement_provider.dart';
import 'providers/form_provider.dart';
import 'providers/file_upload_provider.dart';
import 'providers/surname_provider.dart';
import 'providers/result_provider.dart';
import 'providers/celebration_provider.dart';
import 'providers/village_provider.dart';
import 'providers/app_build_provider.dart';
import 'providers/locale_provider.dart';
import 'services/onesignal_service.dart';
import 'providers/theme_provider.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Services
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await SupabaseConfig.initialize();
    
    // Initialize OneSignal
    await OneSignalService().initialize();
  } catch (e) {
    // Initialization error handled by app if needed
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => FamilyProvider()),
        ChangeNotifierProvider(create: (_) => ApprovalProvider()),
        ChangeNotifierProvider(create: (_) => GroupProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => AdvertisementProvider()),
        ChangeNotifierProvider(create: (_) => FormProvider()),
        ChangeNotifierProvider(create: (_) => FileUploadProvider()),
        ChangeNotifierProvider(create: (_) => SurnameProvider()),
        ChangeNotifierProvider(create: (_) => VillageProvider()),
        ChangeNotifierProvider(create: (_) => ResultProvider()),
        ChangeNotifierProvider(create: (_) => CelebrationProvider()),
        ChangeNotifierProvider(create: (_) => AppBuildProvider()),
      ],
      child: const MyApp(),
    ),
  );
}
