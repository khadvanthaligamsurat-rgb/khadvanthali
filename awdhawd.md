# Kutumb (Family Management App) — Full Project Specification

## For AI-Assisted Development

---

## 1. PROJECT OVERVIEW

**App Name:** Kutumb (or your preferred name)
**Platforms:** Flutter Web + Android (Responsive)
**Backend:** Supabase (No RLS — use service role in edge functions or client with anon key + server-side validation)
**State Management:** Provider + Clean Architecture
**Localization:** English + Gujarati (flutter_localizations)
**Notifications:** OneSignal
**Theme:** White + Primary Color (Material 3, dual theme)

---

## 2. ENVIRONMENT VARIABLES (.env)

```env
# Supabase
SUPABASE_URL=your_supabase_project_url
SUPABASE_ANON_KEY=your_supabase_anon_key

# Google OAuth
GOOGLE_WEB_CLIENT_ID=your_google_web_client_id
GOOGLE_ANDROID_CLIENT_ID=your_google_android_client_id

# OneSignal
ONESIGNAL_APP_ID=your_onesignal_app_id

# App
APP_ENV=development
```

**How to use:**

- Add `flutter_dotenv` package
- Load in `main.dart`: `await dotenv.load(fileName: ".env");`
- Access: `dotenv.env['SUPABASE_URL']`
- Add `.env` to `.gitignore`
- Commit `.env.example` with empty values as template

---

## 3. FLUTTER PACKAGE DEPENDENCIES

```yaml
dependencies:
  flutter:
    sdk: flutter

  # Supabase
  supabase_flutter: ^2.5.6

  # Auth
  google_sign_in: ^6.2.1

  # State Management
  provider: ^6.1.2

  # Navigation
  go_router: ^13.2.0

  # Localization
  flutter_localizations:
    sdk: flutter
  intl: ^0.19.0

  # Location
  geolocator: ^11.0.0
  geocoding: ^3.0.0
  permission_handler: ^11.3.1

  # UI / Forms
  flutter_form_builder: ^9.3.0
  form_builder_validators: ^10.0.1
  country_state_city_picker: ^2.0.1 # or country_picker
  searchable_dropdown: ^2.2.1
  dropdown_search: ^5.0.6

  # Image
  image_picker: ^1.1.2
  cached_network_image: ^3.3.1

  # Notifications
  onesignal_flutter: ^5.2.5

  # Utils
  flutter_dotenv: ^5.1.0
  uuid: ^4.4.0
  intl_phone_field: ^3.2.0

  # Storage (Supabase Storage for images)
  # Already included in supabase_flutter

  # Responsive
  flutter_adaptive_scaffold: ^0.2.1
  responsive_framework: ^1.4.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.0
  build_runner: ^2.4.9
  json_serializable: ^6.8.0
```

---

## 4. SUPABASE DATABASE SCHEMA

### Run this SQL in Supabase SQL Editor:

