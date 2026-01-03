# Family & Community Management Platform

> **Enterprise-grade web application built with Flutter Web and Supabase**

A complete, production-ready family and community management system featuring role-based access control, approval workflows, real-time chat, dynamic forms, and comprehensive family management.

---

## 📋 Table of Contents

- [Features](#-features)
- [Technology Stack](#-technology-stack)
- [System Architecture](#-system-architecture)
- [Quick Start](#-quick-start)
- [Documentation](#-documentation)
- [Project Structure](#-project-structure)
- [Key Modules](#-key-modules)
- [Security](#-security)
- [Deployment](#-deployment)
- [Contributing](#-contributing)
- [License](#-license)

---

## ✨ Features

### Core Functionality

#### 1️⃣ **Role-Based Access Control**
- **4-Tier Hierarchy:** Developer → Head Admin → Admin → User
- Strict permission enforcement at UI, Provider, and Database (RLS) levels
- Role-specific dashboards and feature access

#### 2️⃣ **Authentication & Approval Workflow**
- Google OAuth integration via Supabase Auth
- Admin approval required for new users
- Status-based routing (Pending → Approved → Dashboard)
- Email-restricted login for family members

#### 3️⃣ **Family Management System**
- **One-time Family Head Registration** (comprehensive profile form)
- Conditional fields (education degree, partner details)
- Add family members with email-based login
- Indian relationship dropdown
- Profile image uploads

#### 4️⃣ **Group Chat System**
- Default "General" group (auto-join for all approved users)
- Private groups (admin-created, invite-only)
- Real-time messaging via Supabase Realtime
- Text and image messages
- User profile attribution

#### 5️⃣ **Advertisement Feed**
- Instagram-style announcement feed
- Image + caption posts
- User attribution with profile pictures
- Chronological display

#### 6️⃣ **Dynamic Form Builder** (Developer-Only)
- Create forms in-app with:
  - Text fields
  - Dropdowns (custom options)
  - True/False toggles
  - File uploads (PDF, Images, Any)
- Users submit once (no editing)
- Developer dashboard to view all responses
- File download functionality

---

## 🛠 Technology Stack

### Frontend
- **Framework:** Flutter Web (Dart)
- **State Management:** Provider (strict - no setState for business logic)
- **UI:** Material Design 3

### Backend
- **Database:** Supabase PostgreSQL
- **Authentication:** Supabase Auth (Google OAuth)
- **Storage:** Supabase Storage (4 buckets)
- **Real-time:** Supabase Realtime subscriptions
- **Security:** Row Level Security (RLS) policies

### Key Packages
```yaml
provider: ^6.1.2              # State management
supabase_flutter: ^2.9.0      # Backend SDK
google_sign_in: ^6.2.2        # Google OAuth
cached_network_image: ^3.4.1  # Image caching
image_picker: ^1.1.2          # Image selection
file_picker: ^8.1.6           # File selection
intl: ^0.19.0                 # Date formatting
uuid: ^4.5.1                  # Unique IDs
email_validator: ^3.0.0       # Email validation
```

---

## 🏗 System Architecture

```
┌─────────────────────────────────────────────────────┐
│                 Flutter Web App                      │
│  ┌──────────────────────────────────────────────┐   │
│  │            Screens (UI Layer)                │   │
│  └────────────────┬─────────────────────────────┘   │
│                   │                                  │
│  ┌────────────────▼─────────────────────────────┐   │
│  │        Providers (State Management)          │   │
│  └────────────────┬─────────────────────────────┘   │
│                   │                                  │
│  ┌────────────────▼─────────────────────────────┐   │
│  │        Services (Business Logic)             │   │
│  └────────────────┬─────────────────────────────┘   │
│                   │                                  │
└───────────────────┼──────────────────────────────────┘
                    │
         ┌──────────▼──────────┐
         │  Supabase Backend   │
         │  ┌──────────────┐   │
         │  │ PostgreSQL   │   │ RLS Policies
         │  ├──────────────┤   │ Triggers
         │  │ Auth (OAuth) │   │ Functions
         │  ├──────────────┤   │
         │  │ Storage      │   │ 4 Buckets
         │  ├──────────────┤   │
         │  │ Realtime     │   │ Subscriptions
         │  └──────────────┘   │
         └─────────────────────┘
```

### Data Flow
```
User Action → Screen → Provider → Service → Supabase → RLS Check → Response
```

---

## 🚀 Quick Start

### Prerequisites
- Flutter SDK (≥3.10.1)
- Dart SDK
- Node.js (for web server, optional)
- Supabase account
- Google Cloud Console account (for OAuth)

### 1. Clone Repository
```bash
git clone <your-repo-url>
cd gam
```

### 2. Install Dependencies
```bash
flutter pub get
```

### 3. Supabase Setup

#### Create Project
1. Go to [supabase.com](https://supabase.com)
2. Create new project
3. Note: **Project URL** and **Anon Key**

#### Run Database Schema
1. Open Supabase SQL Editor
2. Copy/paste contents from `supabase/schema.sql`
3. Execute

#### Apply RLS Policies
1. Copy/paste contents from `supabase/rls_policies.sql`
2. Execute

#### Create Storage Buckets
Create these 4 buckets in Supabase Storage:
- `profile-images` (public)
- `chat-images` (public)
- `advertisements` (public)
- `form-uploads` (private)

See [IMPLEMENTATION_GUIDE.md](IMPLEMENTATION_GUIDE.md) for detailed storage policies.

#### Enable Google OAuth
1. Go to Authentication → Providers → Google
2. Add Client ID and Secret from Google Cloud Console
3. Add authorized redirect: `https://YOUR_PROJECT.supabase.co/auth/v1/callback`

### 4. Configure Application

Update `lib/config/app_constants.dart`:
```dart
static const String supabaseUrl = 'YOUR_SUPABASE_URL';
static const String supabaseAnonKey = 'YOUR_ANON_KEY';
static const String googleClientId = 'YOUR_GOOGLE_CLIENT_ID';
```

### 5. Run Application

```bash
flutter run -d chrome
```

Or for production build:
```bash
flutter build web --release
```

### 6. Create First Admin

After first Google sign-in, run in Supabase SQL Editor:
```sql
-- Approve and promote to developer
UPDATE users
SET role = 'developer', status = 'approved'
WHERE email = 'your-email@gmail.com';

-- Create default General group
INSERT INTO groups (name, description, is_default, is_private, created_by)
VALUES (
  'General',
  'Default community group',
  TRUE,
  FALSE,
  (SELECT id FROM users WHERE email = 'your-email@gmail.com')
);
```

---

## 📚 Documentation

| Document | Description |
|----------|-------------|
| [ARCHITECTURE.md](ARCHITECTURE.md) | Complete system architecture, design patterns, and technical overview |
| [IMPLEMENTATION_GUIDE.md](IMPLEMENTATION_GUIDE.md) | Step-by-step implementation instructions with code samples |
| [UX_FLOWS.md](UX_FLOWS.md) | User experience flow diagrams for all features |
| [PRODUCTION_CHECKLIST.md](PRODUCTION_CHECKLIST.md) | Comprehensive pre-launch checklist |
| [PROJECT_STRUCTURE.md](PROJECT_STRUCTURE.md) | Folder structure and file organization |
| `supabase/schema.sql` | Complete database schema with triggers |
| `supabase/rls_policies.sql` | Row Level Security policies for all tables |

---

## 📁 Project Structure

```
lib/
├── main.dart                 # App entry point
├── app.dart                  # Root widget with AuthGate
├── config/                   # Configuration files
│   ├── supabase_config.dart  # Supabase client setup
│   ├── app_constants.dart    # App-wide constants
│   └── theme.dart            # App theme
├── models/                   # Data models
│   ├── enums.dart            # All enums (Role, Status, etc.)
│   ├── user_model.dart
│   ├── family_model.dart
│   ├── message_model.dart
│   └── ...
├── providers/                # State management
│   ├── auth_provider.dart
│   ├── user_provider.dart
│   ├── family_provider.dart
│   └── ...
├── services/                 # Business logic
│   ├── auth_service.dart
│   ├── storage_service.dart
│   ├── family_service.dart
│   └── ...
├── screens/                  # UI screens
│   ├── auth/
│   ├── family/
│   ├── dashboard/
│   ├── groups/
│   ├── advertisements/
│   ├── forms/
│   └── admin/
├── widgets/                  # Reusable components
│   ├── common/
│   ├── chat/
│   ├── advertisement/
│   └── form/
└── utils/                    # Utility functions
    ├── validators.dart
    ├── date_formatter.dart
    └── role_helper.dart
```

---

## 🔑 Key Modules

### 1. Authentication Module
- **Google Sign-In:** Seamless OAuth flow
- **Auto-user Creation:** First login creates pending user
- **Session Management:** Persistent sessions
- **Route Guards:** Status-based navigation

### 2. Family Head Registration
- **One-time Form:** Shows only for new approved users
- **Conditional Logic:**
  - Education = "Degree" → Show degree name field
  - Marital Status = "Married" → Show partner details
- **Validation:** Comprehensive client-side validation
- **Image Upload:** Profile photo to Supabase Storage

### 3. Family Members System
- **Email-based Login:** Members log in with their Gmail
- **No Registration Form:** Direct access after login
- **Family Tree Linking:** All members linked to family head
- **Relationship Dropdown:** Indian family relationships

### 4. Real-time Chat
- **Supabase Realtime:** Instant message delivery
- **Group-based:** Messages organized by groups
- **Rich Content:** Text + images
- **User Attribution:** Sender name + avatar

### 5. Dynamic Forms
- **Developer Tool:** Build forms without code
- **Field Types:** Text, Dropdown, Boolean, File
- **Conditional Options:** Dropdown items, file type restrictions
- **One Submission:** Users can't edit after submit
- **Response Management:** Developer dashboard to view/download

---

## 🔒 Security

### Row Level Security (RLS)
All database tables enforce RLS policies:
- **Users can view:** Own data + approved users
- **Family data:** Only family head and members
- **Groups:** Only members can view/post
- **Forms:** Developers manage, users submit
- **Admins:** Elevated permissions for approvals

### Storage Security
- **Bucket Policies:** Restrict access by ownership
- **File Validation:** Type and size checks
- **Unique Filenames:** UUID-based naming
- **Private Uploads:** Form files accessible only to submitter + developer

### Input Validation
- Email format validation
- File type restrictions
- Size limits (10MB)
- SQL injection prevention (Supabase parameterized queries)
- XSS prevention (sanitized inputs)

---

## 🚢 Deployment

### Build for Production
```bash
flutter build web --release
```

### Deploy Options

#### Option 1: Firebase Hosting
```bash
firebase init
firebase deploy
```

#### Option 2: Vercel
```bash
vercel
```

#### Option 3: Netlify
```bash
netlify deploy --prod
```

### Post-Deployment
1. Update Google OAuth authorized domains
2. Configure custom domain
3. Enable HTTPS
4. Test all features in production
5. Monitor error logs

See [PRODUCTION_CHECKLIST.md](PRODUCTION_CHECKLIST.md) for complete deployment guide.

---

## 🎯 Roadmap

### Phase 1 (Current)
- ✅ Core authentication
- ✅ Family management
- ✅ Group chat
- ✅ Advertisement feed
- ✅ Dynamic forms
- ✅ Admin approvals

### Phase 2 (Future)
- [ ] Push notifications (Firebase Cloud Messaging)
- [ ] Video chat (WebRTC)
- [ ] Calendar events
- [ ] Document library
- [ ] Polls and voting
- [ ] Analytics dashboard
- [ ] Multi-language support
- [ ] Dark mode

### Phase 3 (Advanced)
- [ ] Mobile apps (iOS/Android)
- [ ] Advanced search
- [ ] Data export (CSV/PDF)
- [ ] Audit logs
- [ ] Payment integration
- [ ] Custom workflows

---

## 🧪 Testing

### Manual Testing
Follow test scenarios in [PRODUCTION_CHECKLIST.md](PRODUCTION_CHECKLIST.md).

### Automated Testing (Recommended)
```bash
# Unit tests
flutter test

# Integration tests (if implemented)
flutter test integration_test
```

---

## 🤝 Contributing

1. Fork the repository
2. Create feature branch (`git checkout -b feature/amazing-feature`)
3. Commit changes (`git commit -m 'Add amazing feature'`)
4. Push to branch (`git push origin feature/amazing-feature`)
5. Open Pull Request

### Code Standards
- Follow Dart style guide
- Use Provider for state management (no setState)
- Document complex logic
- Write meaningful commit messages

---

## 📄 License

Proprietary - All rights reserved.

---

## 🆘 Support

### Documentation
- [Supabase Docs](https://supabase.com/docs)
- [Flutter Docs](https://flutter.dev/docs)
- [Provider Package](https://pub.dev/packages/provider)

### Issues
Report bugs and request features in the GitHub Issues section.

### Contact
- **Project Lead:** [Your Name]
- **Email:** [your-email@example.com]

---

## 🙏 Acknowledgments

- **Flutter Team** for the amazing framework
- **Supabase** for the incredible backend-as-a-service
- **Material Design** for UI/UX patterns
- **Google** for OAuth and authentication

---

## 📊 Project Stats

- **Database Tables:** 12
- **Storage Buckets:** 4
- **RLS Policies:** 50+
- **Providers:** 9
- **Services:** 8
- **Screens:** 15+
- **Reusable Widgets:** 20+

---

**Built with ❤️ using Flutter and Supabase**

Last Updated: January 2025
