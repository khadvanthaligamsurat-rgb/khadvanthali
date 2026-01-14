# Flutter Project Structure

```
lib/
├── main.dart                          # App entry point
├── app.dart                           # Root app widget
│
├── config/                            # Configuration
│   ├── supabase_config.dart          # Supabase client setup
│   ├── app_constants.dart            # App-wide constants
│   └── theme.dart                    # App theme configuration
│
├── models/                            # Data models
│   ├── user_model.dart               # User entity
│   ├── family_model.dart             # Family head data
│   ├── family_member_model.dart      # Family member data
│   ├── approval_request_model.dart   # Approval request
│   ├── group_model.dart              # Group entity
│   ├── group_member_model.dart       # Group membership
│   ├── message_model.dart            # Chat message
│   ├── advertisement_model.dart      # Advertisement post
│   ├── form_model.dart               # Dynamic form
│   ├── form_field_model.dart         # Form field definition
│   ├── form_response_model.dart      # Form submission
│   └── enums.dart                    # All enums
│
├── providers/                         # State management
│   ├── auth_provider.dart            # Authentication state
│   ├── user_provider.dart            # User data & role
│   ├── family_provider.dart          # Family management
│   ├── approval_provider.dart        # Approval workflow
│   ├── group_provider.dart           # Groups management
│   ├── chat_provider.dart            # Real-time chat
│   ├── advertisement_provider.dart   # Advertisement feed
│   ├── form_provider.dart            # Dynamic forms
│   └── file_upload_provider.dart     # File uploads
│
├── services/                          # Business logic layer
│   ├── auth_service.dart             # Authentication service
│   ├── user_service.dart             # User CRUD
│   ├── family_service.dart           # Family CRUD
│   ├── approval_service.dart         # Approval workflow
│   ├── group_service.dart            # Group CRUD
│   ├── message_service.dart          # Message CRUD + Realtime
│   ├── advertisement_service.dart    # Advertisement CRUD
│   ├── form_service.dart             # Form builder + responses
│   └── storage_service.dart          # Supabase Storage uploads
│
├── screens/                           # UI Screens
│   ├── auth/
│   │   ├── login_screen.dart         # Google Sign-In
│   │   ├── pending_approval_screen.dart # Waiting approval
│   │   └── rejected_screen.dart      # Account rejected
│   │
│   ├── family/
│   │   ├── family_head_form_screen.dart # One-time registration
│   │   ├── family_management_screen.dart # Family members list
│   │   └── add_family_member_screen.dart # Add member form
│   │
│   ├── dashboard/
│   │   ├── main_dashboard_screen.dart # Home dashboard
│   │   └── profile_screen.dart       # User profile
│   │
│   ├── groups/
│   │   ├── groups_list_screen.dart   # All groups
│   │   ├── create_group_screen.dart  # Admin: create group
│   │   └── group_chat_screen.dart    # Chat interface
│   │
│   ├── advertisements/
│   │   ├── advertisement_feed_screen.dart # Instagram-style feed
│   │   └── create_advertisement_screen.dart # Post ad
│   │
│   ├── forms/
│   │   ├── forms_list_screen.dart    # Available forms
│   │   ├── form_builder_screen.dart  # Developer: build form
│   │   ├── form_submission_screen.dart # User: submit form
│   │   └── form_responses_screen.dart # Developer: view responses
│   │
│   └── admin/
│       └── approval_queue_screen.dart # Admin: approve users
│
├── widgets/                           # Reusable widgets
│   ├── common/
│   │   ├── app_button.dart           # Custom button
│   │   ├── app_text_field.dart       # Custom input field
│   │   ├── loading_overlay.dart      # Loading indicator
│   │   ├── error_message.dart        # Error display
│   │   ├── empty_state.dart          # Empty list placeholder
│   │   └── profile_avatar.dart       # User avatar widget
│   │
│   ├── chat/
│   │   ├── message_bubble.dart       # Chat message widget
│   │   ├── message_input.dart        # Chat input field
│   │   └── group_header.dart         # Group info header
│   │
│   ├── advertisement/
│   │   └── advertisement_card.dart   # Ad feed card
│   │
│   ├── form/
│   │   ├── form_field_builder.dart   # Dynamic field renderer
│   │   └── form_field_editor.dart    # Developer: field editor
│   │
│   └── family/
│       └── family_member_card.dart   # Family member list item
│
├── utils/                             # Utility functions
│   ├── validators.dart               # Input validation
│   ├── date_formatter.dart           # Date/time formatting
│   ├── relationship_options.dart     # Indian relations dropdown
│   ├── role_helper.dart              # Role hierarchy checks
│   └── error_handler.dart            # Error handling
│
└── routes/                            # Navigation
    ├── app_router.dart               # Route configuration
    └── route_guard.dart              # Auth & role-based routing
```

## Key Design Principles

### 1. Separation of Concerns
- **Models:** Pure data classes
- **Services:** Business logic + API calls
- **Providers:** State management
- **Screens:** UI composition
- **Widgets:** Reusable UI components

### 2. Provider Architecture
```dart
ChangeNotifierProvider<AuthProvider>
    ↓
UserProvider (depends on AuthProvider)
    ↓
FamilyProvider, GroupProvider, etc. (depend on UserProvider)
```

### 3. Service Layer Pattern
```dart
Screen → Provider → Service → Supabase
```

### 4. Role-Based Access Control
- Enforced at Provider level
- UI adapts based on role
- Backend validates with RLS

### 5. Error Handling
- Try-catch in services
- Provider exposes error state
- UI displays user-friendly messages

## File Naming Conventions
- **Models:** `entity_model.dart`
- **Providers:** `entity_provider.dart`
- **Services:** `entity_service.dart`
- **Screens:** `screen_name_screen.dart`
- **Widgets:** `widget_name.dart`

## Import Order
1. Dart/Flutter core
2. External packages
3. Local imports (models → providers → services → widgets)