```sql
-- ============================================================
-- ENUMS
-- ============================================================

CREATE TYPE gender_enum AS ENUM ('male', 'female');
CREATE TYPE marital_status_enum AS ENUM ('single', 'married', 'divorced', 'widowed');
CREATE TYPE blood_group_enum AS ENUM ('A+','A-','B+','B-','AB+','AB-','O+','O-');
CREATE TYPE family_position_enum AS ENUM (
  'family_head',
  'family_head_wife',
  'son',
  'daughter',
  'daughter_in_law',
  'son_in_law',
  'grandson',
  'granddaughter',
  'grandfather',
  'grandmother',
  'father',
  'mother',
  'brother',
  'sister',
  'uncle',
  'aunt',
  'nephew',
  'niece',
  'other'
);
CREATE TYPE request_status_enum AS ENUM ('pending', 'approved', 'rejected');
CREATE TYPE user_status_enum AS ENUM ('pending', 'active', 'suspended');

-- ============================================================
-- SURNAMES TABLE
-- ============================================================

CREATE TABLE surnames (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name_en TEXT NOT NULL,
  name_gu TEXT,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

-- Pre-populate common Gujarati surnames
INSERT INTO surnames (name_en, name_gu) VALUES
  ('Patel', 'પટેલ'),
  ('Shah', 'શાહ'),
  ('Desai', 'દેસાઈ'),
  ('Mehta', 'મહેતા'),
  ('Joshi', 'જોષી'),
  ('Modi', 'મોદી'),
  ('Trivedi', 'ત્રિવેદી'),
  ('Pandya', 'પંડ્યા'),
  ('Bhatt', 'ભટ્ટ'),
  ('Parikh', 'પારેખ');

-- ============================================================
-- VILLAGES TABLE
-- ============================================================

CREATE TABLE villages (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name_en TEXT NOT NULL,
  name_gu TEXT,
  district TEXT,
  state TEXT DEFAULT 'Gujarat',
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- ============================================================
-- USERS TABLE (App users — linked to Supabase Auth)
-- ============================================================

CREATE TABLE app_users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  auth_uid UUID UNIQUE,                    -- Supabase auth.users.id
  email TEXT UNIQUE NOT NULL,
  is_admin BOOLEAN DEFAULT false,
  is_family_head BOOLEAN DEFAULT false,
  status user_status_enum DEFAULT 'pending',
  onesignal_player_id TEXT,
  preferred_language TEXT DEFAULT 'en',    -- 'en' or 'gu'
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

-- ============================================================
-- FAMILIES TABLE
-- ============================================================

CREATE TABLE families (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  family_head_user_id UUID REFERENCES app_users(id),
  surname_id UUID REFERENCES surnames(id),
  village_id UUID REFERENCES villages(id),
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

-- ============================================================
-- FAMILY MEMBERS TABLE
-- ============================================================

CREATE TABLE family_members (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  family_id UUID NOT NULL REFERENCES families(id) ON DELETE CASCADE,
  app_user_id UUID REFERENCES app_users(id),  -- NULL for members without login

  -- Name fields
  surname_id UUID REFERENCES surnames(id),
  father_name TEXT,
  name_en TEXT NOT NULL,
  name_gu TEXT,

  -- Position
  family_position family_position_enum NOT NULL,

  -- Personal Info
  gender gender_enum,
  date_of_birth DATE,
  blood_group blood_group_enum,
  marital_status marital_status_enum DEFAULT 'single',
  couple_id UUID,                               -- Links married pairs (both members share same couple_id)

  -- Contact
  mobile_number TEXT,
  email TEXT,                                   -- Login email (fixed for family head, editable for others)
  profile_image_url TEXT,

  -- Village
  village_id UUID REFERENCES villages(id),

  -- Address (member's own address — can differ from family default)
  address_line1 TEXT,
  address_line2 TEXT,
  city TEXT,
  state TEXT,
  country TEXT DEFAULT 'India',
  postal_code TEXT,

  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

-- ============================================================
-- SURNAME CHANGE REQUESTS
-- ============================================================

CREATE TABLE surname_requests (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  requested_by_user_id UUID REFERENCES app_users(id),
  request_type TEXT NOT NULL,                   -- 'change_existing' | 'add_new'

  -- For change_existing
  existing_surname_id UUID REFERENCES surnames(id),

  -- For add_new or change
  proposed_name_en TEXT NOT NULL,
  proposed_name_gu TEXT,

  -- Admin response
  status request_status_enum DEFAULT 'pending',
  admin_note TEXT,
  reviewed_by UUID REFERENCES app_users(id),
  reviewed_at TIMESTAMPTZ,

  created_at TIMESTAMPTZ DEFAULT now()
);

-- ============================================================
-- VILLAGE REQUESTS
-- ============================================================

CREATE TABLE village_requests (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  requested_by_user_id UUID REFERENCES app_users(id),
  proposed_name_en TEXT NOT NULL,
  proposed_name_gu TEXT,
  district TEXT,
  status request_status_enum DEFAULT 'pending',
  admin_note TEXT,
  reviewed_by UUID REFERENCES app_users(id),
  reviewed_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- ============================================================
-- USER REGISTRATION REQUESTS (Admin must approve family heads)
-- ============================================================

CREATE TABLE registration_requests (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  app_user_id UUID NOT NULL REFERENCES app_users(id),
  family_member_id UUID REFERENCES family_members(id),
  status request_status_enum DEFAULT 'pending',
  admin_note TEXT,
  reviewed_by UUID REFERENCES app_users(id),
  reviewed_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- ============================================================
-- ADMIN LOGS (audit trail)
-- ============================================================

CREATE TABLE admin_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  admin_user_id UUID REFERENCES app_users(id),
  action TEXT NOT NULL,
  table_name TEXT,
  record_id UUID,
  details JSONB,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- ============================================================
-- INDEXES
-- ============================================================

CREATE INDEX idx_family_members_family_id ON family_members(family_id);
CREATE INDEX idx_family_members_app_user_id ON family_members(app_user_id);
CREATE INDEX idx_family_members_surname ON family_members(surname_id);
CREATE INDEX idx_family_members_village ON family_members(village_id);
CREATE INDEX idx_family_members_couple ON family_members(couple_id);
CREATE INDEX idx_families_head ON families(family_head_user_id);
CREATE INDEX idx_app_users_auth ON app_users(auth_uid);
CREATE INDEX idx_surname_requests_status ON surname_requests(status);
CREATE INDEX idx_registration_requests_status ON registration_requests(status);

-- ============================================================
-- UPDATED_AT TRIGGER FUNCTION
-- ============================================================

CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_app_users_updated BEFORE UPDATE ON app_users FOR EACH ROW EXECUTE FUNCTION update_updated_at();
CREATE TRIGGER trg_families_updated BEFORE UPDATE ON families FOR EACH ROW EXECUTE FUNCTION update_updated_at();
CREATE TRIGGER trg_family_members_updated BEFORE UPDATE ON family_members FOR EACH ROW EXECUTE FUNCTION update_updated_at();
```

