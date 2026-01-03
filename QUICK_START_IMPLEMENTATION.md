# Quick Start Implementation Guide
## Get Your App Running in Hours, Not Weeks

This guide provides the **fastest path** to a working application by implementing features in priority order.

---

## Phase 1: Minimum Viable Product (MVP) - 2-3 Days

### Step 1: Copy Core Files (30 minutes)

I've created these files for you. Now copy the remaining models:

**Create these model files in `lib/models/`:**

```bash
# Already created:
✅ enums.dart
✅ user_model.dart
✅ family_model.dart

# Create these next (copy from IMPLEMENTATION_GUIDE.md):
- family_member_model.dart
- group_model.dart
- message_model.dart
- advertisement_model.dart
- form_model.dart
- form_field_model.dart
- approval_request_model.dart
```

### Step 2: Implement Core Services (2 hours)

**Priority Order:**

1. **auth_service.dart** (✅ Code provided in IMPLEMENTATION_GUIDE.md)
2. **storage_service.dart** (✅ Code provided in IMPLEMENTATION_GUIDE.md)
3. **user_service.dart**
4. **family_service.dart**

Copy the full code from IMPLEMENTATION_GUIDE.md Part 5 and Part 6.

### Step 3: Implement Core Providers (2 hours)

**Priority Order:**

1. **auth_provider.dart** (✅ Full code in IMPLEMENTATION_GUIDE.md Part 7)
2. **user_provider.dart**
3. **family_provider.dart**

### Step 4: Build MVP Screens (4-6 hours)

**Minimum screens needed:**

1. **login_screen.dart** (✅ Sample in IMPLEMENTATION_GUIDE.md)
2. **pending_approval_screen.dart** (✅ Sample in IMPLEMENTATION_GUIDE.md)
3. **rejected_screen.dart** (✅ Sample in IMPLEMENTATION_GUIDE.md)
4. **family_head_form_screen.dart** (BUILD THIS - see template below)
5. **main_dashboard_screen.dart** (Simple placeholder)

### Step 5: Wire It All Together (1 hour)

**Create these entry points:**

1. **lib/main.dart** (✅ Code in IMPLEMENTATION_GUIDE.md Part 8)
2. **lib/app.dart** (✅ Code in IMPLEMENTATION_GUIDE.md Part 8)

---

## MVP Feature Checklist

After Phase 1, you'll have:

- [x] Google Sign-In working
- [x] User creation with pending status
- [x] Admin can approve (via SQL for now)
- [x] Family head form shows once
- [x] Basic dashboard placeholder

---

## Phase 2: Essential Features - 3-4 Days

### Add These Screens

1. **Admin approval queue** (3 hours)
2. **Family member management** (4 hours)
3. **Simple group chat** (6 hours)
4. **Advertisement feed** (4 hours)

### Add These Providers

1. **approval_provider.dart**
2. **group_provider.dart**
3. **chat_provider.dart**
4. **advertisement_provider.dart**

---

## Phase 3: Advanced Features - 3-5 Days

1. Dynamic form builder (complex)
2. Form submissions
3. Response management
4. Polish UI/UX

---

## Template: Family Head Form Screen

Here's a starter template for the most complex screen:

