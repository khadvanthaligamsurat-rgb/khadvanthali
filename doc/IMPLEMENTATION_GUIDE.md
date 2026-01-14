# Complete Implementation Guide
## Family & Community Management Platform

This guide provides step-by-step instructions to implement the complete application.

---

## Part 1: Supabase Setup

### Step 1: Create Supabase Project

1. Go to [supabase.com](https://supabase.com)
2. Create a new project
3. Note down:
   - Project URL
   - Anon/Public Key
   - Service Role Key (for admin operations)

### Step 2: Run Database Schema

1. Open Supabase SQL Editor
2. Copy contents from `supabase/schema.sql`
3. Execute the SQL
4. Verify all tables are created

### Step 3: Apply RLS Policies

1. In SQL Editor, copy contents from `supabase/rls_policies.sql`
2. Execute the SQL
3. Verify RLS is enabled on all tables

### Step 4: Create Storage Buckets

In Supabase Dashboard → Storage:

1. **profile-images**
   - Public bucket
   - Max file size: 10MB
   - Allowed MIME types: image/jpeg, image/png, image/webp

2. **chat-images**
   - Public bucket
   - Max file size: 10MB
   - Allowed MIME types: image/jpeg, image/png, image/webp

3. **advertisements**
   - Public bucket
   - Max file size: 10MB
   - Allowed MIME types: image/jpeg, image/png, image/webp

4. **form-uploads**
   - Private bucket
   - Max file size: 10MB
   - Allowed MIME types: application/pdf, image/*, */*

### Step 5: Configure Storage Policies

For each bucket, add these policies:

**profile-images:**
```sql
-- SELECT: Anyone can view
CREATE POLICY "Public Access"
ON storage.objects FOR SELECT
USING (bucket_id = 'profile-images');

-- INSERT: Authenticated users only
CREATE POLICY "Authenticated users can upload"
ON storage.objects FOR INSERT
WITH CHECK (
  bucket_id = 'profile-images' AND
  auth.role() = 'authenticated'
);

-- DELETE: Owner only
CREATE POLICY "Users can delete own images"
ON storage.objects FOR DELETE
USING (
  bucket_id = 'profile-images' AND
  auth.uid()::text = (storage.foldername(name))[1]
);
```

**chat-images:**
```sql
-- SELECT: Group members only (simplified - public for MVP)
CREATE POLICY "Public Access"
ON storage.objects FOR SELECT
USING (bucket_id = 'chat-images');

-- INSERT: Authenticated users
CREATE POLICY "Authenticated users can upload"
ON storage.objects FOR INSERT
WITH CHECK (
  bucket_id = 'chat-images' AND
  auth.role() = 'authenticated'
);
```

**advertisements:**
```sql
-- SELECT: Anyone
CREATE POLICY "Public Access"
ON storage.objects FOR SELECT
USING (bucket_id = 'advertisements');

-- INSERT: Authenticated users
CREATE POLICY "Authenticated users can upload"
ON storage.objects FOR INSERT
WITH CHECK (
  bucket_id = 'advertisements' AND
  auth.role() = 'authenticated'
);

-- DELETE: Owner or admin
CREATE POLICY "Owner can delete"
ON storage.objects FOR DELETE
USING (
  bucket_id = 'advertisements' AND
  auth.uid()::text = (storage.foldername(name))[1]
);
```

**form-uploads:**
```sql
-- SELECT: Owner or developer
CREATE POLICY "Owner or developer can view"
ON storage.objects FOR SELECT
USING (
  bucket_id = 'form-uploads' AND
  (
    auth.uid()::text = (storage.foldername(name))[1] OR
    (SELECT role FROM users WHERE id = auth.uid()) = 'developer'
  )
);

-- INSERT: Authenticated users
CREATE POLICY "Authenticated users can upload"
ON storage.objects FOR INSERT
WITH CHECK (
  bucket_id = 'form-uploads' AND
  auth.role() = 'authenticated'
);

-- DELETE: Developer only
CREATE POLICY "Developer can delete"
ON storage.objects FOR DELETE
USING (
  bucket_id = 'form-uploads' AND
  (SELECT role FROM users WHERE id = auth.uid()) = 'developer'
);
```

### Step 6: Enable Google OAuth

1. Go to Authentication → Providers
2. Enable Google provider
3. Add your OAuth credentials:
   - Get from [Google Cloud Console](https://console.cloud.google.com)
   - Create OAuth 2.0 Client ID
   - Add authorized redirect URI: `https://YOUR_PROJECT_REF.supabase.co/auth/v1/callback`
   - Add authorized JavaScript origins: `http://localhost:3000`, your production domain

4. Add Google Client ID to Flutter app (see below)

### Step 7: Create First Admin User

After schema is applied:

1. Sign up a test user via Google OAuth
2. In Supabase SQL Editor:

```sql
-- Update user to developer role and approve
UPDATE users
SET role = 'developer', status = 'approved'
WHERE email = 'your-email@gmail.com';
```

3. Create default General group:

```sql
INSERT INTO groups (name, description, is_default, is_private, created_by)
VALUES (
  'General',
  'Default community group for all members',
  TRUE,
  FALSE,
  (SELECT id FROM users WHERE email = 'your-email@gmail.com')
);
```

---

## Part 2: Flutter Configuration

### Step 1: Update Configuration Files

**lib/config/app_constants.dart:**

Replace placeholders:
```dart
static const String supabaseUrl = 'https://YOUR_PROJECT_REF.supabase.co';
static const String supabaseAnonKey = 'YOUR_ANON_KEY';
static const String googleClientId = 'YOUR_GOOGLE_CLIENT_ID';
```

### Step 2: Install Dependencies

```bash
cd /Users/hetvin/Developer/demo/gam
flutter pub get
```

### Step 3: Web Configuration

**web/index.html** - Add Google Sign-In meta tag in `<head>`:

```html
<meta name="google-signin-client_id" content="YOUR_GOOGLE_CLIENT_ID">
```

---

## Part 3: Core Models Implementation

Create all model files in `lib/models/`:

### family_model.dart

```dart
import 'enums.dart';

class FamilyModel {
  final String id;
  final String userId;
  final String email;
  final String firstName;
  final String surname;
  final DateTime dateOfBirth;
  final String fatherName;
  final String motherName;
  final String mobileNumber;
  final String address;
  final BloodGroup bloodGroup;
  final String profession;
  final EducationLevel educationLevel;
  final String? degreeName;
  final MaritalStatus maritalStatus;
  final String? partnerFirstName;
  final String? partnerSurname;
  final DateTime? partnerDob;
  final String? partnerFatherName;
  final String? partnerMotherName;
  final String? partnerMobile;
  final BloodGroup? partnerBloodGroup;
  final String? partnerProfession;
  final EducationLevel? partnerEducationLevel;
  final String? partnerDegreeName;
  final String? profileImageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  FamilyModel({
    required this.id,
    required this.userId,
    required this.email,
    required this.firstName,
    required this.surname,
    required this.dateOfBirth,
    required this.fatherName,
    required this.motherName,
    required this.mobileNumber,
    required this.address,
    required this.bloodGroup,
    required this.profession,
    required this.educationLevel,
    this.degreeName,
    required this.maritalStatus,
    this.partnerFirstName,
    this.partnerSurname,
    this.partnerDob,
    this.partnerFatherName,
    this.partnerMotherName,
    this.partnerMobile,
    this.partnerBloodGroup,
    this.partnerProfession,
    this.partnerEducationLevel,
    this.partnerDegreeName,
    this.profileImageUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  factory FamilyModel.fromJson(Map<String, dynamic> json) {
    return FamilyModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      email: json['email'] as String,
      firstName: json['first_name'] as String,
      surname: json['surname'] as String,
      dateOfBirth: DateTime.parse(json['date_of_birth'] as String),
      fatherName: json['father_name'] as String,
      motherName: json['mother_name'] as String,
      mobileNumber: json['mobile_number'] as String,
      address: json['address'] as String,
      bloodGroup: BloodGroup.fromString(json['blood_group'] as String),
      profession: json['profession'] as String,
      educationLevel: EducationLevel.fromString(json['education_level'] as String),
      degreeName: json['degree_name'] as String?,
      maritalStatus: MaritalStatus.fromString(json['marital_status'] as String),
      partnerFirstName: json['partner_first_name'] as String?,
      partnerSurname: json['partner_surname'] as String?,
      partnerDob: json['partner_dob'] != null
          ? DateTime.parse(json['partner_dob'] as String)
          : null,
      partnerFatherName: json['partner_father_name'] as String?,
      partnerMotherName: json['partner_mother_name'] as String?,
      partnerMobile: json['partner_mobile'] as String?,
      partnerBloodGroup: json['partner_blood_group'] != null
          ? BloodGroup.fromString(json['partner_blood_group'] as String)
          : null,
      partnerProfession: json['partner_profession'] as String?,
      partnerEducationLevel: json['partner_education_level'] != null
          ? EducationLevel.fromString(json['partner_education_level'] as String)
          : null,
      partnerDegreeName: json['partner_degree_name'] as String?,
      profileImageUrl: json['profile_image_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'email': email,
      'first_name': firstName,
      'surname': surname,
      'date_of_birth': dateOfBirth.toIso8601String().split('T')[0],
      'father_name': fatherName,
      'mother_name': motherName,
      'mobile_number': mobileNumber,
      'address': address,
      'blood_group': bloodGroup.value,
      'profession': profession,
      'education_level': educationLevel.value,
      'degree_name': degreeName,
      'marital_status': maritalStatus.value,
      'partner_first_name': partnerFirstName,
      'partner_surname': partnerSurname,
      'partner_dob': partnerDob?.toIso8601String().split('T')[0],
      'partner_father_name': partnerFatherName,
      'partner_mother_name': partnerMotherName,
      'partner_mobile': partnerMobile,
      'partner_blood_group': partnerBloodGroup?.value,
      'partner_profession': partnerProfession,
      'partner_education_level': partnerEducationLevel?.value,
      'partner_degree_name': partnerDegreeName,
      'profile_image_url': profileImageUrl,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  String get fullName => '$firstName $surname';
  String? get partnerFullName =>
      partnerFirstName != null && partnerSurname != null
          ? '$partnerFirstName $partnerSurname'
          : null;
}
```

### message_model.dart

```dart
class MessageModel {
  final String id;
  final String groupId;
  final String userId;
  final String? content;
  final String? imageUrl;
  final DateTime createdAt;

  // Populated from join
  final String? senderName;
  final String? senderEmail;
  final String? senderProfileImage;

  MessageModel({
    required this.id,
    required this.groupId,
    required this.userId,
    this.content,
    this.imageUrl,
    required this.createdAt,
    this.senderName,
    this.senderEmail,
    this.senderProfileImage,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'] as String,
      groupId: json['group_id'] as String,
      userId: json['user_id'] as String,
      content: json['content'] as String?,
      imageUrl: json['image_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      senderName: json['sender_name'] as String?,
      senderEmail: json['sender_email'] as String?,
      senderProfileImage: json['sender_profile_image'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'group_id': groupId,
      'user_id': userId,
      'content': content,
      'image_url': imageUrl,
      'created_at': createdAt.toIso8601String(),
    };
  }

  bool get hasContent => content != null && content!.isNotEmpty;
  bool get hasImage => imageUrl != null && imageUrl!.isNotEmpty;
}
```

### advertisement_model.dart

```dart
class AdvertisementModel {
  final String id;
  final String userId;
  final String imageUrl;
  final String? caption;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Populated from join
  final String? userName;
  final String? userEmail;
  final String? userProfileImage;

  AdvertisementModel({
    required this.id,
    required this.userId,
    required this.imageUrl,
    this.caption,
    required this.createdAt,
    required this.updatedAt,
    this.userName,
    this.userEmail,
    this.userProfileImage,
  });

  factory AdvertisementModel.fromJson(Map<String, dynamic> json) {
    return AdvertisementModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      imageUrl: json['image_url'] as String,
      caption: json['caption'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      userName: json['user_name'] as String?,
      userEmail: json['user_email'] as String?,
      userProfileImage: json['user_profile_image'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'image_url': imageUrl,
      'caption': caption,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
```

### form_model.dart

```dart
class FormModel {
  final String id;
  final String title;
  final String? description;
  final String createdBy;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  FormModel({
    required this.id,
    required this.title,
    this.description,
    required this.createdBy,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  factory FormModel.fromJson(Map<String, dynamic> json) {
    return FormModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      createdBy: json['created_by'] as String,
      isActive: json['is_active'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'created_by': createdBy,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
```

### form_field_model.dart

```dart
import 'enums.dart';

class FormFieldModel {
  final String id;
  final String formId;
  final String fieldLabel;
  final FormFieldType fieldType;
  final bool isRequired;
  final List<String>? dropdownOptions;
  final FileType? allowedFileType;
  final int fieldOrder;
  final DateTime createdAt;

  FormFieldModel({
    required this.id,
    required this.formId,
    required this.fieldLabel,
    required this.fieldType,
    required this.isRequired,
    this.dropdownOptions,
    this.allowedFileType,
    required this.fieldOrder,
    required this.createdAt,
  });

  factory FormFieldModel.fromJson(Map<String, dynamic> json) {
    return FormFieldModel(
      id: json['id'] as String,
      formId: json['form_id'] as String,
      fieldLabel: json['field_label'] as String,
      fieldType: FormFieldType.fromString(json['field_type'] as String),
      isRequired: json['is_required'] as bool,
      dropdownOptions: json['dropdown_options'] != null
          ? List<String>.from(json['dropdown_options'] as List)
          : null,
      allowedFileType: json['allowed_file_type'] != null
          ? FileType.fromString(json['allowed_file_type'] as String)
          : null,
      fieldOrder: json['field_order'] as int,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'form_id': formId,
      'field_label': fieldLabel,
      'field_type': fieldType.value,
      'is_required': isRequired,
      'dropdown_options': dropdownOptions,
      'allowed_file_type': allowedFileType?.value,
      'field_order': fieldOrder,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
```

---

## Part 4: Supabase Client Configuration

**lib/config/supabase_config.dart:**

```dart
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app_constants.dart';

class SupabaseConfig {
  static SupabaseClient? _client;

  /// Initialize Supabase
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: AppConstants.supabaseUrl,
      anonKey: AppConstants.supabaseAnonKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
      ),
    );
    _client = Supabase.instance.client;
  }

  /// Get Supabase client instance
  static SupabaseClient get client {
    if (_client == null) {
      throw Exception('Supabase not initialized. Call SupabaseConfig.initialize() first.');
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
```

---

## Part 5: Service Layer Implementation

### storage_service.dart

```dart
import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../config/app_constants.dart';
import 'package:uuid/uuid.dart';

class StorageService {
  final SupabaseClient _client = SupabaseConfig.client;
  final Uuid _uuid = const Uuid();

  /// Upload profile image
  Future<String> uploadProfileImage(Uint8List fileBytes, String fileName) async {
    return _uploadFile(
      bucketName: AppConstants.profileImagesBucket,
      fileBytes: fileBytes,
      fileName: fileName,
      folder: SupabaseConfig.currentUserId!,
    );
  }

  /// Upload chat image
  Future<String> uploadChatImage(Uint8List fileBytes, String fileName) async {
    return _uploadFile(
      bucketName: AppConstants.chatImagesBucket,
      fileBytes: fileBytes,
      fileName: fileName,
      folder: SupabaseConfig.currentUserId!,
    );
  }

  /// Upload advertisement image
  Future<String> uploadAdvertisementImage(Uint8List fileBytes, String fileName) async {
    return _uploadFile(
      bucketName: AppConstants.advertisementsBucket,
      fileBytes: fileBytes,
      fileName: fileName,
      folder: SupabaseConfig.currentUserId!,
    );
  }

  /// Upload form file
  Future<String> uploadFormFile(Uint8List fileBytes, String fileName) async {
    return _uploadFile(
      bucketName: AppConstants.formUploadsBucket,
      fileBytes: fileBytes,
      fileName: fileName,
      folder: SupabaseConfig.currentUserId!,
    );
  }

  /// Generic file upload
  Future<String> _uploadFile({
    required String bucketName,
    required Uint8List fileBytes,
    required String fileName,
    required String folder,
  }) async {
    try {
      // Generate unique filename
      final extension = fileName.split('.').last;
      final uniqueFileName = '${_uuid.v4()}.$extension';
      final path = '$folder/$uniqueFileName';

      // Upload file
      await _client.storage.from(bucketName).uploadBinary(
            path,
            fileBytes,
            fileOptions: FileOptions(
              upsert: false,
              contentType: _getContentType(extension),
            ),
          );

      // Get public URL
      final url = _client.storage.from(bucketName).getPublicUrl(path);
      return url;
    } catch (e) {
      throw Exception('Failed to upload file: $e');
    }
  }

  /// Delete file from storage
  Future<void> deleteFile(String bucketName, String path) async {
    try {
      await _client.storage.from(bucketName).remove([path]);
    } catch (e) {
      throw Exception('Failed to delete file: $e');
    }
  }

  /// Get content type from extension
  String _getContentType(String extension) {
    switch (extension.toLowerCase()) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'pdf':
        return 'application/pdf';
      default:
        return 'application/octet-stream';
    }
  }
}
```

---

## Part 6: Authentication Flow

### auth_service.dart

```dart
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../config/app_constants.dart';
import '../models/user_model.dart';

class AuthService {
  final SupabaseClient _client = SupabaseConfig.client;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId: AppConstants.googleClientId,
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
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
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
```

---

## Part 7: Provider Pattern Implementation

### auth_provider.dart

```dart
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _error;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _currentUser != null;

  AuthProvider() {
    _initialize();
  }

  /// Initialize and check existing session
  Future<void> _initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      _currentUser = await _authService.getCurrentUser();
      if (_currentUser != null) {
        await _authService.updateLastLogin();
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
      await _authService.updateLastLogin();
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
    try {
      _currentUser = await _authService.getCurrentUser();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
```

---

## Part 8: Main App Entry Point

### main.dart

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'config/supabase_config.dart';
import 'providers/auth_provider.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase
  await SupabaseConfig.initialize();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        // Add other providers here as you build them
      ],
      child: const MyApp(),
    ),
  );
}
```

### app.dart

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/pending_approval_screen.dart';
import 'screens/family/family_head_form_screen.dart';
import 'screens/dashboard/main_dashboard_screen.dart';
import 'config/theme.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Family & Community Management',
      theme: AppTheme.lightTheme,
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

        // Needs family head registration
        if (user.needsFamilyHeadRegistration) {
          return const FamilyHeadFormScreen();
        }

        // Approved - show dashboard
        return const MainDashboardScreen();
      },
    );
  }
}
```