---

## 5. SUPABASE STORAGE

```
Bucket name: profile-images
Public: false (use signed URLs)
Allowed MIME types: image/jpeg, image/png, image/webp
Max file size: 5MB
```

**Path convention:** `profile-images/{family_id}/{member_id}.jpg`

---

## 6. FLUTTER PROJECT STRUCTURE (Clean Architecture)

```
lib/
├── main.dart
├── app.dart                          # MaterialApp + GoRouter + Providers
├── core/
│   ├── constants/
│   │   ├── app_colors.dart
│   │   ├── app_strings.dart          # Keys for localization
│   │   ├── app_routes.dart
│   │   └── app_enums.dart
│   ├── theme/
│   │   ├── app_theme.dart            # Light + Dark theme
│   │   └── app_text_styles.dart
│   ├── localization/
│   │   ├── app_localizations.dart
│   │   ├── l10n/
│   │   │   ├── app_en.arb
│   │   │   └── app_gu.arb
│   ├── utils/
│   │   ├── validators.dart
│   │   ├── formatters.dart
│   │   ├── location_helper.dart
│   │   └── image_helper.dart
│   ├── widgets/
│   │   ├── location_badge.dart       # Always-visible location icon widget
│   │   ├── language_toggle.dart
│   │   ├── custom_dropdown.dart
│   │   ├── searchable_dialog.dart
│   │   └── loading_overlay.dart
│   └── services/
│       ├── supabase_service.dart
│       ├── location_service.dart
│       ├── notification_service.dart
│       └── storage_service.dart
│
├── data/
│   ├── models/
│   │   ├── app_user.dart
│   │   ├── family.dart
│   │   ├── family_member.dart
│   │   ├── surname.dart
│   │   ├── village.dart
│   │   ├── surname_request.dart
│   │   ├── village_request.dart
│   │   └── registration_request.dart
│   └── repositories/
│       ├── auth_repository.dart
│       ├── family_repository.dart
│       ├── member_repository.dart
│       ├── surname_repository.dart
│       ├── village_repository.dart
│       └── admin_repository.dart
│
├── providers/
│   ├── auth_provider.dart
│   ├── family_provider.dart
│   ├── member_provider.dart
│   ├── admin_provider.dart
│   ├── location_provider.dart
│   └── locale_provider.dart
│
└── features/
    ├── auth/
    │   ├── login_screen.dart
    │   └── status_screen.dart         # After login, pending approval
    │
    ├── onboarding/
    │   ├── family_head_form_screen.dart   # Step 1: Family head basic details
    │   └── address_form_screen.dart       # Step 2: Address details
    │
    ├── home/
    │   ├── home_screen.dart               # Dashboard (responsive: web/mobile)
    │   └── home_web_layout.dart
    │
    ├── profile/
    │   ├── profile_screen.dart
    │   └── edit_profile_screen.dart
    │
    ├── family/
    │   ├── family_list_screen.dart        # Shows family members for head
    │   ├── add_member_screen.dart
    │   ├── edit_member_screen.dart
    │   ├── member_detail_screen.dart
    │   └── partner_form_screen.dart       # Add spouse details
    │
    ├── surname/
    │   ├── surname_request_screen.dart    # User side — request add/change
    │   └── surname_dialog.dart
    │
    └── admin/
        ├── admin_home_screen.dart
        ├── admin_member_list_screen.dart
        ├── admin_member_detail_screen.dart
        ├── admin_registration_requests_screen.dart
        ├── admin_surname_requests_screen.dart
        └── admin_village_requests_screen.dart
```

