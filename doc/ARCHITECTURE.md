# Family & Community Management Platform - System Architecture

## Overview
Production-ready web application built with Flutter Web + Supabase for family and community management with role-based access control, approval workflows, and dynamic features.

---

## Technology Stack

### Frontend
- **Framework:** Flutter Web
- **State Management:** Provider (strict - no setState for business logic)
- **UI/UX:** Material Design 3, responsive layouts
- **Image Handling:** cached_network_image, image_picker

### Backend
- **Database:** Supabase PostgreSQL
- **Authentication:** Supabase Auth (Google OAuth)
- **Storage:** Supabase Storage (buckets for images, documents)
- **Real-time:** Supabase Realtime subscriptions
- **Security:** Row Level Security (RLS) policies

---

## Role Hierarchy

```
Developer (Super Admin)
    ↓
Head Admin
    ↓
Admin
    ↓
User
```

### Role Permissions Matrix

| Feature | Developer | Head Admin | Admin | User |
|---------|-----------|------------|-------|------|
| Approve Users | ✓ | ✓ | ✓ | ✗ |
| Create Groups | ✓ | ✓ | ✓ | ✗ |
| Create Forms | ✓ | ✗ | ✗ | ✗ |
| Post Ads | ✓ | ✓ | ✓ | ✓ |
| Family Management | ✓ | ✓ | ✓ | ✓ |
| Chat | ✓ | ✓ | ✓ | ✓ |

---

## Authentication Flow

```
Google Sign-In
    ↓
User Exists? → Yes → Status Check
    ↓ No              ↓
Create User    Approved? → Yes → Load App
    ↓                ↓ No
Set Pending    Show Pending Screen
    ↓
Send Approval Request
    ↓
Wait for Admin Approval
```

---

## Family System Architecture

### Family Head Registration (First-Time Only)
```
New Approved User
    ↓
Check: is_family_head = null?
    ↓ Yes
Show Family Head Form
    ↓
Submit Form
    ↓
Create Family Record
Set is_family_head = true
Set family_head_id = user.id
```

### Family Member Flow
```
Family Head → Add Member
    ↓
Input: Gmail + Name + Relation
    ↓
Create family_member record
Link to family_head_id
    ↓
Member can now login
No form required
Direct app access
```

---

## Database Schema

### Core Tables
1. **users** - User accounts, roles, status
2. **families** - Family head registration data
3. **family_members** - All family members linked to head
4. **approval_requests** - Pending user approvals
5. **groups** - Chat groups
6. **group_members** - Group membership
7. **messages** - Chat messages
8. **advertisements** - Announcement feed
9. **forms** - Dynamic form definitions
10. **form_fields** - Form field configurations
11. **form_responses** - User form submissions
12. **form_files** - Uploaded files from forms

### Supabase Storage Buckets
- `profile-images` - User profile photos
- `chat-images` - Images in group chats
- `advertisements` - Ad/announcement images
- `form-uploads` - Files from dynamic forms

---

## State Management Architecture (Provider)

### Providers Structure
```
providers/
├── auth_provider.dart         # Authentication state
├── user_provider.dart         # Current user + role
├── family_provider.dart       # Family data management
├── approval_provider.dart     # Approval requests
├── group_provider.dart        # Groups + memberships
├── chat_provider.dart         # Messages + real-time
├── advertisement_provider.dart # Ad feed
├── form_provider.dart         # Dynamic forms
└── file_upload_provider.dart  # File upload state
```

### Provider Responsibilities
- **AuthProvider:** Login/logout, session management
- **UserProvider:** User data, role enforcement
- **FamilyProvider:** Family head form, member CRUD
- **ApprovalProvider:** Admin approval queue
- **GroupProvider:** Group creation, member management
- **ChatProvider:** Real-time messaging
- **AdvertisementProvider:** Feed CRUD
- **FormProvider:** Form builder, responses
- **FileUploadProvider:** Progress tracking, uploads

---

## Module Breakdown

### 1. Authentication Module
- Google OAuth integration
- Supabase Auth setup
- Status-based routing (pending/approved/rejected)
- Session persistence

### 2. Approval Module
- Approval request creation on signup
- Admin dashboard for approvals
- Email notifications (optional)
- Status update triggers

### 3. Family Module
- Family head one-time registration form
- Education conditional logic
- Marital status conditional logic
- Family member CRUD
- Indian relations dropdown
- Profile image upload

### 4. Group & Chat Module
- Default "General" group (auto-join)
- Private group creation (admins only)
- Real-time message subscriptions
- Image upload in chat
- User profile display
- Timestamp formatting