### config/theme.dart

```dart
import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.blue,
        brightness: Brightness.light,
      ),
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
      ),
      cardTheme: CardTheme(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        filled: true,
      ),
    );
  }
}
```

---

## Part 9: Sample Screens

### screens/auth/login_screen.dart

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo/Title
              const Icon(
                Icons.family_restroom,
                size: 80,
                color: Colors.blue,
              ),
              const SizedBox(height: 24),
              const Text(
                'Family & Community\nManagement',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 48),

              // Google Sign-In Button
              Consumer<AuthProvider>(
                builder: (context, authProvider, child) {
                  if (authProvider.isLoading) {
                    return const CircularProgressIndicator();
                  }

                  return ElevatedButton.icon(
                    onPressed: () async {
                      await authProvider.signInWithGoogle();
                    },
                    icon: const Icon(Icons.login),
                    label: const Text('Sign in with Google'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                    ),
                  );
                },
              ),

              // Error message
              Consumer<AuthProvider>(
                builder: (context, authProvider, child) {
                  if (authProvider.error != null) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Text(
                        authProvider.error!,
                        style: const TextStyle(color: Colors.red),
                        textAlign: TextAlign.center,
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

### screens/auth/pending_approval_screen.dart

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class PendingApprovalScreen extends StatelessWidget {
  const PendingApprovalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pending Approval'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<AuthProvider>().signOut();
            },
          ),
        ],
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 500),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.hourglass_empty,
                size: 80,
                color: Colors.orange,
              ),
              const SizedBox(height: 24),
              const Text(
                'Account Pending Approval',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const Text(
                'Your account is pending approval from an administrator. '
                'You will receive access once your account has been reviewed and approved.',
                style: TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: () {
                  context.read<AuthProvider>().refreshUser();
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Check Status'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

### screens/auth/rejected_screen.dart

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class RejectedScreen extends StatelessWidget {
  const RejectedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Account Rejected'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<AuthProvider>().signOut();
            },
          ),
        ],
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 500),
          padding: const EdgeInsets.all(24),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.block,
                size: 80,
                color: Colors.red,
              ),
              SizedBox(height: 24),
              Text(
                'Account Rejected',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 16),
              Text(
                'Your account request has been rejected. '
                'Please contact the administrator for more information.',
                style: TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

---

## Part 10: Next Steps

The implementation guide continues with:

1. **Family Head Form Screen** - Complex multi-step form with conditional logic
2. **Family Management** - CRUD for family members
3. **Group & Chat System** - Real-time messaging with Supabase subscriptions
4. **Advertisement Feed** - Instagram-style UI
5. **Dynamic Form Builder** - Developer tool to create forms
6. **Admin Approval Queue** - Approve/reject users
7. **Role-based Navigation** - Adaptive UI based on user role

---

## Testing Checklist

- [ ] Google OAuth configuration working
- [ ] User creation triggers work
- [ ] RLS policies prevent unauthorized access
- [ ] Family head form validation works
- [ ] Conditional fields (degree, partner) display correctly
- [ ] File uploads to Storage work
- [ ] Messages appear in real-time
- [ ] Only admins can create groups
- [ ] Only developers can create forms
- [ ] Form submissions cannot be edited
- [ ] Approval workflow completes successfully

---

## Production Deployment

1. **Environment Variables**
   - Never commit credentials
   - Use `.env` files (add to `.gitignore`)
   - Configure in Flutter using `flutter_dotenv`

2. **Build for Production**
   ```bash
   flutter build web --release
   ```

3. **Deploy**
   - Host on Firebase Hosting, Vercel, or Netlify
   - Configure custom domain
   - Enable HTTPS

4. **Security**
   - Test all RLS policies thoroughly
   - Enable Supabase rate limiting
   - Configure CORS properly
   - Monitor error logs

5. **Backup Strategy**
   - Enable Supabase automatic backups
   - Export data regularly
   - Document recovery procedures

---

This implementation guide provides the foundation. Continue building screens and features following the same patterns.
