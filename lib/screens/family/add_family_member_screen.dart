import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../config/app_constants.dart';
import '../../models/enums.dart';
import '../../providers/family_provider.dart';
import '../../services/storage_service.dart';

/// Screen to add a new family member
class AddFamilyMemberScreen extends StatefulWidget {
  final String familyHeadId;
  final bool isInitialSetup;
  final Map<String, dynamic>? memberToEdit;

  const AddFamilyMemberScreen({
    super.key,
    required this.familyHeadId,
    this.isInitialSetup = false,
    this.memberToEdit,
  });

  @override
  State<AddFamilyMemberScreen> createState() => _AddFamilyMemberScreenState();
}

class _AddFamilyMemberScreenState extends State<AddFamilyMemberScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _firstNameController;
  late TextEditingController _surnameController;
  late TextEditingController _emailController;
  late TextEditingController _mobileController;
  late TextEditingController _dobController;
  String? _relationship;
  DateTime? _selectedDate;
  BloodGroup? _selectedBloodGroup;
  XFile? _imageFile;
  bool _isUploading = false;
  final StorageService _storageService = StorageService();

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController(
      text: widget.memberToEdit?['first_name'],
    );
    _surnameController = TextEditingController(
      text: widget.memberToEdit?['surname'],
    );
    _emailController = TextEditingController(
      text: widget.memberToEdit?['email'],
    );
    _mobileController = TextEditingController(
      text: widget.memberToEdit?['mobile_number'],
    );
    _dobController = TextEditingController(
      text: widget.memberToEdit?['date_of_birth'] != null
          ? DateFormat(
              'dd/MM/yyyy',
            ).format(DateTime.parse(widget.memberToEdit!['date_of_birth']))
          : '',
    );
    _relationship = widget.memberToEdit?['relationship'];
    if (widget.memberToEdit?['date_of_birth'] != null) {
      _selectedDate = DateTime.parse(widget.memberToEdit!['date_of_birth']);
    }
    if (widget.memberToEdit?['blood_group'] != null) {
      _selectedBloodGroup = BloodGroup.fromString(
        widget.memberToEdit!['blood_group'],
      );
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _surnameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    if (_relationship == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a relationship')),
      );
      return;
    }

    final familyProvider = context.read<FamilyProvider>();
    final email = _emailController.text.trim();

    // Check if email is available (skip check if editing self and email hasn't changed)
    if (widget.memberToEdit == null || widget.memberToEdit!['email'] != email) {
      final isAvailable = await familyProvider.isEmailAvailable(email);
      if (!mounted) return;
      if (!isAvailable) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'This email is already registered. Please use a different email.',
            ),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
    }

    setState(() {
      _isUploading = true;
    });

    String? imageUrl = widget.memberToEdit?['profile_image_url'];

    if (_imageFile != null) {
      try {
        final bytes = await _imageFile!.readAsBytes();
        final extension = _imageFile!.name.split('.').last;
        final fileName =
            'member_${DateTime.now().millisecondsSinceEpoch}.$extension';

        imageUrl = await _storageService.uploadProfileImage(bytes, fileName);
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to upload image: $e')));
        setState(() {
          _isUploading = false;
        });
        return;
      }
    }

    final memberData = {
      'family_head_id': widget.familyHeadId,
      'first_name': _firstNameController.text.trim(),
      'surname': _surnameController.text.trim(),
      'email': email,
      'mobile_number': _mobileController.text.trim(),
      'relationship': _relationship,
      'date_of_birth': _selectedDate?.toIso8601String().split('T')[0],
      'blood_group': _selectedBloodGroup?.value,
      'profile_image_url': imageUrl,
    };

    bool success;
    if (widget.memberToEdit != null) {
      success = await familyProvider.updateFamilyMember(
        widget.memberToEdit!['id'],
        memberData,
      );
    } else {
      success = await familyProvider.addFamilyMember(memberData);
    }

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.memberToEdit != null
                ? 'Family member updated successfully!'
                : 'Family member added successfully!',
          ),
          backgroundColor: Colors.green,
        ),
      );

      // If this is initial setup, ask if they want to add another member
      if (widget.isInitialSetup && widget.memberToEdit == null) {
        final addAnother = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Family Member Added'),
            content: const Text('Would you like to add another family member?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Done'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Add Another'),
              ),
            ],
          ),
        );

        if (!mounted) return;

        if (addAnother == true) {
          // Clear the form for next member
          _firstNameController.clear();
          _surnameController.clear();
          _emailController.clear();
          _mobileController.clear();
          _dobController.clear();
          setState(() {
            _relationship = null;
            _selectedDate = null;
            _selectedBloodGroup = null;
            _imageFile = null;
            _isUploading = false;
          });
        } else {
          // User is done adding members, return true to signal completion
          Navigator.pop(context, true);
        }
      } else {
        // Normal flow - just pop back
        Navigator.pop(context);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save member: ${familyProvider.error}'),
          backgroundColor: Colors.red,
        ),
      );
    }

    if (mounted) {
      setState(() {
        _isUploading = false;
      });
    }
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        _imageFile = image;
      });
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dobController.text = DateFormat('dd/MM/yyyy').format(picked);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.memberToEdit != null
              ? 'Edit Family Member'
              : 'Add Family Member',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundImage: _imageFile != null
                        ? NetworkImage(_imageFile!.path)
                              as ImageProvider // On web path is blob url
                        : (widget.memberToEdit?['profile_image_url'] != null
                              ? NetworkImage(
                                  widget.memberToEdit!['profile_image_url'],
                                )
                              : null),
                    child:
                        (_imageFile == null &&
                            widget.memberToEdit?['profile_image_url'] == null)
                        ? const Icon(Icons.person, size: 50)
                        : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: CircleAvatar(
                      backgroundColor: Theme.of(context).primaryColor,
                      radius: 18,
                      child: IconButton(
                        icon: const Icon(
                          Icons.camera_alt,
                          size: 18,
                          color: Colors.white,
                        ),
                        onPressed: _pickImage,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _firstNameController,
              decoration: const InputDecoration(
                labelText: 'First Name *',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'First name is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _surnameController,
              decoration: const InputDecoration(
                labelText: 'Surname *',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Surname is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email *',
                border: OutlineInputBorder(),
                hintText: 'member@example.com',
              ),
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Email is required';
                }
                if (!RegExp(
                  r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                ).hasMatch(value)) {
                  return 'Enter a valid email';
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
            TextFormField(
              controller: _dobController,
              decoration: const InputDecoration(
                labelText: 'Date of Birth',
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.calendar_today),
              ),
              readOnly: true,
              onTap: () => _selectDate(context),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<BloodGroup>(
              value: _selectedBloodGroup,
              decoration: const InputDecoration(
                labelText: 'Blood Group',
                border: OutlineInputBorder(),
              ),
              items: BloodGroup.values
                  .map(
                    (bg) => DropdownMenuItem(value: bg, child: Text(bg.value)),
                  )
                  .toList(),
              onChanged: (value) {
                setState(() {
                  _selectedBloodGroup = value;
                });
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _relationship,
              decoration: const InputDecoration(
                labelText: 'Relationship *',
                border: OutlineInputBorder(),
              ),
              items: AppConstants.indianRelationships
                  .map((rel) => DropdownMenuItem(value: rel, child: Text(rel)))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  _relationship = value;
                });
              },
            ),
            const SizedBox(height: 24),
            Consumer<FamilyProvider>(
              builder: (context, familyProvider, child) {
                return ElevatedButton(
                  onPressed: familyProvider.isLoading || _isUploading
                      ? null
                      : _submitForm,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                  ),
                  child: familyProvider.isLoading || _isUploading
                      ? const CircularProgressIndicator()
                      : Text(
                          widget.memberToEdit != null
                              ? 'Update Member'
                              : 'Add Family Member',
                        ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