### 5. Advertisement Module
- Instagram-style feed
- Image + caption posts
- User attribution
- Chronological sorting
- Image lazy loading

### 6. Dynamic Form Builder
- Developer-only access
- Field types: text, dropdown, boolean, file
- File type specification (PDF, Image, Any)
- Form submission storage
- Response viewing dashboard
- File download functionality
- No edit after submission

---

## Security Implementation

### RLS Policies
All tables have Row Level Security enabled with:
- **SELECT:** Role-based visibility
- **INSERT:** Permission checks
- **UPDATE:** Ownership + role validation
- **DELETE:** Admin/Developer only

### Storage Security
- Bucket policies restrict access
- File naming with UUIDs
- Content-type validation
- Size limits enforced

### Input Validation
- Email format validation
- Phone number validation
- File type/size checks
- SQL injection prevention (parameterized queries)
- XSS prevention (sanitized inputs)

---

## UI/UX Flow

### Navigation Structure
```
Main App
├── Pending Screen (unapproved users)
├── Family Head Form (first-time approved)
└── Dashboard (approved users)
    ├── Home
    ├── Groups
    ├── Advertisements
    ├── Forms (if developer)
    ├── Approvals (if admin+)
    ├── Family Management
    └── Profile
```

### Responsive Design
- Mobile-first approach
- Tablet breakpoints
- Desktop layouts
- Drawer navigation (mobile)
- Rail navigation (desktop)

---

## Real-time Features

### Supabase Realtime Subscriptions
1. **Messages:** Live chat updates
2. **Advertisements:** New post notifications
3. **Approval Requests:** Admin queue updates
4. **Form Responses:** Developer dashboard updates

---

## File Upload Strategy

### Upload Flow
```
User Selects File
    ↓
Validate (type, size)
    ↓
Generate unique filename (UUID)
    ↓
Upload to Supabase Storage
    ↓
Get public URL
    ↓
Save URL to database
    ↓
Update UI
```

### Supported Formats
- **Images:** JPG, PNG, WEBP
- **Documents:** PDF
- **Max Size:** 10MB (configurable)

---

## Error Handling

### Error Strategy
1. **Network Errors:** Retry mechanism + offline queue
2. **Validation Errors:** User-friendly messages
3. **Auth Errors:** Auto-logout + re-login prompt
4. **Storage Errors:** Graceful fallbacks
5. **Database Errors:** Transaction rollbacks

---

## Performance Optimization

### Frontend
- Lazy loading images
- Pagination for feeds
- Debounced search inputs
- Cached network images
- Code splitting (web)

### Backend
- Indexed database columns
- Efficient RLS policies
- Connection pooling
- Query optimization
- CDN for static assets

---

## Testing Strategy

### Unit Tests
- Provider logic
- Service methods
- Model serialization
- Validation functions

### Integration Tests
- Auth flows
- CRUD operations
- File uploads
- Real-time subscriptions

### E2E Tests
- User registration
- Family head form
- Group chat
- Form submissions

---

## Deployment Checklist

### Pre-Production
- [ ] All RLS policies tested
- [ ] Environment variables configured
- [ ] Storage buckets created
- [ ] Database indexes applied
- [ ] Error logging setup
- [ ] Analytics integrated
- [ ] Performance tested
- [ ] Security audit completed

### Production
- [ ] HTTPS enabled
- [ ] CDN configured
- [ ] Backup strategy implemented
- [ ] Monitoring dashboard active
- [ ] Documentation complete
- [ ] Admin accounts created
- [ ] Support system ready

---

## Scalability Considerations

### Database
- Partition large tables (messages, ads)
- Archive old data
- Read replicas for reporting
- Connection pooling

### Application
- Horizontal scaling (web servers)
- Cache layer (Redis)
- Message queue (background jobs)
- CDN for assets

---

## Future Enhancements

1. **Push Notifications:** Firebase Cloud Messaging
2. **Video Chat:** WebRTC integration
3. **Calendar Events:** Family event management
4. **Document Library:** Shared family documents
5. **Polls:** Group decision making
6. **Analytics Dashboard:** Usage insights
7. **Multi-language:** i18n support
8. **Dark Mode:** Theme switching

---

## Support & Maintenance

### Monitoring
- Supabase dashboard metrics
- Error tracking (Sentry)
- User analytics
- Performance monitoring

### Backup
- Daily database backups
- Storage file backups
- Configuration backups
- Disaster recovery plan

---

## License
Proprietary - All rights reserved
