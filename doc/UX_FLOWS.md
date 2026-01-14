# UX Flow Diagrams
## Family & Community Management Platform

---

## 1. Authentication & Onboarding Flow

```
┌─────────────────┐
│  Landing Page   │
│  (Not Logged)   │
└────────┬────────┘
         │
         ▼
┌─────────────────────┐
│  Click "Sign In"    │
│  with Google        │
└────────┬────────────┘
         │
         ▼
┌──────────────────────┐
│  Google OAuth Popup  │
│  Select Google Acct  │
└────────┬─────────────┘
         │
         ▼
┌───────────────────────┐
│  Supabase Auth Check  │
│  User Exists?         │
└─────┬─────────┬───────┘
      │ No      │ Yes
      ▼         ▼
┌────────┐  ┌──────────┐
│ Trigger│  │  Load    │
│ Checks │  │  User    │
│ Email  │  │  Data    │
└────┬───┘  └────┬─────┘
     │           │
     ▼           │
┌──────────────┐ │
│ Email in     │ │
│ family_      │ │
│ members?     │ │
└──┬──────┬────┘ │
   │ No   │ Yes  │
   │      │      │
   ▼      ▼      │
┌──────┐┌──────┐ │
│Create││Auto  │ │
│User  ││Approve│ │
│Pend- ││+ Link│ │
│ing   ││Family│ │
└──┬───┘└──┬───┘ │
   │       │     │
   └───┬───┴─────┘
       │
       ▼
┌──────────────┐
│ Check Status │
└──┬──────┬────┘
   │      │
Pending│Approved│Rejected
   │      │      │
   ▼      ▼      ▼
┌────┐┌─────┐┌────────┐
│Wait││Check││Blocked │
│For ││Needs││Screen  │
│App ││Form?││+ Logout│
│    │└──┬──┘└────────┘
└────┘   │
         ▼
    ┌────────────┐
    │Is Family   │
    │Member?     │
    └──┬────┬────┘
      No   Yes
       │    │
       ▼    ▼
   ┌────┐┌──────┐
   │Fam ││Direct│
   │Head││Dash- │
   │Form││board │
   └─┬──┘└──────┘
     │
Submit│
     │
     ▼
┌─────────┐
│Dashboard│
│(Home)   │
└─────────┘
```

---

## 2. Family Head Registration Flow

```
┌──────────────────────┐
│ Family Head Form     │
│ (First-Time Only)    │
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│ Page 1: Basic Info   │
│ - Email (readonly)   │
│ - First Name         │
│ - Surname            │
│ - Date of Birth      │
│ - Father Name        │
│ - Mother Name        │
│ - Mobile             │
│ - Address            │
└──────────┬───────────┘
           │
        Next ▼
┌──────────────────────┐
│ Page 2: Additional   │
│ - Blood Group        │
│ - Profession         │
│ - Education Level    │
│   └─► If "Degree"    │
│       Show: Degree   │
│       Name field     │
└──────────┬───────────┘
           │
        Next ▼
┌──────────────────────┐
│ Page 3: Marital      │
│ - Marital Status     │
│   └─► If "Married"   │
│       Show Partner:  │
│       - First Name   │
│       - Surname      │
│       - DOB          │
│       - Father Name  │
│       - Mother Name  │
│       - Mobile       │
│       - Blood Group  │
│       - Profession   │
│       - Education    │
│       - Degree Name  │
└──────────┬───────────┘
           │
        Next ▼
┌──────────────────────┐
│ Page 4: Profile Pic  │
│ - Upload Image       │
│ - Preview            │
│ - Skip (optional)    │
└──────────┬───────────┘
           │
      Submit ▼
┌──────────────────────┐
│ Validate All Fields  │
└──────┬───────────────┘
       │
   Valid?
   ┌───┴───┐
  Yes      No
   │        │
   ▼        ▼
┌──────┐ ┌──────────┐
│Upload│ │Show Error│
│Image │ │Messages  │
│(if   │ │Go Back   │
│any)  │ └──────────┘
└──┬───┘
   │
   ▼
┌──────────────────────┐
│ Insert into          │
│ families table       │
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│ Update users:        │
│ is_family_head=true  │
│ family_head_id=      │
│ user.id              │
└──────────┬───────────┘
           │
      Success▼
┌──────────────────────┐
│ Redirect to          │
│ Main Dashboard       │
└──────────────────────┘
```

