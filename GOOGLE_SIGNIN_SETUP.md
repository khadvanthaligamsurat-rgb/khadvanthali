# Google Sign-In Setup Guide

This guide provides step-by-step instructions for configuring Google Sign-In across Web, iOS, and Android platforms.

## Prerequisites

- Google Cloud Console account
- Firebase project created
- Access to Firebase Console

## Table of Contents

1. [Google Cloud Console Setup](#google-cloud-console-setup)
2. [Web Platform Configuration](#web-platform-configuration)
3. [iOS Platform Configuration](#ios-platform-configuration)
4. [Android Platform Configuration](#android-platform-configuration)
5. [Testing](#testing)
6. [Troubleshooting](#troubleshooting)

---

## Google Cloud Console Setup

### 1. Create OAuth 2.0 Credentials

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Select your project: `khadvanthali`
3. Navigate to **APIs & Services** > **Credentials**
4. If you haven't already, configure the **OAuth consent screen**:
   - Click **OAuth consent screen** in the left sidebar
   - Choose **External** user type (or Internal if using Google Workspace)
   - Fill in the required fields:
     - App name: `Family & Community Management`
     - User support email: Your email
     - Developer contact email: Your email
   - Click **Save and Continue**
   - Add scopes (optional for basic sign-in)
   - Click **Save and Continue**

### 2. Create Web OAuth Client ID

1. Go to **Credentials** tab
2. Click **+ CREATE CREDENTIALS** > **OAuth client ID**
3. Select **Web application**
4. Name: `Web Client (GAM)`
5. Add **Authorized JavaScript origins**:
   ```
   http://localhost
   http://localhost:8080
   http://localhost:3000
   ```
   *Add your production domain when deploying*

6. Add **Authorized redirect URIs**:
   ```
   http://localhost
   http://localhost:8080
   http://localhost:3000
   ```
   *Add your production domain redirect URIs when deploying*

7. Click **Create**
8. **Copy the Client ID** - this should already be in your `app_constants.dart`:
   ```
   503324263072-tkniqh5nd7h554fb8a05oeo8meefnm4u.apps.googleusercontent.com
   ```

---

## Web Platform Configuration

### Current Status: ✅ COMPLETED

The web platform is already configured with:
- Google Identity Services SDK added to `index.html`
- Client ID configured in `app_constants.dart`
- Proper GoogleSignIn initialization in `auth_service.dart`

### Required Redirect URIs in Google Cloud Console

Ensure these are added to your Web OAuth Client:

**For Local Development:**
```
http://localhost
http://localhost:8080
http://localhost:3000
```

**For Production (add your actual domain):**
```
https://yourdomain.com
https://www.yourdomain.com
```

---

## iOS Platform Configuration

### 1. Get iOS Client ID from Firebase Console

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project: `khadvanthali`
3. Click the **iOS app** (or add one if not exists)
4. Go to **Project Settings** > **General**
5. Scroll down to **Your apps** section
6. Under the iOS app, find the **Client ID** in the configuration
7. It will look like: `XXXXXXXXXX-XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX.apps.googleusercontent.com`

### 2. Update Info.plist

1. Open `ios/Runner/Info.plist`
2. Find the `CFBundleURLSchemes` section (around line 76)
3. Replace `INSERT_IOS_URL_SCHEME_HERE` with the **reversed client ID**

**Example:**
If your iOS Client ID is:
```
123456789-abc123def456.apps.googleusercontent.com
```

The reversed client ID is:
```
com.googleusercontent.apps.123456789-abc123def456
```

**Update Info.plist:**
```xml
<key>CFBundleURLSchemes</key>
<array>
    <string>com.googleusercontent.apps.123456789-abc123def456</string>
</array>
```

### 3. Update auth_service.dart

1. Open `lib/services/auth_service.dart`
2. Find the TODO comment for `iosClientId`
3. Uncomment and add your iOS Client ID:

```dart
final GoogleSignIn _googleSignIn = GoogleSignIn(
  clientId: kIsWeb ? AppConstants.googleClientId : null,
  iosClientId: '123456789-abc123def456.apps.googleusercontent.com',
);
```

### 4. Verify GoogleService-Info.plist

Ensure `ios/Runner/GoogleService-Info.plist` exists and contains:
- ✅ PROJECT_ID: `khadvanthali`
- ✅ BUNDLE_ID: `com.example.gam`
- ✅ GOOGLE_APP_ID: `1:466254855100:ios:f53338dd717af6403409b9`

---

## Android Platform Configuration

### 1. Get SHA-1 Fingerprint

**For Debug Build:**
```bash
cd android
./gradlew signingReport
```

Look for the **SHA-1** fingerprint under `Variant: debug` and `Config: debug`.

**Alternative method using keytool:**
```bash
keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
```

Copy the **SHA-1** fingerprint (format: `XX:XX:XX:XX:...`)

### 2. Add SHA-1 to Firebase Console

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project: `khadvanthali`
3. Click the **Android app** (or add one if not exists)
4. Click the **Settings gear icon** > **Project Settings**
5. Scroll down to **Your apps** > Android app
6. Click **Add fingerprint**
7. Paste your SHA-1 fingerprint
8. Click **Save**

### 3. Download Updated google-services.json

**CRITICAL:** After adding SHA-1 fingerprint, you MUST download a new `google-services.json`:

1. In Firebase Console, under your Android app settings
2. Click **Download google-services.json**
3. Replace the existing file at: `android/app/google-services.json`

The new file will contain the `oauth_client` array with your OAuth client IDs.

**Verify the file contains:**
```json
{
  "client": [
    {
      "oauth_client": [
        {
          "client_id": "...",
          "client_type": 3
        }
      ]
    }
  ]
}
```

### 4. Clean and Rebuild

```bash
flutter clean
flutter pub get
cd android
./gradlew clean
cd ..
flutter build apk --debug
```

---

## Testing

### Web Testing

1. **Start the development server:**
   ```bash
   flutter run -d chrome --web-port 8080
   ```

2. **Test the sign-in flow:**
   - Click "Sign in with Google"
   - Google OAuth consent screen should appear
   - Select your Google account
   - Grant permissions
   - Should redirect back to the app successfully

3. **Expected behavior:**
   - ✅ No `redirect_uri_mismatch` error
   - ✅ Successful authentication
   - ✅ User data loaded from Supabase

### iOS Testing

1. **Run on iOS simulator or device:**
   ```bash
   flutter run -d ios
   ```

2. **Test the sign-in flow:**
   - Click "Sign in with Google"
   - Safari/in-app browser opens with Google sign-in
   - Complete authentication
   - App receives callback and completes sign-in

3. **Expected behavior:**
   - ✅ No crashes
   - ✅ Successful return to app after authentication
   - ✅ User logged in successfully

### Android Testing

1. **Run on Android emulator or device:**
   ```bash
   flutter run -d android
   ```

2. **Test the sign-in flow:**
   - Click "Sign in with Google"
   - Google account picker appears
   - Select account
   - Grant permissions
   - Return to app

3. **Expected behavior:**
   - ✅ No crashes
   - ✅ Account picker shows available Google accounts
   - ✅ Successful authentication

---

## Troubleshooting

### Web Issues

#### Error: `redirect_uri_mismatch`

**Cause:** The redirect URI is not configured in Google Cloud Console.

**Solution:**
1. Go to Google Cloud Console > Credentials
2. Edit your Web OAuth Client
3. Add the exact URI shown in the error message to **Authorized redirect URIs**
4. Common URIs to add:
   - `http://localhost`
   - `http://localhost:8080`
   - Your production domain

#### Error: `popup_blocked`

**Cause:** Browser is blocking the OAuth popup.

**Solution:**
1. Allow popups for your development domain
2. Check browser console for popup blocker messages

### iOS Issues

#### Error: App doesn't return after authentication

**Cause:** URL scheme not properly configured.

**Solution:**
1. Verify `Info.plist` has the correct reversed client ID
2. Ensure the reversed client ID matches your iOS OAuth client
3. Format should be: `com.googleusercontent.apps.XXXXXXXXXX-XXXXXXXX`

#### Error: `Invalid client ID`

**Cause:** Wrong iOS client ID in `auth_service.dart`.

**Solution:**
1. Get the correct iOS client ID from Firebase Console
2. Update `iosClientId` parameter in `auth_service.dart`
3. Ensure it's the iOS-specific client ID, not the web client ID

### Android Issues

#### Error: `DEVELOPER_ERROR` or `Sign in failed`

**Cause:** Missing or incorrect SHA-1 fingerprint.

**Solution:**
1. Generate SHA-1 fingerprint using `./gradlew signingReport`
2. Add it to Firebase Console
3. Download new `google-services.json`
4. Replace the old file
5. Run `flutter clean` and rebuild

#### Error: Empty `oauth_client` array

**Cause:** `google-services.json` downloaded before adding SHA-1.

**Solution:**
1. Add SHA-1 fingerprint to Firebase Console
2. Download a fresh `google-services.json`
3. Verify it contains the `oauth_client` array with client IDs

#### Error: Package name mismatch

**Cause:** Package name in `google-services.json` doesn't match `build.gradle`.

**Solution:**
1. Check `android/app/build.gradle` for `applicationId`
2. Ensure it matches the package name in Firebase Console
3. Current package: `com.example.gam`

### General Issues

#### Error: `Failed to get Google tokens`

**Cause:** OAuth flow interrupted or cancelled.

**Solution:**
1. Ensure user completes the entire OAuth flow
2. Check for network connectivity
3. Verify OAuth consent screen is properly configured

#### Error: Supabase authentication fails

**Cause:** Supabase not configured to accept Google OAuth.

**Solution:**
1. Go to Supabase Dashboard > Authentication > Providers
2. Enable Google provider
3. Add your OAuth client ID and secret
4. Ensure redirect URLs are configured

---

## Quick Reference

### Current Configuration

**Project ID:** `khadvanthali`  
**Package Name (Android):** `com.example.gam`  
**Bundle ID (iOS):** `com.example.gam`  
**Web Client ID:** `503324263072-tkniqh5nd7h554fb8a05oeo8meefnm4u.apps.googleusercontent.com`

### Files to Update

1. ✅ `web/index.html` - Google SDK added
2. ✅ `lib/services/auth_service.dart` - GoogleSignIn configuration updated
3. ⏳ `ios/Runner/Info.plist` - Add reversed iOS client ID
4. ⏳ `lib/services/auth_service.dart` - Add iOS client ID parameter
5. ⏳ `android/app/google-services.json` - Download new file with OAuth clients

### Next Steps

1. **Get iOS Client ID** from Firebase Console
2. **Update Info.plist** with reversed client ID
3. **Update auth_service.dart** with iOS client ID
4. **Add SHA-1 fingerprint** to Firebase Console for Android
5. **Download new google-services.json** for Android
6. **Test on all platforms**

---

## Support

If you encounter issues not covered in this guide:

1. Check the error message carefully
2. Verify all client IDs are correct
3. Ensure redirect URIs match exactly
4. Check Firebase Console configuration
5. Review Google Cloud Console OAuth settings

For Supabase-specific issues, refer to the [Supabase Auth Documentation](https://supabase.com/docs/guides/auth/social-login/auth-google).
