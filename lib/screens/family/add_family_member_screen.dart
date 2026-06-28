import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../config/app_constants.dart';
import '../../config/app_colors.dart';
import '../../config/app_spacing.dart';
import '../../config/app_text_styles.dart';
import '../../utils/responsive.dart';
import '../../models/enums.dart';
import '../../models/surname_model.dart';
import '../../models/village_model.dart';
import '../../providers/family_provider.dart';
import '../../providers/surname_provider.dart';
import '../../providers/village_provider.dart';
import '../../services/storage_service.dart';
import '../../widgets/aangan/aangan.dart';
import '../../widgets/surname_picker.dart';
import '../../widgets/village_picker.dart';

class AddFamilyMemberScreen extends StatefulWidget {
  final String familyHeadId;
  final bool isInitialSetup;
  final Map<String, dynamic>? memberToEdit;
  final String? prefilledRelationship;
  final String? prefilledSurnameId;
  final String? prefilledSurnameText;
  final String? prefilledGender;
  /// When set, after saving this member we link them to this member as a couple
  final String? coupleWithMemberId;

  const AddFamilyMemberScreen({
    super.key,
    required this.familyHeadId,
    this.isInitialSetup = false,
    this.memberToEdit,
    this.prefilledRelationship,
    this.prefilledSurnameId,
    this.prefilledSurnameText,
    this.prefilledGender,
    this.coupleWithMemberId,
  });

  @override
  State<AddFamilyMemberScreen> createState() => _AddFamilyMemberScreenState();
}