---

## 7. APP FLOW — COMPLETE USER JOURNEY

### 7.1 Authentication Flow

```
App Launch
  ├── User NOT logged in → Login Screen
  │     └── [Google Sign In Button] (Only auth method)
  │           ├── New user → Create app_users record (status: pending)
  │           │     └── → Family Head Setup Flow (Section 7.2)
  │           └── Existing user
  │                 ├── status = 'pending' → Status Screen (waiting approval)
  │                 ├── status = 'active' + is_admin = false → Home Screen
  │                 └── status = 'active' + is_admin = true → Admin Home Screen
  └── User logged in → Check status (same routing as above)
```

**Note:** Admin users are created manually in database (`is_admin = true`). They skip all family setup.

### 7.2 Family Head Onboarding Flow

```
Step 1: Basic Info Form
  Fields:
  - Surname (dropdown from surnames table + "Request new" option at bottom)
  - Father Name (text field, Gujarati/English)
  - Name (text field)
  - Family Position = "Family Head" (pre-selected, shown as title, read-only)
  - Profile Image (optional, image picker)
  - Email (pre-filled from Google login, LOCKED — cannot change)
  - Blood Group (dropdown: A+, A-, B+, B-, AB+, AB-, O+, O-)
  - Gender (dropdown: Male, Female)
  - Date of Birth (date picker)
  - Village (dropdown with search + "Request new village" option)
  - Mobile Number (phone field with country code)

Step 2: Address Form
  Fields:
  - Address Line 1 (text)
  - Address Line 2 (text, optional)
  - Country (dropdown with search using country_picker package)
  - State (dropdown with search, filtered by country)
  - City (dropdown with search, filtered by state)
  - Postal Code (text)

Step 3: Submit → Create registration_request (pending)
  → Show Status Screen with message "Admin will review your request"
```

### 7.3 Surname Dropdown Behavior

```
Surname dropdown shows:
  ├── All active surnames from database
  └── At bottom: "Request new surname" option

Click "Request new surname":
  → Show dialog with:
      - "If existing surname has typo" → Text field (proposed correction) + select which surname to fix
      - "Add completely new surname" → Text field (new name EN + GU)
  → Creates surname_request record
  → Shows: "Request sent to admin"

In dropdown, pending requests show as:
  "Pending: Patel (correction)" — grayed out, not selectable
```

### 7.4 Family Member Management (Family Head)

```
Profile Screen → "Manage Family Members" button
  → Family Member List Screen
      Shows: All members in family with edit/delete options

Add Member Screen:
  - Surname: Pre-filled with family surname (editable)
  - Father Name: text
  - Name: text
  - Family Position: dropdown (all positions EXCEPT family_head)
  - Profile Image: optional
  - Email: text (IMPORTANT: this email = login credential for member)
  - Blood Group: dropdown
  - Gender: dropdown
  - Date of Birth: date picker
  - Village: pre-filled from family, editable per member
  - Mobile Number: phone field

  → Address Section (separate card):
     - Pre-filled from family head address
     - Member CAN edit — but changes save ONLY to member record
     - NOT affecting family address

  → Marital Status: dropdown (Single, Married, Divorced, Widowed)
       If "Married" selected:
         → Show sub-screen: "Add Partner Details"
         → Partner Form shows same fields as member form
         → On save: both members get same couple_id (UUID)
         → Both shown in family list

  → [Add Member] button → saves to family_members

Deleting a member:
  - Soft delete: is_active = false
  - If member has partner (couple_id) → ask "Also unlink partner's marital status?" → if yes, set partner.marital_status = 'single', partner.couple_id = null

Editing marital status to "Single" when was "Married":
  → Find partner via couple_id
  → Set both members: marital_status = 'single', couple_id = null
```