---

## 3. Admin Approval Workflow

```
┌──────────────────────┐
│ New User Signs Up    │
│ via Google OAuth     │
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│ Trigger: Create User │
│ status = pending     │
│ role = user          │
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│ Trigger: Create      │
│ Approval Request     │
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│ User sees:           │
│ "Pending Approval"   │
│ Screen               │
└──────────────────────┘

        ADMIN SIDE
┌──────────────────────┐
│ Admin Opens          │
│ "Approval Queue"     │
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│ See List of Pending  │
│ Users with:          │
│ - Email              │
│ - Signup Date        │
│ - [Approve] Button   │
│ - [Reject] Button    │
└──────┬───────────────┘
       │
       ▼
  Admin Clicks
   ┌───┴───┐
Approve   Reject
   │        │
   ▼        ▼
┌──────┐ ┌──────┐
│Update│ │Update│
│status│ │status│
│=     │ │=     │
│appro-│ │rejec-│
│ved   │ │ted   │
└──┬───┘ └──┬───┘
   │        │
   ▼        ▼
┌────────┐┌──────┐
│Trigger:││User  │
│Add to  ││Sees  │
│Default ││Rejec-│
│Group   ││ted   │
└───┬────┘│Screen│
    │     └──────┘
    ▼
┌─────────────┐
│ User Sees:  │
│ - Family    │
│   Head Form │
│   OR        │
│ - Dashboard │
└─────────────┘
```

---

## 4. Family Member Management Flow

```
┌──────────────────────┐
│ Family Management    │
│ Screen               │
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│ List All Family      │
│ Members              │
│ [+ Add Member]       │
└──────┬───────────────┘
       │
  Click Add
       │
       ▼
┌──────────────────────┐
│ Add Family Member    │
│ Form:                │
│ - Gmail *            │
│ - First Name *       │
│ - Surname *          │
│ - Relationship *     │
│   (Dropdown)         │
│ - DOB (optional)     │
│ - Mobile (optional)  │
│ - Blood Group (opt)  │
│ - Profile Pic (opt)  │
└──────────┬───────────┘
           │
      Submit ▼
┌──────────────────────┐
│ Validate:            │
│ - Email format       │
│ - Email not used     │
│ - Required fields    │
└──────┬───────────────┘
       │
   Valid?
   ┌───┴───┐
  Yes      No
   │        │
   ▼        ▼
┌──────┐ ┌──────────┐
│Upload│ │Show Error│
│Image │ │Messages  │
│(if   │ └──────────┘
│any)  │
└──┬───┘
   │
   ▼
┌──────────────────────┐
│ Insert into          │
│ family_members:      │
│ - family_head_id =   │
│   current_user.id    │
│ - email (unique)     │
│ - other fields       │
└──────────┬───────────┘
           │
      Success▼
┌──────────────────────┐
│ Return to List       │
│ Show Success Message │
└──────────────────────┘

   MEMBER LOGIN FLOW
┌──────────────────────┐
│ Member Logs In       │
│ with Gmail           │
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│ Trigger Checks:      │
│ Email in             │
│ family_members?      │
└──────┬───────────────┘
       │
   Found?
   ┌───┴───┐
  Yes      No
   │        │
   ▼        ▼
┌──────┐ ┌────────┐
│Auto  │ │Regular │
│Appro-│ │New User│
│ve +  │ │Flow    │
│Link  │ │(Pending│
│user_ │ │Approval│
│id    │ └────────┘
└──┬───┘
   │
   ▼
┌──────────────────────┐
│ Set:                 │
│ - status='approved'  │
│ - family_head_id     │
│ - Link user_id to    │
│   family_member      │
└──────────┬───────────┘
           │
      Skip Form
           │
           ▼
┌──────────────────────┐
│ Direct Access to     │
│ Dashboard            │
│ (No approval needed) │
└──────────────────────┘
```

