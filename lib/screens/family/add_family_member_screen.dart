import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/app_constants.dart';
import '../../config/app_colors.dart';
import '../../models/enums.dart';
import '../../providers/family_provider.dart';
import '../../services/storage_service.dart';
import '../../widgets/custom/app_button.dart';
import '../../widgets/custom/app_text_field.dart';
import '../../widgets/custom/app_loading.dart';

class AddFamilyMemberScreen extends StatefulWidget {
  final String familyHeadId;
  final bool isInitialSetup;
  final Map<String, dynamic>? memberToEdit;
  final String? prefilledRelationship;
  final String? prefilledSurname;
  final String? prefilledGender;

  const AddFamilyMemberScreen({
    super.key,
    required this.familyHeadId,
    this.isInitialSetup = false,
    this.memberToEdit,
    this.prefilledRelationship,
    this.prefilledSurname,
    this.prefilledGender,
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
  String? _gender;
  MaritalStatus? _maritalStatus;
  DateTime? _selectedDate;
  BloodGroup? _selectedBloodGroup;
  XFile? _imageFile;
  bool _isUploading = false;
  final StorageService _storageService = StorageService();

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController(text: widget.memberToEdit?['first_name']);
    _surnameController = TextEditingController(text: widget.memberToEdit?['surname']);
    _emailController = TextEditingController(text: widget.memberToEdit?['email']);
    _mobileController = TextEditingController(text: widget.memberToEdit?['mobile_number']);
    _dobController = TextEditingController(
      text: widget.memberToEdit?['date_of_birth'] != null
          ? DateFormat('dd/MM/yyyy').format(DateTime.parse(widget.memberToEdit!['date_of_birth']))
          : '',
    );
    _relationship = widget.memberToEdit?['relationship'] ?? widget.prefilledRelationship;
    _gender = widget.memberToEdit?['gender'] ?? widget.prefilledGender;
    if (widget.memberToEdit?['marital_status'] != null) {
      _maritalStatus = MaritalStatus.fromString(widget.memberToEdit!['marital_status']);
    }
    if (widget.memberToEdit?['date_of_birth'] != null) {
      _selectedDate = DateTime.parse(widget.memberToEdit!['date_of_birth']);
    }
    if (widget.memberToEdit?['blood_group'] != null) {
      _selectedBloodGroup = BloodGroup.fromString(widget.memberToEdit!['blood_group']);
    }
    if (widget.prefilledSurname != null && _surnameController.text.isEmpty) {
      _surnameController.text = widget.prefilledSurname!;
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
      _showToast('Please select a relationship', isError: true);
      return;
    }

    if (_gender == null) {
      _showToast('Please select a gender', isError: true);
      return;
    }

    if (_maritalStatus == null) {
      _showToast('Please select marital status', isError: true);
      return;
    }

    final familyProvider = context.read<FamilyProvider>();
    final email = _emailController.text.trim();

    if (widget.memberToEdit == null || widget.memberToEdit!['email'] != email) {
      final isAvailable = await familyProvider.isEmailAvailable(email);
      if (!mounted) return;
      if (!isAvailable) {
        _showToast('This email is already registered in our network.', isError: true);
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
        final fileName = 'member_${DateTime.now().millisecondsSinceEpoch}.$extension';
        imageUrl = await _storageService.uploadProfileImage(bytes, fileName);
      } catch (e) {
        if (!mounted) return;
        _showToast('Storage error: $e', isError: true);
        setState(() => _isUploading = false);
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
      'gender': _gender,
      'marital_status': _maritalStatus?.value,
      'date_of_birth': _selectedDate?.toIso8601String().split('T')[0],
      'blood_group': _selectedBloodGroup?.value,
      'profile_image_url': imageUrl,
    };

    bool success;
    if (widget.memberToEdit != null) {
      success = await familyProvider.updateFamilyMember(widget.memberToEdit!['id'], memberData);
    } else {
      success = await familyProvider.addFamilyMember(memberData);
    }

    if (!mounted) return;

    if (success) {
      _showToast(
          widget.memberToEdit != null ? 'Profile updated successfully' : 'Family member added to your hub');

      if (widget.memberToEdit == null && _maritalStatus == MaritalStatus.married) {
        // Mandatory spouse addition
        final String spouseRelationship = _gender == 'Male' ? 'Wife' : (_gender == 'Female' ? 'Husband' : 'Spouse');
        
        if (mounted) {
          _showToast('Now please add details for the spouse');
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddFamilyMemberScreen(
                familyHeadId: widget.familyHeadId,
                isInitialSetup: widget.isInitialSetup,
                prefilledRelationship: spouseRelationship,
                prefilledSurname: _surnameController.text.trim(),
              ),
            ),
          ).then((_) {
            if (widget.isInitialSetup) {
              Navigator.pop(context, true);
            }
          });
        }
      } else if (widget.isInitialSetup && widget.memberToEdit == null) {
        final addAnother = await _showAddAnotherDialog();
        if (!mounted) return;

        if (addAnother == true) {
          _resetForm();
        } else {
          Navigator.pop(context, true);
        }
      } else {
        Navigator.pop(context);
      }
    } else {
      _showToast('Operation failed: ${familyProvider.error}', isError: true);
    }

    if (mounted) setState(() => _isUploading = false);
  }

  void _resetForm() {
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
  }