### 7.5 Member Login Flow

```
Member (not family head) opens app:
  → Google Sign In with the email saved by family head
  → System finds family_members record where email matches
  → Creates app_users record linked to that family_member
  → Member goes directly to home (NO admin approval needed for members)
  → Member can view their profile and edit most fields
     EXCEPT: email (locked for family head only — locked always)
              email of member: EDITABLE (but family head set the initial)
```

### 7.6 Home Screen

```
Mobile Layout:
  ┌─────────────────────────────┐
  │  [Location Icon] City, State │  ← Always visible location badge
  │  Welcome, {Name}             │
  │  Family: {Surname}           │
  ├─────────────────────────────┤
  │  [Profile] [Family] [...]    │  ← Bottom Nav or buttons
  └─────────────────────────────┘

Web Layout (side nav):
  ┌──────┬──────────────────────┐
  │ Nav  │   Main Content       │
  │ Menu │   Dashboard          │
  └──────┴──────────────────────┘

Profile button → Profile Screen
Family button → Family List Screen (own family only)
```

### 7.7 Profile Screen

```
Shows:
  - Profile image (tap to change)
  - Name, Surname, Father Name
  - Blood Group, DOB, Gender
  - Village, Mobile, Email (locked)
  - Address (editable)
  - Marital Status

Family Head sees additionally:
  - "Manage Family Members" → opens family management screen
```

---

## 8. ADMIN PANEL FLOW

### 8.1 Admin Home

```
Admin Dashboard shows counts:
  - Pending Registration Requests (badge)
  - Pending Surname Requests
  - Pending Village Requests
  - Total Members
  - Total Families
```

### 8.2 Registration Requests

```
List of pending family head registrations:
  - Name, Email, Village, Submitted date
  - [Approve] [Reject with note] buttons

On Approve:
  - app_users.status = 'active'
  - registration_requests.status = 'approved'
  - Send OneSignal push to user

On Reject:
  - Show dialog: enter rejection reason
  - registration_requests.status = 'rejected'
  - app_users.status = 'suspended' (or keep pending, your choice)
  - Send OneSignal push
```

### 8.3 All Members List

```
Full searchable, filterable list:
  Filters:
  - Family Position (dropdown)
  - Blood Group (dropdown)
  - Village (dropdown)
  - Surname (dropdown)
  - Gender (dropdown)
  - State / City / Country

  Search bar: search by name, mobile number, email

  Table columns (web):
    Name | Surname | Blood Group | Village | City | State | Country | Gender | Position

  Card view (mobile):
    Name card with key fields

  Click member card → Member Detail Screen
    → Shows full member profile
    → Shows their family (family head name, all family members list)
    → Family members shown as cards, click any → that member's detail
```

### 8.4 Surname Requests

```
List of pending surname requests:
  - Type: "New Surname" or "Correction for: {existing}"
  - Proposed EN + GU names
  - Submitted by (user name + email)

  For "Correction" requests:
    - Show dropdown to select which other member to reassign (if any)
    - [Approve]: update surnames table
    - [Reject]: mark rejected, notify user

  For "New" requests:
    - [Approve]: INSERT new surname record
    - [Reject]: mark rejected
```

### 8.5 Village Requests

```
Similar to surname requests:
  - Proposed village name (EN + GU), district
  - [Approve]: INSERT new village
  - [Reject]: mark rejected
```

---

## 9. LOCATION FEATURE

```dart
// Always visible in every screen
// LocationBadge widget (show in AppBar or top of screen)

class LocationBadge extends StatelessWidget {
  // Shows: 📍 City, State
  // On tap: opens device location settings or refreshes location
  // Uses geolocator package
  // Permission handled at app start
  // If permission denied: shows "Enable Location"
}
```

**Implementation:**

1. Request location permission on first app launch
2. Get current position via `Geolocator.getCurrentPosition()`
3. Reverse geocode via `geocoding` package → get city + state
4. Store in `LocationProvider`
5. Every screen's AppBar includes `LocationBadge` widget

---

## 10. LOCALIZATION SETUP

