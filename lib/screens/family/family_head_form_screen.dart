import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../models/enums.dart';
import '../../providers/auth_provider.dart';
import '../../providers/family_provider.dart';
import '../../providers/file_upload_provider.dart';
import 'family_members_setup_screen.dart';
import 'add_family_member_screen.dart';

/// Multi-step family head registration form
class FamilyHeadFormScreen extends StatefulWidget {
  const FamilyHeadFormScreen({super.key});

  @override
  State<FamilyHeadFormScreen> createState() => _FamilyHeadFormScreenState();
}

class _FamilyHeadFormScreenState extends State<FamilyHeadFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pageController = PageController();
  int _currentPage = 0;

  // Page 1: Basic Info
  final _fullNameController = TextEditingController();
  final _mobileController = TextEditingController();
  DateTime? _dateOfBirth;
  String? _gender;
  BloodGroup? _bloodGroup;

  // Page 2: Address
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _pincodeController = TextEditingController();
  final _nativeVillageController = TextEditingController();

  // Page 3: Education & Profession
  EducationLevel? _educationLevel;
  final _degreeNameController = TextEditingController();
  final _professionController = TextEditingController();

  // Page 4: Marital & Profile Image
  MaritalStatus? _maritalStatus;
  final _partnerNameController = TextEditingController();
  DateTime? _marriageDate;
  Uint8List? _profileImageBytes;
  String? _profileImageName;

  @override
  void dispose() {
    _pageController.dispose();
    _fullNameController.dispose();
    _mobileController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pincodeController.dispose();
    _nativeVillageController.dispose();
    _degreeNameController.dispose();
    _professionController.dispose();
    _partnerNameController.dispose();
    super.dispose();
  }

  bool _validateCurrentPage() {
    if (!_formKey.currentState!.validate()) return false;

    switch (_currentPage) {
      case 0:
        return _dateOfBirth != null && _gender != null;
      case 1:
        return true;
      case 2:
        return _educationLevel != null;
      case 3:
        return _maritalStatus != null;
      default:
        return true;
    }
  }

  void _nextPage() {
    if (_validateCurrentPage()) {
      if (_currentPage < 3) {
        _pageController.nextPage(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 85,
    );

    if (image != null) {
      final bytes = await image.readAsBytes();
      setState(() {
        _profileImageBytes = bytes;
        _profileImageName = image.name;
      });
    }
  }

  Future<void> _submitForm() async {
    if (!_validateCurrentPage()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }

    final authProvider = context.read<AuthProvider>();
    final familyProvider = context.read<FamilyProvider>();
    final fileUploadProvider = context.read<FileUploadProvider>();

    String? profileImageUrl;

    // Upload profile image if provided
    if (_profileImageBytes != null && _profileImageName != null) {
      profileImageUrl = await fileUploadProvider.uploadProfileImage(
        userId: authProvider.currentUser!.id,
        fileBytes: _profileImageBytes!,
        fileName: _profileImageName!,
      );

      if (profileImageUrl == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to upload profile image')),
        );
        return;
      }
    }

    // Prepare family data matching new schema
    final familyData = {
      'user_id': authProvider.currentUser!.id,
      'full_name': _fullNameController.text.trim(),
      'mobile_number': _mobileController.text.trim(),
      'date_of_birth': _dateOfBirth!.toIso8601String().split('T')[0],
      'gender': _gender!,
      'blood_group': _bloodGroup?.value,
      'address': _addressController.text.trim(),
      'city': _cityController.text.trim(),
      'state': _stateController.text.trim(),
      'pincode': _pincodeController.text.trim(),
      'native_village': _nativeVillageController.text.trim(),
      'education_level': _educationLevel!.value,
      'degree_name': _educationLevel == EducationLevel.degree
          ? _degreeNameController.text.trim()
          : null,
      'profession': _professionController.text.trim(),
      'marital_status': _maritalStatus!.value,
      'partner_name': _maritalStatus == MaritalStatus.married
          ? _partnerNameController.text.trim()
          : null,
      'marriage_date':
          _maritalStatus == MaritalStatus.married && _marriageDate != null
          ? _marriageDate!.toIso8601String().split('T')[0]
          : null,
      'profile_image_url': profileImageUrl,
    };

    final success = await familyProvider.createOrUpdateFamily(familyData);

    if (!mounted) return;

    if (success) {
      // Create member entry for the head
      final names = _fullNameController.text.trim().split(' ');
      final firstName = names.first;
      final surname = names.length > 1 ? names.sublist(1).join(' ') : '';

      final headMemberData = {
        'family_head_id': familyProvider.currentFamily!.id,
        'first_name': firstName,
        'surname': surname,
        'email': authProvider.currentUser!.email,
        'mobile_number': _mobileController.text.trim(),
        'relationship': 'Self',
      };

      await familyProvider.addFamilyMember(headMemberData);

      // Update user's is_family_head flag
      await authProvider.refreshUser();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Registration completed successfully!')),
      );

      // If married, mandatory spouse addition
      if (_maritalStatus == MaritalStatus.married) {
        final spouseRelationship = _gender == 'Male' ? 'Wife' : (_gender == 'Female' ? 'Husband' : 'Spouse');
        
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => AddFamilyMemberScreen(
              familyHeadId: authProvider.currentUser!.id,
              isInitialSetup: true,
              prefilledRelationship: spouseRelationship,
              prefilledSurname: surname,
              prefilledGender: _gender == 'Male' ? 'Female' : (_gender == 'Female' ? 'Male' : null),
            ),
          ),
        );
      } else {
        // Navigate to family members setup screen
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const FamilyMembersSetupScreen(),
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Registration failed: ${familyProvider.error ?? "Unknown error"}',
          ),
        ),
      );
    }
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
            LinearProgressIndicator(value: (_currentPage + 1) / 4),
            const SizedBox(height: 8),
            Text(
              'Step ${_currentPage + 1} of 4',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),

            // Form pages
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                children: [
                  _buildBasicInfoPage(),
                  _buildAddressPage(),
                  _buildEducationPage(),
                  _buildMaritalAndImagePage(),
                ],
              ),
            ),

            // Navigation buttons
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (_currentPage > 0)
                    ElevatedButton.icon(
                      onPressed: _previousPage,
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Back'),
                    )
                  else
                    const SizedBox(),
                  if (_currentPage < 3)
                    ElevatedButton.icon(
                      onPressed: _nextPage,
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text('Next'),
                    )
                  else
                    Consumer2<FamilyProvider, FileUploadProvider>(
                      builder: (context, familyProvider, fileProvider, child) {
                        final isLoading =
                            familyProvider.isLoading ||
                            fileProvider.isUploading;

                        return ElevatedButton.icon(
                          onPressed: isLoading ? null : _submitForm,
                          icon: isLoading
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.check),
                          label: const Text('Submit'),
                        );
                      },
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
            controller: _fullNameController,
            decoration: const InputDecoration(
              labelText: 'Full Name *',
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Full name is required';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _mobileController,
            decoration: const InputDecoration(
              labelText: 'Mobile Number *',
              border: OutlineInputBorder(),
              prefixText: '+91 ',
            ),
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ],
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Mobile number is required';
              }
              if (value.length != 10) {
                return 'Mobile number must be 10 digits';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          ListTile(
            title: const Text('Date of Birth *'),
            subtitle: Text(
              _dateOfBirth?.toString().split(' ')[0] ?? 'Not selected',
            ),
            trailing: const Icon(Icons.calendar_today),
            onTap: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: DateTime(1990),
                firstDate: DateTime(1950),
                lastDate: DateTime.now(),
              );
              if (date != null) {
                setState(() {
                  _dateOfBirth = date;
                });
              }
            },
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: const BorderSide(color: Colors.grey),
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _gender,
            decoration: const InputDecoration(
              labelText: 'Gender *',
              border: OutlineInputBorder(),
            ),
            items: [
              'Male',
              'Female',
              'Other',
            ].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
            onChanged: (value) {
              setState(() {
                _gender = value;
              });
            },
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<BloodGroup>(
            initialValue: _bloodGroup,
            decoration: const InputDecoration(
              labelText: 'Blood Group',
              border: OutlineInputBorder(),
            ),
            items: BloodGroup.values
                .map((bg) => DropdownMenuItem(value: bg, child: Text(bg.value)))
                .toList(),
            onChanged: (value) {
              setState(() {
                _bloodGroup = value;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAddressPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Address Details',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _addressController,
            decoration: const InputDecoration(
              labelText: 'Address *',
              border: OutlineInputBorder(),
            ),
            maxLines: 3,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Address is required';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _cityController,
            decoration: const InputDecoration(
              labelText: 'City *',
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'City is required';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _stateController,
            decoration: const InputDecoration(
              labelText: 'State *',
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'State is required';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _pincodeController,
            decoration: const InputDecoration(
              labelText: 'Pincode *',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ],
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Pincode is required';
              }
              if (value.length != 6) {
                return 'Pincode must be 6 digits';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _nativeVillageController,
            decoration: const InputDecoration(
              labelText: 'Native Village *',
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Native village is required';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEducationPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Education & Profession',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 24),
          DropdownButtonFormField<EducationLevel>(
            initialValue: _educationLevel,
            decoration: const InputDecoration(
              labelText: 'Education Level *',
              border: OutlineInputBorder(),
            ),
            items: EducationLevel.values
                .map(
                  (el) =>
                      DropdownMenuItem(value: el, child: Text(el.displayName)),
                )
                .toList(),
            onChanged: (value) {
              setState(() {
                _educationLevel = value;
              });
            },
          ),
          const SizedBox(height: 16),
          if (_educationLevel == EducationLevel.degree)
            TextFormField(
              controller: _degreeNameController,
              decoration: const InputDecoration(
                labelText: 'Degree Name *',
                border: OutlineInputBorder(),
                hintText: 'e.g., B.Tech, MBA, M.Sc.',
              ),
              validator: (value) {
                if (_educationLevel == EducationLevel.degree &&
                    (value == null || value.trim().isEmpty)) {
                  return 'Degree name is required';
                }
                return null;
              },
            ),
          if (_educationLevel == EducationLevel.degree)
            const SizedBox(height: 16),
          TextFormField(
            controller: _professionController,
            decoration: const InputDecoration(
              labelText: 'Profession *',
              border: OutlineInputBorder(),
              hintText: 'e.g., Software Engineer, Teacher',
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Profession is required';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMaritalAndImagePage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Marital Status & Profile',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 24),
          DropdownButtonFormField<MaritalStatus>(
            initialValue: _maritalStatus,
            decoration: const InputDecoration(
              labelText: 'Marital Status *',
              border: OutlineInputBorder(),
            ),
            items: MaritalStatus.values
                .map(
                  (ms) =>
                      DropdownMenuItem(value: ms, child: Text(ms.displayName)),
                )
                .toList(),
            onChanged: (value) {
              setState(() {
                _maritalStatus = value;
              });
            },
          ),
          const SizedBox(height: 16),
          if (_maritalStatus == MaritalStatus.married) ...[
            TextFormField(
              controller: _partnerNameController,
              decoration: const InputDecoration(
                labelText: 'Partner Name *',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (_maritalStatus == MaritalStatus.married &&
                    (value == null || value.trim().isEmpty)) {
                  return 'Partner name is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('Marriage Date'),
              subtitle: Text(
                _marriageDate?.toString().split(' ')[0] ?? 'Not selected',
              ),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(1950),
                  lastDate: DateTime.now(),
                );
                if (date != null) {
                  setState(() {
                    _marriageDate = date;
                  });
                }
              },
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: const BorderSide(color: Colors.grey),
              ),
            ),
            const SizedBox(height: 16),
          ],
          const Text('Profile Image (Optional)'),
          const SizedBox(height: 8),
          Center(
            child: Column(
              children: [
                if (_profileImageBytes != null)
                  Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.memory(
                        _profileImageBytes!,
                        fit: BoxFit.cover,
                      ),
                    ),
                  )
                else
                  Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.person, size: 80),
                  ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.upload),
                  label: Text(
                    _profileImageBytes == null
                        ? 'Upload Image'
                        : 'Change Image',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