```dart
// lib/screens/family/family_head_form_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/enums.dart';
import '../../models/family_model.dart';
import '../../providers/family_provider.dart';
import '../../config/app_constants.dart';

class FamilyHeadFormScreen extends StatefulWidget {
  const FamilyHeadFormScreen({super.key});

  @override
  State<FamilyHeadFormScreen> createState() => _FamilyHeadFormScreenState();
}

class _FamilyHeadFormScreenState extends State<FamilyHeadFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pageController = PageController();
  int _currentPage = 0;

  // Form fields
  final _firstNameController = TextEditingController();
  final _surnameController = TextEditingController();
  final _fatherNameController = TextEditingController();
  final _motherNameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _addressController = TextEditingController();
  final _professionController = TextEditingController();
  final _degreeNameController = TextEditingController();

  DateTime? _dateOfBirth;
  BloodGroup? _bloodGroup;
  EducationLevel? _educationLevel;
  MaritalStatus? _maritalStatus;

  // Partner fields
  final _partnerFirstNameController = TextEditingController();
  final _partnerSurnameController = TextEditingController();
  DateTime? _partnerDob;

  @override
  void dispose() {
    _firstNameController.dispose();
    _surnameController.dispose();
    _fatherNameController.dispose();
    _motherNameController.dispose();
    _mobileController.dispose();
    _addressController.dispose();
    _professionController.dispose();
    _degreeNameController.dispose();
    _partnerFirstNameController.dispose();
    _partnerSurnameController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_formKey.currentState!.validate()) {
      if (_currentPage < 3) {
        _pageController.nextPage(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
        setState(() => _currentPage++);
      } else {
        _submitForm();
      }
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      setState(() => _currentPage--);
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    // TODO: Implement form submission via FamilyProvider
    // final familyProvider = context.read<FamilyProvider>();
    // await familyProvider.createFamilyHead(...);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Family Head Registration'),
        automaticallyImplyLeading: false,
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            // Progress indicator
            LinearProgressIndicator(
              value: (_currentPage + 1) / 4,
            ),
            const SizedBox(height: 16),

            // Page indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                4,
                (index) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: index == _currentPage
                        ? Theme.of(context).primaryColor
                        : Colors.grey.shade300,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Form pages
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildBasicInfoPage(),
                  _buildAdditionalInfoPage(),
                  _buildMaritalStatusPage(),
                  _buildProfilePicturePage(),
                ],
              ),
            ),

            // Navigation buttons
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  if (_currentPage > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _previousPage,
                        child: const Text('Previous'),
                      ),
                    ),
                  if (_currentPage > 0) const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _nextPage,
                      child: Text(_currentPage == 3 ? 'Submit' : 'Next'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBasicInfoPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Basic Information',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _firstNameController,
            decoration: const InputDecoration(labelText: 'First Name *'),
            validator: (value) =>
                value?.isEmpty ?? true ? 'Required' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _surnameController,
            decoration: const InputDecoration(labelText: 'Surname *'),
            validator: (value) =>
                value?.isEmpty ?? true ? 'Required' : null,
          ),
          const SizedBox(height: 16),
          ListTile(
            title: const Text('Date of Birth *'),
            subtitle: Text(_dateOfBirth != null
                ? DateFormat('MMM dd, yyyy').format(_dateOfBirth!)
                : 'Select date'),
            trailing: const Icon(Icons.calendar_today),
            onTap: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: DateTime(1990),
                firstDate: DateTime(1950),
                lastDate: DateTime.now(),
              );
              if (date != null) {
                setState(() => _dateOfBirth = date);
              }
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _fatherNameController,
            decoration: const InputDecoration(labelText: 'Father Name *'),
            validator: (value) =>
                value?.isEmpty ?? true ? 'Required' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _motherNameController,
            decoration: const InputDecoration(labelText: 'Mother Name *'),
            validator: (value) =>
                value?.isEmpty ?? true ? 'Required' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _mobileController,
            decoration: const InputDecoration(labelText: 'Mobile Number *'),
            keyboardType: TextInputType.phone,
            validator: (value) =>
                value?.isEmpty ?? true ? 'Required' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _addressController,
            decoration: const InputDecoration(labelText: 'Address *'),
            maxLines: 3,
            validator: (value) =>
                value?.isEmpty ?? true ? 'Required' : null,
          ),
        ],
      ),
    );
  }

  Widget _buildAdditionalInfoPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Additional Information',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 24),
          DropdownButtonFormField<BloodGroup>(
            value: _bloodGroup,
            decoration: const InputDecoration(labelText: 'Blood Group *'),
            items: BloodGroup.values
                .map((bg) => DropdownMenuItem(
                      value: bg,
                      child: Text(bg.value),
                    ))
                .toList(),
            onChanged: (value) => setState(() => _bloodGroup = value),
            validator: (value) => value == null ? 'Required' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _professionController,
            decoration: const InputDecoration(labelText: 'Profession *'),
            validator: (value) =>
                value?.isEmpty ?? true ? 'Required' : null,
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<EducationLevel>(
            value: _educationLevel,
            decoration: const InputDecoration(labelText: 'Education Level *'),
            items: EducationLevel.values
                .map((el) => DropdownMenuItem(
                      value: el,
                      child: Text(el.displayName),
                    ))
                .toList(),
            onChanged: (value) => setState(() => _educationLevel = value),
            validator: (value) => value == null ? 'Required' : null,
          ),
          const SizedBox(height: 16),
          if (_educationLevel == EducationLevel.degree)
            TextFormField(
              controller: _degreeNameController,
              decoration: const InputDecoration(labelText: 'Degree Name *'),
              validator: (value) =>
                  value?.isEmpty ?? true ? 'Required' : null,
            ),
        ],
      ),
    );
  }

  Widget _buildMaritalStatusPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Marital Status',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 24),
          DropdownButtonFormField<MaritalStatus>(
            value: _maritalStatus,
            decoration: const InputDecoration(labelText: 'Marital Status *'),
            items: MaritalStatus.values
                .map((ms) => DropdownMenuItem(
                      value: ms,
                      child: Text(ms.displayName),
                    ))
                .toList(),
            onChanged: (value) => setState(() => _maritalStatus = value),
            validator: (value) => value == null ? 'Required' : null,
          ),
          const SizedBox(height: 24),
          if (_maritalStatus == MaritalStatus.married) ...[
            Text(
              'Partner Details',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _partnerFirstNameController,
              decoration:
                  const InputDecoration(labelText: 'Partner First Name *'),
              validator: (value) =>
                  value?.isEmpty ?? true ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _partnerSurnameController,
              decoration:
                  const InputDecoration(labelText: 'Partner Surname *'),
              validator: (value) =>
                  value?.isEmpty ?? true ? 'Required' : null,
            ),
            // Add more partner fields as needed
          ],
        ],
      ),
    );
  }

  Widget _buildProfilePicturePage() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Profile Picture',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 24),
          const CircleAvatar(
            radius: 60,
            child: Icon(Icons.person, size: 60),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              // TODO: Implement image picker
            },
            icon: const Icon(Icons.upload),
            label: const Text('Upload Photo (Optional)'),
          ),
        ],
      ),
    );
  }
}
```

---

## Testing Your MVP

1. **Set up Supabase** (Run schema.sql and RLS policies)
2. **Configure app_constants.dart** with your credentials
3. **Run the app:** `flutter run -d chrome`
4. **Test flow:**
   - Sign in with Google
   - See pending screen
   - Approve via SQL (in Supabase SQL Editor)
   - See family head form
   - Fill and submit
   - See dashboard

---

## Next Steps After MVP

1. Build admin approval queue UI
2. Add family member management
3. Implement group chat
4. Add advertisement feed
5. Build dynamic forms

---

## Pro Tips

1. **Don't build everything at once** - Get MVP working first
2. **Test each feature** before moving to next
3. **Use provided code samples** from IMPLEMENTATION_GUIDE.md
4. **Copy-paste is OK** for getting started
5. **Refactor later** once everything works

---

## Need Help?

Refer to:
- [IMPLEMENTATION_GUIDE.md](IMPLEMENTATION_GUIDE.md) - Complete code samples
- [UX_FLOWS.md](UX_FLOWS.md) - User flow diagrams
- [ARCHITECTURE.md](ARCHITECTURE.md) - System design

---

**You can have a working MVP in 2-3 days of focused work!** 🚀