class _AddFamilyMemberScreenState extends State<AddFamilyMemberScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _firstNameController;
  late TextEditingController _fatherNameController;
  late TextEditingController _emailController;
  late TextEditingController _mobileController;
  late TextEditingController _dobController;

  String? _relationship;
  FamilyPosition? _familyPosition;
  String? _gender;
  MaritalStatus? _maritalStatus;
  DateTime? _selectedDate;
  BloodGroup? _selectedBloodGroup;
  XFile? _imageFile;
  Uint8List? _imageBytes;
  String? _imageName;
  bool _isUploading = false;

  SurnameModel? _selectedSurname;
  VillageModel? _selectedVillage;

  final StorageService _storageService = StorageService();

  bool get _isEditing => widget.memberToEdit != null;

  @override
  void initState() {
    super.initState();
    final m = widget.memberToEdit;
    _firstNameController = TextEditingController(text: m?['first_name']);
    _fatherNameController = TextEditingController(text: m?['father_name']);
    _emailController = TextEditingController(text: m?['email']);
    _mobileController = TextEditingController(text: m?['mobile_number']);
    _dobController = TextEditingController(
      text: m?['date_of_birth'] != null
          ? DateFormat('dd/MM/yyyy').format(DateTime.parse(m!['date_of_birth']))
          : '',
    );
    _relationship = m?['relationship'] ?? widget.prefilledRelationship;
    _familyPosition = m?['family_position'] != null
        ? FamilyPosition.fromString(m!['family_position'])
        : null;
    _gender = m?['gender'] ?? widget.prefilledGender;
    if (m?['marital_status'] != null) {
      _maritalStatus = MaritalStatus.fromString(m!['marital_status']);
    } else if (widget.coupleWithMemberId != null) {
      _maritalStatus = MaritalStatus.married;
    }
    if (m?['date_of_birth'] != null) _selectedDate = DateTime.parse(m!['date_of_birth']);
    if (m?['blood_group'] != null) _selectedBloodGroup = BloodGroup.fromString(m!['blood_group']);

    if (_relationship != null && m == null) {
      _deduceFromRelationship(_relationship!);
      if (widget.prefilledGender != null) {
        _gender = widget.prefilledGender;
      }
    }

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.wait([
        context.read<SurnameProvider>().loadSurnames(),
        context.read<VillageProvider>().loadVillages(),
      ]);
      if (!mounted) return;
      final m = widget.memberToEdit;
      
      final surnames = context.read<SurnameProvider>().surnames;
      final targetSurnameId = widget.prefilledSurnameId ?? m?['surname_id'];
      if (targetSurnameId != null) {
        try {
          final found = surnames.firstWhere((el) => el.id == targetSurnameId);
          setState(() {
            _selectedSurname = found;
          });
        } catch (_) {}
      }

      final villages = context.read<VillageProvider>().villages;
      if (m != null && m['village_id'] != null) {
        try {
          final found = villages.firstWhere((el) => el.id == m['village_id']);
          setState(() {
            _selectedVillage = found;
          });
        } catch (_) {}
      } else if (m == null) {
        VillageModel? khadvanthali;
        for (final v in villages) {
          if (v.nameEn.toLowerCase().contains('khadvanthali')) {
            khadvanthali = v;
            break;
          }
        }
        if (khadvanthali != null) {
          setState(() {
            _selectedVillage = khadvanthali;
          });
        }
      }
    });
  }

  void _deduceFromRelationship(String rel) {
    switch (rel) {
      case 'Father':
        _familyPosition = FamilyPosition.father;
        _gender = 'Male';
        break;
      case 'Mother':
        _familyPosition = FamilyPosition.mother;
        _gender = 'Female';
        break;
      case 'Son':
        _familyPosition = FamilyPosition.son;
        _gender = 'Male';
        break;
      case 'Daughter':
        _familyPosition = FamilyPosition.daughter;
        _gender = 'Female';
        break;
      case 'Brother':
        _familyPosition = FamilyPosition.brother;
        _gender = 'Male';
        break;
      case 'Sister':
        _familyPosition = FamilyPosition.sister;
        _gender = 'Female';
        break;
      case 'Grandfather':
        _familyPosition = FamilyPosition.grandfather;
        _gender = 'Male';
        break;
      case 'Grandmother':
        _familyPosition = FamilyPosition.grandmother;
        _gender = 'Female';
        break;
      case 'Grandson':
        _familyPosition = FamilyPosition.grandson;
        _gender = 'Male';
        break;
      case 'Granddaughter':
        _familyPosition = FamilyPosition.granddaughter;
        _gender = 'Female';
        break;
      case 'Uncle (Chacha)':
      case 'Uncle (Mama)':
      case 'Uncle (Tau)':
      case 'Uncle (Fufa)':
        _familyPosition = FamilyPosition.uncle;
        _gender = 'Male';
        break;
      case 'Aunt (Chachi)':
      case 'Aunt (Mami)':
      case 'Aunt (Tai)':
      case 'Aunt (Bua)':
      case 'Aunt (Mausi)':
        _familyPosition = FamilyPosition.aunt;
        _gender = 'Female';
        break;
      case 'Nephew (Bhanja)':
      case 'Nephew (Bhatija)':
        _familyPosition = FamilyPosition.nephew;
        _gender = 'Male';
        break;
      case 'Niece (Bhanji)':
      case 'Niece (Bhatiji)':
        _familyPosition = FamilyPosition.niece;
        _gender = 'Female';
        break;
      case 'Husband':
        _familyPosition = FamilyPosition.familyHead;
        _gender = 'Male';
        break;
      case 'Wife':
        _familyPosition = FamilyPosition.familyHeadWife;
        _gender = 'Female';
        break;
      case 'Father-in-law':
        _familyPosition = FamilyPosition.father;
        _gender = 'Male';
        break;
      case 'Mother-in-law':
        _familyPosition = FamilyPosition.mother;
        _gender = 'Female';
        break;
      case 'Son-in-law':
        _familyPosition = FamilyPosition.other;
        _gender = 'Male';
        break;
      case 'Daughter-in-law':
        _familyPosition = FamilyPosition.other;
        _gender = 'Female';
        break;
      case 'Brother-in-law (Jija)':
      case 'Brother-in-law (Sala)':
      case 'Brother-in-law (Devar)':
      case 'Brother-in-law (Jeth)':
        _familyPosition = FamilyPosition.other;
        _gender = 'Male';
        break;
      case 'Sister-in-law (Saali)':
      case 'Sister-in-law (Nanad)':
      case 'Sister-in-law (Bhabhi)':
        _familyPosition = FamilyPosition.other;
        _gender = 'Female';
        break;
      case 'Cousin':
        _familyPosition = FamilyPosition.other;
        break;
    }
  }

  String _getSpouseRelationship(String currentRelationship, String currentGender) {
    switch (currentRelationship) {
      case 'Self':
      case 'Husband':
      case 'Wife':
        return currentGender == 'Male' ? 'Wife' : 'Husband';
      case 'Father':
        return 'Mother';
      case 'Mother':
        return 'Father';
      case 'Son':
        return 'Daughter-in-law';
      case 'Daughter-in-law':
        return 'Son';
      case 'Grandfather':
        return 'Grandmother';
      case 'Grandmother':
        return 'Grandfather';
      case 'Uncle (Chacha)':
        return 'Aunt (Chachi)';
      case 'Aunt (Chachi)':
        return 'Uncle (Chacha)';
      case 'Uncle (Mama)':
        return 'Aunt (Mami)';
      case 'Aunt (Mami)':
        return 'Uncle (Mama)';
      case 'Uncle (Tau)':
        return 'Aunt (Tai)';
      case 'Aunt (Tai)':
        return 'Uncle (Tau)';
      case 'Uncle (Fufa)':
        return 'Aunt (Bua)';
      case 'Aunt (Bua)':
        return 'Uncle (Fufa)';
      case 'Brother':
        return 'Sister-in-law (Bhabhi)';
      case 'Sister-in-law (Bhabhi)':
        return 'Brother';
      case 'Sister':
        return 'Brother-in-law (Jija)';
      case 'Brother-in-law (Jija)':
        return 'Sister';
      case 'Daughter':
        return 'Son-in-law';
      case 'Son-in-law':
        return 'Daughter';
      default:
        return currentGender == 'Male' ? 'Wife' : 'Husband';
    }
  }


  @override
  void dispose() {
    _firstNameController.dispose();
    _fatherNameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (_isUploading) return;
    if (!_formKey.currentState!.validate()) return;
    if (_relationship == null) {
      _toast('Please select a relationship', error: true);
      return;
    }
    if (_gender == null) {
      _toast('Please select a gender', error: true);
      return;
    }
    if (_maritalStatus == null) {
      _toast('Please select marital status', error: true);
      return;
    }

    final familyProvider = context.read<FamilyProvider>();
    final email = _emailController.text.trim();

    if (!_isEditing || widget.memberToEdit!['email'] != email) {
      final available = await familyProvider.isEmailAvailable(email);
      if (!mounted) return;
      if (!available) {
        _toast('This email is already registered in the system.', error: true);
        return;
      }
    }

    setState(() => _isUploading = true);

    String? imageUrl = widget.memberToEdit?['profile_image_url'];
    if (_imageBytes != null) {
      try {
        final ext = _imageName?.split('.').last ?? 'jpg';
        imageUrl = await _storageService.uploadProfileImage(
          _imageBytes!, 'member_${DateTime.now().millisecondsSinceEpoch}.$ext',
        );
      } catch (e) {
        if (!mounted) return;
        _toast('Image upload failed: $e', error: true);
        setState(() => _isUploading = false);
        return;
      }
    }

    final surnameId = _selectedSurname?.id ?? widget.memberToEdit?['surname_id'] ?? widget.prefilledSurnameId;
    final surnameText = _selectedSurname?.nameEn ?? widget.memberToEdit?['surname_text'] ?? widget.memberToEdit?['surname'] ?? widget.prefilledSurnameText ?? '';
    final memberData = {
      'family_head_id':  widget.familyHeadId,
      'first_name':      _firstNameController.text.trim(),
      'father_name':     _fatherNameController.text.trim(),
      'surname_id':      surnameId,
      'surname_text':    surnameText,
      'surname':         surnameText,
      'family_position': _familyPosition?.value,
      'email':           email,
      'mobile_number':   _mobileController.text.trim(),
      'relationship':    _relationship,
      'gender':          _gender,
      'marital_status':  _maritalStatus?.value,
      'date_of_birth':   _selectedDate?.toIso8601String().split('T')[0],
      'blood_group':     _selectedBloodGroup?.value,
      'profile_image_url': imageUrl,
      if (_selectedVillage != null) 'village_id':   _selectedVillage!.id,
      if (_selectedVillage != null) 'village_text': _selectedVillage!.nameEn,
    };

    bool success;
    String? savedMemberId;

    if (_isEditing) {
      success = await familyProvider.updateFamilyMember(widget.memberToEdit!['id'], memberData);
      savedMemberId = widget.memberToEdit!['id'];
    } else {
      final newMember = await familyProvider.addFamilyMemberAndReturn(memberData);
      success = newMember != null;
      savedMemberId = newMember?.id;
    }

    if (!mounted) return;

    if (!success) {
      _toast('Failed: ${familyProvider.error}', error: true);
      setState(() => _isUploading = false);
      return;
    }

    _toast(_isEditing ? 'Profile updated' : 'Member added successfully');

    if (!_isEditing && widget.coupleWithMemberId != null && savedMemberId != null) {
      await familyProvider.linkCouple(widget.coupleWithMemberId!, savedMemberId);
      if (!mounted) return;
      _toast('Couple linked successfully');
      Navigator.pop(context, true);
      return;
    }

    if (!_isEditing && _maritalStatus == MaritalStatus.married && savedMemberId != null) {
      final spouseRelationship = _getSpouseRelationship(_relationship ?? '', _gender ?? '');
      if (!mounted) return;
      _toast('Now add your spouse\'s details to link them');
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AddFamilyMemberScreen(
            familyHeadId: widget.familyHeadId,
            isInitialSetup: widget.isInitialSetup,
            prefilledRelationship: spouseRelationship,
            prefilledSurnameId: _selectedSurname?.id,
            prefilledSurnameText: _selectedSurname?.nameEn,
            prefilledGender: _gender == 'Male' ? 'Female' : 'Male',
            coupleWithMemberId: savedMemberId,
          ),
        ),
      );
      if (!mounted) return;
      Navigator.pop(context, true);
      return;
    }

    if (widget.isInitialSetup && !_isEditing) {
      final addAnother = await _showAddAnotherDialog();
      if (!mounted) return;
      if (addAnother == true) {
        _resetForm();
      } else {
        Navigator.pop(context, true);
      }
    } else {
      Navigator.pop(context, true);
    }

    setState(() => _isUploading = false);
  }

  void _resetForm() {
    _firstNameController.clear();
    _fatherNameController.clear();
    _emailController.clear();
    _mobileController.clear();
    _dobController.clear();
    setState(() {
      _relationship = null;
      _familyPosition = null;
      _gender = null;
      _maritalStatus = null;
      _selectedDate = null;
      _selectedBloodGroup = null;
      _selectedSurname = null;
      _selectedVillage = null;
      _imageFile = null;
      _imageBytes = null;
      _imageName = null;
      _isUploading = false;
    });
  }

  void _toast(String msg, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: AppTextStyles.bodyMedium(Colors.white)),
      backgroundColor: error ? AppColors.error : AppColors.mehndi,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: AppRadii.card),
    ));
  }

  Future<bool?> _showAddAnotherDialog() => showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: context.clrPaper,
          shape: RoundedRectangleBorder(borderRadius: AppRadii.cardLarge),
          title: Text('Member Added', style: AppTextStyles.headline(context.clrInk)),
          content: Text(
            'Would you like to add another family member?',
            style: AppTextStyles.bodyMedium(context.clrInk3),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.s4, 0, AppSpacing.s4, AppSpacing.s3),
              child: Row(
                children: [
                  Expanded(
                    child: GamButton(
                      'Done',
                      variant: GamButtonStyle.secondary,
                      fullWidth: true,
                      onPressed: () => Navigator.pop(context, false),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s3),
                  Expanded(
                    child: GamButton(
                      'Add another',
                      fullWidth: true,
                      onPressed: () => Navigator.pop(context, true),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  Future<void> _pickImage() async {
    final img = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (img != null) {
      final bytes = await img.readAsBytes();
      setState(() {
        _imageFile = img;
        _imageBytes = bytes;
        _imageName = img.name;
      });
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
            colorScheme: const ColorScheme.light(primary: AppColors.saffron500)),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dobController.text = DateFormat('dd/MM/yyyy').format(picked);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSpouseForm = widget.coupleWithMemberId != null;
    final hPad = Responsive.horizontalPadding(context);

    return Scaffold(
      backgroundColor: context.clrParchment,
      appBar: AppBar(
        backgroundColor: context.clrParchment,
        foregroundColor: context.clrInk,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          color: AppColors.saffron500,
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('સભ્ય', style: AppTextStyles.gujarati(AppColors.saffron600, size: 9).copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.3)),
            Text('Add Member', style: AppTextStyles.title(context.clrInk).copyWith(fontWeight: FontWeight.w700, fontSize: 17)),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: context.clrBorder),
        ),
      
        actions: [const GamThemeToggle()],),
      body: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: kFormContentWidth),
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: hPad, vertical: AppSpacing.s4),
                children: [
                  if (isSpouseForm) _buildSpouseBanner(),
                  _buildImagePicker(),
                  const SizedBox(height: AppSpacing.s6),

                  // ── Identity ──────────────────────────────────────
                  GamEyebrow('Identity Details'),
                  const SizedBox(height: AppSpacing.s3),
                  GamCard(
                    surface: GamSurface.paper,
                    padding: const EdgeInsets.all(AppSpacing.s5),
                    child: Column(
                      children: [
                        SurnamePicker(
                          label: 'Surname (અટક)',
                          selectedSurnameId: widget.prefilledSurnameId ?? widget.memberToEdit?['surname_id'],
                          initialText: widget.prefilledSurnameText ??
                              widget.memberToEdit?['surname_text'] ??
                              widget.memberToEdit?['surname'],
                          onChanged: (s) => setState(() => _selectedSurname = s),
                        ),
                        const SizedBox(height: AppSpacing.s4),
                        _buildTextFormField(
                          label: 'Father\'s Name',
                          gujaratiLabel: 'પિતાનું નામ',
                          controller: _fatherNameController,
                          hint: 'Enter father\'s name',
                        ),
                        const SizedBox(height: AppSpacing.s4),
                        _buildTextFormField(
                          label: 'First Name',
                          gujaratiLabel: 'નામ',
                          controller: _firstNameController,
                          hint: 'e.g. Rahul',
                          validator: (v) =>
                              (v?.isEmpty ?? true) ? 'First name is required' : null,
                        ),
                        const SizedBox(height: AppSpacing.s4),
                        _buildDropdown<String>(
                          label: 'Relationship',
                          gujaratiLabel: 'સંબંધ',
                          value: _relationship,
                          items: AppConstants.indianRelationships,
                          display: (r) {
                            final guj = AppConstants.relationshipTranslations[r];
                            return guj != null ? '$r · $guj' : r;
                          },
                          onChanged: isSpouseForm
                              ? null
                              : (v) {
                                  setState(() {
                                    _relationship = v;
                                    if (v != null) {
                                      _deduceFromRelationship(v);
                                    }
                                  });
                                },
                          hint: 'Select relationship',
                        ),
                        const SizedBox(height: AppSpacing.s4),
                        _buildDropdown<String>(
                          label: 'Gender',
                          gujaratiLabel: 'જાતિ',
                          value: _gender,
                          items: const ['Male', 'Female'],
                          display: (g) =>
                              g == 'Male' ? 'Male · પુરૂષ' : 'Female · સ્ત્રી',
                          onChanged: isSpouseForm
                              ? null
                              : (v) => setState(() => _gender = v),
                          hint: 'Select gender',
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.s6),

                  // ── Contact ───────────────────────────────────────
                  GamEyebrow('Contact & Connection'),
                  const SizedBox(height: AppSpacing.s3),
                  GamCard(
                    surface: GamSurface.paper,
                    padding: const EdgeInsets.all(AppSpacing.s5),
                    child: Column(
                      children: [
                        _buildTextFormField(
                          label: 'Email Address',
                          controller: _emailController,
                          hint: 'member@domain.com',
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) {
                            if (v?.isEmpty ?? true) {
                              return 'Email is required';
                            }
                            if (!RegExp(r'^[\w\-.]+@([\w-]+\.)+[\w-]{2,4}$')
                                .hasMatch(v!)) {
                              return 'Invalid email';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: AppSpacing.s4),
                        _buildTextFormField(
                          label: 'Mobile Number',
                          controller: _mobileController,
                          hint: '10-digit number',
                          prefix: Text('+91 ',
                              style: AppTextStyles.bodyMedium(context.clrInk2)
                                  .copyWith(fontWeight: FontWeight.w700)),
                          keyboardType: TextInputType.phone,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(10),
                          ],
                          validator: (v) =>
                              (v?.length ?? 0) != 10
                                  ? 'Enter valid 10-digit number'
                                  : null,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.s6),

                  // ── Village ───────────────────────────────────────
                  GamEyebrow('Village'),
                  const SizedBox(height: AppSpacing.s3),
                  GamCard(
                    surface: GamSurface.paper,
                    padding: const EdgeInsets.all(AppSpacing.s5),
                    child: VillagePicker(
                      label: 'Native Village',
                      selectedVillageId: _selectedVillage?.id,
                      initialText: _selectedVillage?.nameEn,
                      onChanged: (v) => setState(() => _selectedVillage = v),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.s6),

                  // ── Vitals ────────────────────────────────────────
                  GamEyebrow('Vitals (Optional)'),
                  const SizedBox(height: AppSpacing.s3),
                  GamCard(
                    surface: GamSurface.paper,
                    padding: const EdgeInsets.all(AppSpacing.s5),
                    child: Column(
                      children: [
                        _buildDateField(),
                        const SizedBox(height: AppSpacing.s4),
                        _buildDropdown<BloodGroup>(
                          label: 'Blood Group',
                          value: _selectedBloodGroup,
                          items: BloodGroup.values,
                          display: (b) => b.value,
                          onChanged: (v) => setState(() => _selectedBloodGroup = v),
                          hint: 'Select blood group',
                        ),
                        const SizedBox(height: AppSpacing.s4),
                        _buildDropdown<MaritalStatus>(
                          label: 'Marital Status',
                          value: isSpouseForm ? MaritalStatus.married : _maritalStatus,
                          items: MaritalStatus.values,
                          display: (s) => s.displayName,
                          onChanged: isSpouseForm
                              ? null
                              : (v) => setState(() => _maritalStatus = v),
                          hint: 'Select status',
                        ),
                        if (!isSpouseForm &&
                            _maritalStatus == MaritalStatus.married &&
                            !_isEditing)
                          Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.s3),
                            child: Container(
                              padding: const EdgeInsets.all(AppSpacing.s3),
                              decoration: BoxDecoration(
                                color: AppColors.haldiSoft,
                                borderRadius: AppRadii.card,
                                border: Border.all(
                                    color: AppColors.haldi.withValues(alpha: 0.4)),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(Icons.info_outline_rounded,
                                      color: AppColors.haldi, size: 16),
                                  const SizedBox(width: AppSpacing.s2),
                                  Expanded(
                                    child: Text(
                                      'After saving, you\'ll add your spouse\'s details to link them as a couple.',
                                      style: AppTextStyles.bodySmall(context.clrInk2),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.s8),

                  Consumer<FamilyProvider>(
                    builder: (_, fp, _) => GamButton(
                      _isEditing
                          ? 'Save Changes'
                          : (isSpouseForm ? 'Add Spouse & Link' : 'Add Member'),
                      size: GamButtonSize.large,
                      fullWidth: true,
                      isLoading: fp.isLoading || _isUploading,
                      onPressed: (fp.isLoading || _isUploading) ? null : _submitForm,
                    ),
                  ),

                  const SizedBox(height: AppSpacing.s10),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSpouseBanner() {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s5),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.s4),
        decoration: BoxDecoration(
          color: AppColors.sindoorSoft,
          borderRadius: AppRadii.card,
          border: Border.all(
              color: AppColors.sindoor.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            const Icon(Icons.favorite_rounded, color: AppColors.sindoor, size: 20),
            const SizedBox(width: AppSpacing.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Adding Spouse',
                      style: AppTextStyles.title(AppColors.sindoor)),
                  Text(
                    'After saving, both members will be linked as a married couple.',
                    style: AppTextStyles.bodySmall(context.clrInk2),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePicker() {
    return Center(
      child: Stack(
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: context.clrSand50,
              shape: BoxShape.circle,
              border: Border.all(
                  color: AppColors.saffron500.withValues(alpha: 0.35),
                  width: 3),
              image: _imageBytes != null
                  ? DecorationImage(
                      image: MemoryImage(_imageBytes!),
                      fit: BoxFit.cover)
                  : widget.memberToEdit?['profile_image_url'] != null
                      ? DecorationImage(
                          image: NetworkImage(
                              widget.memberToEdit!['profile_image_url']),
                          fit: BoxFit.cover)
                      : null,
            ),
            child: (_imageBytes == null &&
                    widget.memberToEdit?['profile_image_url'] == null)
                ? Icon(Icons.person_add_rounded,
                    size: 36, color: context.clrInk4)
                : null,
          ),
          Positioned(
            bottom: 2,
            right: 2,
            child: GestureDetector(
              onTap: _pickImage,
              child: Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: AppColors.saffron500,
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: context.clrParchment, width: 2),
                ),
                child: const Icon(Icons.camera_alt_rounded,
                    size: 14, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // A TextFormField styled to match GamInput visually, supporting validation
  Widget _buildTextFormField({
    required String label,
    String? gujaratiLabel,
    required TextEditingController controller,
    String? hint,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
    Widget? prefix,
    bool readOnly = false,
    VoidCallback? onTap,
    Widget? suffix,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            GamEyebrow(label, fontSize: 10),
            if (gujaratiLabel != null) ...[
              const SizedBox(width: 6),
              Text(gujaratiLabel,
                  style: AppTextStyles.gujarati(context.clrInk3, size: 11)),
            ],
          ],
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          validator: validator,
          readOnly: readOnly,
          onTap: onTap,
          maxLines: maxLines,
          style: AppTextStyles.bodyLarge(context.clrInk),
          decoration: _inputDecoration(
            hint: hint,
            prefix: prefix,
            suffix: suffix,
          ),
        ),
      ],
    );
  }

  Widget _buildDateField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GamEyebrow('Date of Birth', fontSize: 10),
        const SizedBox(height: 6),
        TextFormField(
          controller: _dobController,
          readOnly: true,
          onTap: _selectDate,
          style: AppTextStyles.bodyLarge(context.clrInk),
          decoration: _inputDecoration(
            hint: 'DD/MM/YYYY',
            suffix: const Icon(Icons.calendar_month_rounded,
                color: AppColors.saffron500, size: 18),
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration({
    String? hint,
    Widget? prefix,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: AppTextStyles.bodyMedium(context.clrInk4),
      prefixStyle: AppTextStyles.bodyMedium(context.clrInk2),
      prefix: prefix,
      suffix: suffix,
      isDense: true,
      filled: true,
      fillColor: context.clrPaper,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: AppRadii.input,
        borderSide: BorderSide(color: context.clrBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: AppRadii.input,
        borderSide: BorderSide(color: context.clrBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: AppRadii.input,
        borderSide: const BorderSide(color: AppColors.saffron500, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: AppRadii.input,
        borderSide: const BorderSide(color: AppColors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: AppRadii.input,
        borderSide: const BorderSide(color: AppColors.error, width: 1.5),
      ),
    );
  }

  Widget _buildDropdown<T>({
    required String label,
    String? gujaratiLabel,
    required T? value,
    required List<T> items,
    required ValueChanged<T?>? onChanged,
    String? hint,
    String Function(T)? display,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            GamEyebrow(label, fontSize: 10),
            if (gujaratiLabel != null) ...[
              const SizedBox(width: 6),
              Text(gujaratiLabel,
                  style: AppTextStyles.gujarati(context.clrInk3, size: 11)),
            ],
          ],
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<T>(
          value: value,
          isExpanded: true,
          decoration: _inputDecoration(hint: null),
          hint: hint != null
              ? Text(hint, style: AppTextStyles.bodyMedium(context.clrInk4))
              : null,
          icon: Icon(Icons.expand_more_rounded,
              color: context.clrInk3, size: 18),
          dropdownColor: context.clrPaper,
          style: AppTextStyles.bodyLarge(context.clrInk),
          onChanged: onChanged,
          items: items
              .map((item) => DropdownMenuItem<T>(
                    value: item,
                    child: Text(
                      display != null ? display(item) : item.toString(),
                      style: AppTextStyles.bodyMedium(context.clrInk),
                    ),
                  ))
              .toList(),
        ),
      ],
    );
  }
}