```
Supported: English (en), Gujarati (gu)
Toggle: Available in all screens (flag icon or "EN/GU" button)

lib/core/localization/l10n/app_en.arb:
{
  "appTitle": "Kutumb",
  "login": "Login",
  "continueWithGoogle": "Continue with Google",
  "familyHead": "Family Head",
  "familyHeadWife": "Family Head Wife",
  "son": "Son",
  "daughter": "Daughter",
  ...all strings
}

lib/core/localization/l10n/app_gu.arb:
{
  "appTitle": "કુટુંબ",
  "login": "લૉગિન",
  "continueWithGoogle": "Google સાથે ચાલુ રાખો",
  "familyHead": "કુટુંબ-પ્રધાન",
  ...
}
```

**Family Position labels in Gujarati:**

- family_head → કુટુંબ-પ્રધાન
- family_head_wife → પ્રધાન-પત્ની
- son → પુત્ર
- daughter → પુત્રી
- etc.

---

## 11. ONESIGNAL PUSH NOTIFICATIONS

```
Events that trigger notifications:
1. Admin approves registration → notify family head
2. Admin rejects registration → notify family head with reason
3. Surname request approved/rejected → notify requester
4. Village request approved/rejected → notify requester

Implementation:
- Initialize OneSignal in main.dart with ONESIGNAL_APP_ID from .env
- On login, get player ID and save to app_users.onesignal_player_id
- Use OneSignal REST API from Supabase Edge Function to send targeted push
  (to specific player IDs)
```

---

## 12. RESPONSIVE / WEB vs MOBILE UI

```
Use responsive_framework or LayoutBuilder:

Mobile (< 600px):
  - Bottom NavigationBar
  - Single column forms
  - Card-based lists

Tablet (600-900px):
  - Side NavigationRail
  - 2-column forms

Web (> 900px):
  - Persistent side drawer (NavigationDrawer)
  - Data tables instead of cards for admin lists
  - Max content width: 1200px centered
  - Multi-column forms (2-3 columns)
```

---

## 13. THEME CONFIGURATION

```dart
// app_colors.dart
class AppColors {
  static const primary = Color(0xFF1A5276);     // Deep blue (or your preference)
  static const primaryLight = Color(0xFF2980B9);
  static const accent = Color(0xFFE67E22);       // Warm orange accent
  static const background = Colors.white;
  static const surface = Color(0xFFF8F9FA);
  static const error = Color(0xFFE74C3C);
  static const success = Color(0xFF27AE60);
  static const warning = Color(0xFFF39C12);
}

// Two themes: Light (white base) + Dark
// Use ThemeData.from(colorScheme: ...) for Material 3
```

---

## 14. KEY PROVIDERS

```dart
// auth_provider.dart
class AuthProvider extends ChangeNotifier {
  AppUser? _currentUser;
  FamilyMember? _currentMember;
  bool _isAdmin = false;
  bool _isLoading = false;

  // Methods:
  Future<void> signInWithGoogle();
  Future<void> signOut();
  Future<void> checkAndRouteUser(); // After login: check status → route
}

// family_provider.dart
class FamilyProvider extends ChangeNotifier {
  Family? _family;
  List<FamilyMember> _members = [];

  Future<void> loadFamilyForHead(String userId);
  Future<void> addMember(FamilyMember member);
  Future<void> updateMember(FamilyMember member);
  Future<void> deleteMember(String memberId);
  Future<void> linkCouple(String member1Id, String member2Id);
  Future<void> unlinkCouple(String memberId);
}

// location_provider.dart
class LocationProvider extends ChangeNotifier {
  String _city = '';
  String _state = '';
  bool _permissionGranted = false;

  Future<void> initLocation();
  Future<void> refreshLocation();
}

// admin_provider.dart
class AdminProvider extends ChangeNotifier {
  List<RegistrationRequest> _pendingRegistrations = [];
  List<SurnameRequest> _pendingSurnameRequests = [];
  List<VillageRequest> _pendingVillageRequests = [];
  List<FamilyMember> _allMembers = [];

  // Filters
  String? _filterPosition;
  String? _filterVillage;
  String? _filterBloodGroup;
  String _searchQuery = '';

  Future<void> loadDashboardCounts();
  Future<void> approveRegistration(String requestId, String userId);
  Future<void> rejectRegistration(String requestId, String note);
  Future<void> approveSurnameRequest(String requestId);
  Future<void> searchMembers(String query);
}
```