---

## 5. Group Chat Flow

```
┌──────────────────────┐
│ Dashboard            │
│ Click "Groups"       │
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│ Groups List Screen   │
│ - General (default)  │
│ - Private Group 1    │
│ - Private Group 2    │
│                      │
│ [+ Create Group]     │
│ (Admin only)         │
└──────┬───────────────┘
       │
  Click Group
       │
       ▼
┌──────────────────────┐
│ Group Chat Screen    │
│                      │
│ ┌────────────────┐   │
│ │ Message List   │   │
│ │ (Real-time)    │   │
│ │                │   │
│ │ [User Avatar]  │   │
│ │ Name: Message  │   │
│ │ [Image]        │   │
│ │ 2:30 PM        │   │
│ └────────────────┘   │
│                      │
│ ┌────────────────┐   │
│ │ [📎] [Type...] │   │
│ │          [Send]│   │
│ └────────────────┘   │
└──────────────────────┘

   SENDING MESSAGE
┌──────────────────────┐
│ User Types Text      │
│ OR                   │
│ Clicks 📎 for Image  │
└──────────┬───────────┘
           │
       Has Image?
       ┌───┴───┐
      Yes      No
       │        │
       ▼        ▼
   ┌──────┐ ┌──────┐
   │Upload│ │Direct│
   │Image │ │Insert│
   │to    │ └──┬───┘
   │Storage│    │
   └──┬───┘    │
      │        │
      └────┬───┘
           ▼
┌──────────────────────┐
│ Insert into messages:│
│ - group_id           │
│ - user_id            │
│ - content (if text)  │
│ - image_url (if img) │
└──────────┬───────────┘
           │
      Success▼
┌──────────────────────┐
│ Real-time Update     │
│ via Supabase         │
│ Subscription         │
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│ All Group Members    │
│ See Message Instantly│
└──────────────────────┘

   CREATE GROUP (Admin)
┌──────────────────────┐
│ Click [+ Create]     │
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│ Create Group Form:   │
│ - Group Name *       │
│ - Description        │
│ - Is Private?        │
│   ☐ checkbox         │
│ - Select Members     │
│   (if private)       │
└──────────┬───────────┘
           │
      Submit ▼
┌──────────────────────┐
│ Insert into groups   │
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│ Insert into          │
│ group_members        │
│ for each selected    │
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│ Return to Groups     │
│ List                 │
└──────────────────────┘
```

---

## 6. Advertisement Feed Flow

```
┌──────────────────────┐
│ Dashboard            │
│ Click "Ads"          │
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│ Advertisement Feed   │
│                      │
│ [+ Create Ad]        │
│                      │
│ ┌────────────────┐   │
│ │ [@User]        │   │
│ │ 2 hours ago    │   │
│ │ [Image]        │   │
│ │ Caption text...│   │
│ │ [🗑️] (if own)  │   │
│ └────────────────┘   │
│                      │
│ (Infinite scroll)    │
└──────────────────────┘

   CREATE ADVERTISEMENT
┌──────────────────────┐
│ Click [+ Create Ad]  │
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│ Create Ad Form:      │
│ - Select Image *     │
│   [Browse]           │
│ - Preview            │
│ - Caption (optional) │
│   [Textarea]         │
└──────────┬───────────┘
           │
      Submit ▼
┌──────────────────────┐
│ Validate:            │
│ - Image required     │
│ - Max size 10MB      │
└──────┬───────────────┘
       │
   Valid?
   ┌───┴───┐
  Yes      No
   │        │
   ▼        ▼
┌──────┐ ┌──────────┐
│Upload│ │Show Error│
│Image │ └──────────┘
│to    │
│Storage│
└──┬───┘
   │
   ▼
┌──────────────────────┐
│ Insert into          │
│ advertisements:      │
│ - user_id            │
│ - image_url          │
│ - caption            │
└──────────┬───────────┘
           │
      Success▼
┌──────────────────────┐
│ Real-time Update     │
│ Feed for All Users   │
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│ Return to Feed       │
│ Show Success Toast   │
└──────────────────────┘
```