  void _showToast(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? AppColors.error : AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<bool?> _showAddAnotherDialog() {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        title: Text('Member profile created', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        content: Text('Would you like to add another family member to your profile now?',
            style: GoogleFonts.plusJakartaSans(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Not now', style: GoogleFonts.plusJakartaSans(color: AppColors.textSecondary)),
          ),
          AppButton(
            text: 'Add another',
            isFullWidth: false,
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);

    if (image != null) {
      setState(() => _imageFile = image);
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: AppColors.primary),
          ),
          child: child!,
        );
      },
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
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          widget.memberToEdit != null ? 'Refine profile' : 'Add family member',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          children: [
            _buildImagePicker(),
            const SizedBox(height: 32),
            _buildSectionTitle('Identity Details'),
            const SizedBox(height: 16),
            _buildInputCard([
              AppTextField(
                label: 'First Name',
                controller: _firstNameController,
                hint: 'e.g. Rahul',
                validator: (v) => v?.isEmpty ?? true ? 'First name is essential' : null,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Surname',
                controller: _surnameController,
                hint: 'e.g. Patel',
                validator: (v) => v?.isEmpty ?? true ? 'Surname is essential' : null,
              ),
              const SizedBox(height: 16),
              _buildDropdown<String>(
                label: 'Gender',
                value: _gender,
                items: ['Male', 'Female', 'Other'],
                onChanged: (v) => setState(() => _gender = v),
                hint: 'Select gender',
              ),
            ]),
            const SizedBox(height: 24),
            _buildSectionTitle('Contact & Connection'),
            const SizedBox(height: 16),
            _buildInputCard([
              AppTextField(
                label: 'Email address',
                controller: _emailController,
                hint: 'member@domain.com',
                keyboardType: TextInputType.emailAddress,
                validator: (v) {
                  if (v?.isEmpty ?? true) return 'Email is essential';
                  if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(v!)) return 'Invalid format';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Mobile link',
                controller: _mobileController,
                hint: '10-digit number',
                prefix: Text('+91 ', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold)),
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)],
                validator: (v) => (v?.length ?? 0) != 10 ? 'Enter valid 10-digit mobile' : null,
              ),
              const SizedBox(height: 16),
              _buildDropdown<String>(
                label: 'Family Relationship',
                value: _relationship,
                items: AppConstants.indianRelationships,
                onChanged: (v) => setState(() => _relationship = v),
                hint: 'Select connection',
              ),
            ]),
            const SizedBox(height: 24),
            _buildSectionTitle('Vitals (Optional)'),
            const SizedBox(height: 16),
            _buildInputCard([
              AppTextField(
                label: 'Date of Birth',
                controller: _dobController,
                hint: 'DD/MM/YYYY',
                readOnly: true,
                onTap: () => _selectDate(context),
                suffix: const Icon(Icons.calendar_month_rounded, color: AppColors.primary, size: 20),
              ),
              const SizedBox(height: 16),
              _buildDropdown<BloodGroup>(
                label: 'Blood Group',
                value: _selectedBloodGroup,
                items: BloodGroup.values,
                displaySelector: (bg) => bg.value,
                onChanged: (v) => setState(() => _selectedBloodGroup = v),
                hint: 'Select type',
              ),
              const SizedBox(height: 16),
              _buildDropdown<MaritalStatus>(
                label: 'Marital Status',
                value: _maritalStatus,
                items: MaritalStatus.values,
                displaySelector: (ms) => ms.displayName,
                onChanged: (v) => setState(() => _maritalStatus = v),
                hint: 'Select status',
              ),
            ]),
            const SizedBox(height: 40),
            _buildSubmitButton(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title.toUpperCase(),
      style: GoogleFonts.outfit(
        fontSize: 12,
        fontWeight: FontWeight.w800,
        color: AppColors.textMuted,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildInputCard(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border.withAlpha(40)),
        boxShadow: [
          BoxShadow(color: Colors.black.withAlpha(5), blurRadius: 15, offset: const Offset(0, 8)),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildImagePicker() {
    return Center(
      child: Stack(
        children: [
          Container(
            width: 110,
            height: 110,
            decoration: BoxDecoration(
              color: AppColors.background,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primary.withAlpha(30), width: 4),
              image: _imageFile != null
                  ? DecorationImage(
                      image: NetworkImage(_imageFile!.path),
                      fit: BoxFit.cover,
                    )
                  : (widget.memberToEdit?['profile_image_url'] != null
                      ? DecorationImage(
                          image: NetworkImage(widget.memberToEdit!['profile_image_url']),
                          fit: BoxFit.cover,
                        )
                      : null),
            ),
            child: (_imageFile == null && widget.memberToEdit?['profile_image_url'] == null)
                ? const Icon(Icons.person_add_rounded, size: 40, color: AppColors.textMuted)
                : null,
          ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack),
          Positioned(
            bottom: 4,
            right: 4,
            child: GestureDetector(
              onTap: _pickImage,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                child: const Icon(Icons.camera_alt_rounded, size: 16, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown<T>({
    required String label,
    required T? value,
    required List<T> items,
    required ValueChanged<T?> onChanged,
    String? hint,
    String Function(T)? displaySelector,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border.withAlpha(50)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              isExpanded: true,
              hint: hint != null ? Text(hint, style: GoogleFonts.plusJakartaSans(fontSize: 14, color: AppColors.textMuted)) : null,
              icon: const Icon(Icons.expand_more_rounded, color: AppColors.textSecondary),
              items: items.map((item) {
                return DropdownMenuItem<T>(
                  value: item,
                  child: Text(
                    displaySelector != null ? displaySelector(item) : item.toString(),
                    style: GoogleFonts.plusJakartaSans(fontSize: 14, color: AppColors.textPrimary),
                  ),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return Consumer<FamilyProvider>(
      builder: (context, provider, child) {
        final bool processing = provider.isLoading || _isUploading;
        return AppButton(
          text: widget.memberToEdit != null ? 'Update profile' : 'Securely add member',
          isLoading: processing,
          onPressed: processing ? null : _submitForm,
        );
      },
    );
  }
}