---

## 15. ROUTING (GoRouter)

```dart
final router = GoRouter(
  redirect: (context, state) {
    final auth = context.read<AuthProvider>();
    if (!auth.isLoggedIn) return '/login';
    if (auth.isPending) return '/status';
    if (auth.isAdmin) return '/admin';
    return null;
  },
  routes: [
    GoRoute(path: '/login', builder: ...),
    GoRoute(path: '/status', builder: ...),
    GoRoute(path: '/onboarding', builder: ...),
    GoRoute(path: '/home', builder: ...),
    GoRoute(path: '/profile', builder: ...),
    GoRoute(path: '/family', builder: ...),
    GoRoute(path: '/family/add-member', builder: ...),
    GoRoute(path: '/family/member/:id', builder: ...),
    GoRoute(path: '/admin', builder: ...),
    GoRoute(path: '/admin/members', builder: ...),
    GoRoute(path: '/admin/requests/registration', builder: ...),
    GoRoute(path: '/admin/requests/surname', builder: ...),
    GoRoute(path: '/admin/requests/village', builder: ...),
  ],
);
```

---

## 16. SUPABASE EDGE FUNCTIONS (Optional — for notifications)

```
supabase/functions/
└── send-notification/
    └── index.ts

// Sends OneSignal push via REST API
// Called from Flutter with player_id + message
// Uses ONESIGNAL_APP_ID from Supabase secrets
```

---

## 17. IMPLEMENTATION PRIORITY ORDER

Build in this sequence:

1. **Project setup** — pubspec, .env, theme, localization files
2. **Supabase schema** — run SQL, set up storage bucket
3. **Core services** — SupabaseService, LocationService, NotificationService
4. **Models + Repositories** — data layer
5. **Providers** — state layer
6. **Auth flow** — Login screen + Google Sign In + routing
7. **Onboarding** — Family head form (Step 1 + Step 2)
8. **Status screen** — pending approval UI
9. **Home screen** — responsive layout
10. **Profile screen** — view + edit
11. **Family management** — list, add, edit, delete, partner linking
12. **Surname/Village request** — dialogs + request screens
13. **Admin panel** — all admin screens
14. **Location badge** — integrate into all screens
15. **Localization** — wire up all strings
16. **Push notifications** — OneSignal integration
17. **Web-specific polish** — responsive web layout, data tables
18. **Testing + bug fixes**

---

## 18. IMPORTANT BUSINESS RULES (Implement carefully)

1. **Email lock for family head:** `email` field in profile is display-only — never editable via UI.
2. **Email for members:** Editable, but family head sets it initially. This email is their login key.
3. **Couple ID logic:** When marital status changed to "Married" → generate UUID → assign to both members. When either changes to non-married → clear couple_id on BOTH records.
4. **Family head login → admin approval required.** Regular member login (via family head's assigned email) → NO admin approval, direct access.
5. **Admin users** are pre-created in DB with `is_admin = true`. No signup flow for admins.
6. **Surname dropdown:** Only `is_active = true` surnames show. Pending requests show as disabled options labeled "Pending: {name}".
7. **Village dropdown:** Same pattern as surname.
8. **Address for members:** Changes to member's address do NOT affect family's main address.
9. **Location icon** must appear in every screen's AppBar, always.
10. **One Signal** keys go in `.env` — never hardcode in Dart files.

---

## 19. .ENV.EXAMPLE (commit this to repo)

```env
# Supabase Configuration
SUPABASE_URL=
SUPABASE_ANON_KEY=

# Google OAuth
GOOGLE_WEB_CLIENT_ID=
GOOGLE_ANDROID_CLIENT_ID=

# OneSignal Push Notifications
# Get from: https://app.onesignal.com → Your App → Settings → Keys & IDs
ONESIGNAL_APP_ID=

# App Configuration
APP_ENV=development
```

---

_End of Specification_

explore this was my plan but i need to manage my cdode and afetr i crate all thing i saw manay thing was mission and not acoridng the plan but now cutton my flow was perfeclt but merrid fnncality to combine 2 cuperls and amany other funcality ws not managed eprfeclt can you explroe and rewrite my code form exisiton ones this was perefctl for till but nwo i need to add thia ll big chnages to my aplciaon plzz manage eproelry in my apalion