---

## 7. Dynamic Form Builder Flow (Developer Only)

```
┌──────────────────────┐
│ Developer Dashboard  │
│ Click "Forms"        │
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│ Forms Management     │
│ - Active Forms       │
│ - Inactive Forms     │
│                      │
│ [+ Create New Form]  │
└──────┬───────────────┘
       │
  Click Create
       │
       ▼
┌──────────────────────┐
│ Form Builder         │
│                      │
│ - Form Title *       │
│ - Description        │
│                      │
│ Fields:              │
│ [+ Add Field]        │
└──────┬───────────────┘
       │
  Click Add Field
       │
       ▼
┌──────────────────────┐
│ Add Field Dialog:    │
│                      │
│ - Field Label *      │
│ - Field Type *       │
│   ○ Text             │
│   ○ Dropdown         │
│   ○ True/False       │
│   ○ File Upload      │
│ - Required?          │
│   ☐ checkbox         │
│                      │
│ If Dropdown:         │
│   - Add Options      │
│   - [+ Option]       │
│                      │
│ If File Upload:      │
│   - Allowed Type     │
│     ○ PDF Only       │
│     ○ Images Only    │
│     ○ Any File       │
└──────────┬───────────┘
           │
      Add ▼
┌──────────────────────┐
│ Field Added to List  │
│ (can reorder)        │
└──────────┬───────────┘
           │
   Repeat or Save
           │
      Save Form ▼
┌──────────────────────┐
│ Insert into forms    │
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│ Insert each field    │
│ into form_fields     │
│ with field_order     │
└──────────┬───────────┘
           │
      Success▼
┌──────────────────────┐
│ Form Now Available   │
│ to All Users         │
└──────────────────────┘
```

---

## 8. Form Submission Flow (User)

```
┌──────────────────────┐
│ Dashboard            │
│ Click "Forms"        │
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│ Available Forms      │
│ - Form 1             │
│ - Form 2             │
│                      │
│ (Shows "Submitted"   │
│  if already done)    │
└──────┬───────────────┘
       │
  Click Form
       │
       ▼
┌──────────────────────┐
│ Check: Already       │
│ Submitted?           │
└──────┬───────────────┘
       │
   Submitted?
   ┌───┴───┐
  Yes      No
   │        │
   ▼        ▼
┌──────┐ ┌──────────┐
│Show  │ │Show Form │
│"You  │ │Submission│
│alrea-│ │Screen    │
│dy    │ └────┬─────┘
│submi-│      │
│tted" │      ▼
└──────┘ ┌──────────────────┐
         │ Render Fields:   │
         │                  │
         │ Text → TextField │
         │ Dropdown → Menu  │
         │ Boolean → Switch │
         │ File → FilePicker│
         │                  │
         │ [Submit Button]  │
         └────────┬─────────┘
                  │
             Submit ▼
         ┌──────────────────┐
         │ Validate:        │
         │ - Required fields│
         │ - File types     │
         │ - File sizes     │
         └────┬─────────────┘
              │
          Valid?
          ┌───┴───┐
         Yes      No
          │        │
          ▼        ▼
      ┌──────┐ ┌──────────┐
      │Upload│ │Show Error│
      │Files │ │Messages  │
      │(if   │ └──────────┘
      │any)  │
      └──┬───┘
         │
         ▼
    ┌──────────────────┐
    │ Insert into      │
    │ form_responses   │
    └────┬─────────────┘
         │
         ▼
    ┌──────────────────┐
    │ Insert each      │
    │ field value into │
    │ form_response_   │
    │ values           │
    └────┬─────────────┘
         │
    Success▼
    ┌──────────────────┐
    │ Mark as Submitted│
    │ Show Success     │
    │ Return to List   │
    └──────────────────┘
```

---

## 9. Developer View Form Responses

```
┌──────────────────────┐
│ Developer Dashboard  │
│ Forms → Select Form  │
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│ Form Details         │
│ - Title              │
│ - Description        │
│ - Active/Inactive    │
│                      │
│ [View Responses]     │
│ [Edit Form]          │
│ [Delete Form]        │
└──────┬───────────────┘
       │
  Click View Responses
       │
       ▼
┌──────────────────────┐
│ Responses List       │
│                      │
│ User 1 - 2024-01-15  │
│ [View] [Download]    │
│                      │
│ User 2 - 2024-01-16  │
│ [View] [Download]    │
│                      │
│ [Export All CSV]     │
└──────┬───────────────┘
       │
  Click View
       │
       ▼
┌──────────────────────┐
│ Response Details     │
│                      │
│ Submitted by: John   │
│ Date: 2024-01-15     │
│                      │
│ Field 1: Value 1     │
│ Field 2: Value 2     │
│ Uploaded File:       │
│ [📄 Download]        │
│                      │
│ [🗑️ Delete Response] │
└──────────────────────┘
```

---

## 10. Role-Based Navigation

```
                    ALL ROLES
┌──────────────────────────────────────┐
│           Main Dashboard             │
│  ┌────────────────────────────────┐  │
│  │  - Home                        │  │
│  │  - Groups                      │  │
│  │  - Advertisements              │  │
│  │  - Forms (submit only)         │  │
│  │  - Family Management           │  │
│  │  - Profile                     │  │
│  └────────────────────────────────┘  │
└──────────────────────────────────────┘

              ADMIN + HEAD ADMIN + DEVELOPER
┌──────────────────────────────────────┐
│         Dashboard + Admin Menu       │
│  ┌────────────────────────────────┐  │
│  │  All User Features +           │  │
│  │  - Approval Queue              │  │
│  │  - Create Groups               │  │
│  │  - Manage Groups               │  │
│  └────────────────────────────────┘  │
└──────────────────────────────────────┘

                   DEVELOPER ONLY
┌──────────────────────────────────────┐
│      Dashboard + Developer Tools     │
│  ┌────────────────────────────────┐  │
│  │  All Features +                │  │
│  │  - Form Builder                │  │
│  │  - View All Form Responses     │  │
│  │  - User Management             │  │
│  │  - System Settings             │  │
│  └────────────────────────────────┘  │
└──────────────────────────────────────┘
```

---

## 11. Error Handling Flow

```
           ANY USER ACTION
┌──────────────────────────────┐
│  User Triggers Action        │
│  (Submit form, upload, etc)  │
└──────────┬───────────────────┘
           │
           ▼
      Try Operation
           │
   ┌───────┴───────┐
Success          Error
   │               │
   ▼               ▼
┌──────┐    ┌─────────────┐
│Show  │    │ Catch Error │
│Succs │    └──────┬──────┘
│Toast │           │
└──────┘     Error Type?
        ┌─────┬────┴─────┬──────┐
     Network Auth  Validation  Other
        │     │         │        │
        ▼     ▼         ▼        ▼
    ┌─────┬─────┬─────────┬──────────┐
    │Retry│Force│Show     │Log Error │
    │Queue│Logout│Field   │Show      │
    │     │     │Errors   │Generic   │
    └─────┴─────┴─────────┴──────────┘
```

---

These UX flows cover all major user journeys in the application. Use them as reference when implementing screens and navigation logic.
