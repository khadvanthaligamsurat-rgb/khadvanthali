import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/app_colors.dart';
import '../../config/app_spacing.dart';
import '../../config/app_text_styles.dart';
import '../../utils/responsive.dart';
import '../../models/enums.dart';
import '../../models/family_model.dart';
import '../../models/surname_model.dart';
import '../../models/village_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/family_provider.dart';
import '../../providers/file_upload_provider.dart';
import '../../providers/surname_provider.dart';
import '../../providers/village_provider.dart';
import '../../widgets/aangan/aangan.dart';
import '../../widgets/surname_picker.dart';
import '../../widgets/village_picker.dart';

/// Multi-step family head registration / edit form
class FamilyHeadFormScreen extends StatefulWidget {
  final FamilyModel? editFamily;

  const FamilyHeadFormScreen({super.key, this.editFamily});

  @override
  State<FamilyHeadFormScreen> createState() => _FamilyHeadFormScreenState();
}

class _FamilyHeadFormScreenState extends State<FamilyHeadFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pageController = PageController();
  int _currentPage = 0;
  static const int _totalPages = 3;

  // ── Page 1: Identity ──────────────────────────────────────────────
  SurnameModel? _selectedSurname;
  final _fatherNameCtrl = TextEditingController();
  final _firstNameCtrl  = TextEditingController();
  FamilyPosition? _familyPosition;
  String? _gender;
  DateTime? _dateOfBirth;
  final _dobCtrl = TextEditingController();
  BloodGroup? _bloodGroup;
  MaritalStatus? _maritalStatus;
  final _mobileCtrl = TextEditingController();

  // ── Page 2: Village + Address ─────────────────────────────────────
  VillageModel? _selectedVillage;
  final _addressLine1Ctrl = TextEditingController();
  final _cityCtrl         = TextEditingController();
  final _stateCtrl        = TextEditingController();
  final _countryCtrl      = TextEditingController(text: 'India');
  final _postalCtrl       = TextEditingController();

  // ── Page 3: Profile Image ─────────────────────────────────────────
  Uint8List? _imageBytes;
  String?    _imageName;
  String?    _existingImageUrl;
  bool _isSubmitting = false;

  bool get _isEditing => widget.editFamily != null;

  @override
  void initState() {
    super.initState();
    if (widget.editFamily != null) {
      final ef = widget.editFamily!;
      _fatherNameCtrl.text = ef.fatherName;
      _firstNameCtrl.text  = ef.firstName;
      _gender              = ef.gender;
      _dateOfBirth         = ef.dateOfBirth;
      _dobCtrl.text        = DateFormat('dd/MM/yyyy').format(ef.dateOfBirth);
      _bloodGroup          = ef.bloodGroup;
      _maritalStatus       = ef.maritalStatus;
      _mobileCtrl.text     = ef.mobileNumber;
      _addressLine1Ctrl.text = ef.addressLine1 ?? '';
      _cityCtrl.text       = ef.city;
      _stateCtrl.text      = ef.state;
      _countryCtrl.text    = ef.country;
      _postalCtrl.text     = ef.pincode;
      _familyPosition      = ef.familyPosition;
      _existingImageUrl    = ef.profileImageUrl;
    } else {
      _cityCtrl.text = 'Surat';
      _stateCtrl.text = 'Gujarat';
    }
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.read<SurnameProvider>().loadSurnames();
      await context.read<VillageProvider>().loadVillages();
      if (widget.editFamily == null && mounted) {
        final villages = context.read<VillageProvider>().villages;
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

  @override
  void dispose() {
    _pageController.dispose();
    _fatherNameCtrl.dispose();
    _firstNameCtrl.dispose();
    _dobCtrl.dispose();
    _mobileCtrl.dispose();
    _addressLine1Ctrl.dispose();
    _cityCtrl.dispose();
    _stateCtrl.dispose();
    _countryCtrl.dispose();
    _postalCtrl.dispose();
    super.dispose();
  }

  // ── Validation ────────────────────────────────────────────────────

  bool _validatePage0() {
    if (!_formKey.currentState!.validate()) return false;
    if (_selectedSurname == null && widget.editFamily?.surnameId == null) {
      _showError('Please select a surname');
      return false;
    }
    if (_familyPosition == null) {
      _showError('Please select your position in the family');
      return false;
    }
    if (_gender == null) {
      _showError('Please select your gender');
      return false;
    }
    if (_dateOfBirth == null) {
      _showError('Please select your date of birth');
      return false;
    }
    if (_maritalStatus == null) {
      _showError('Please select your marital status');
      return false;
    }
    return true;
  }

  bool _validatePage1() {
    return _formKey.currentState!.validate();
  }

  void _nextPage() {
    bool valid = false;
    switch (_currentPage) {
      case 0:
        valid = _validatePage0();
      case 1:
        valid = _validatePage1();
      default:
        valid = true;
    }
    if (!valid) return;

    _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _previousPage() {
    _pageController.previousPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: AppTextStyles.bodyMedium(Colors.white)),
      backgroundColor: AppColors.error,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: AppRadii.card),
    ));
  }

  void _showSuccess(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: AppTextStyles.bodyMedium(Colors.white)),
      backgroundColor: AppColors.mehndi,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: AppRadii.card),
    ));
  }

  // ── Image picker ──────────────────────────────────────────────────

  Future<void> _pickImage() async {
    final XFile? img = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 85,
    );
    if (img != null) {
      final bytes = await img.readAsBytes();
      setState(() {
        _imageBytes = bytes;
        _imageName  = img.name;
      });
    }
  }

  // ── Date picker ───────────────────────────────────────────────────

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? DateTime(1990),
      firstDate: DateTime(1930),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.saffron500),
        ),
        child: child!,
      ),
    );
    if (d != null) {
      setState(() {
        _dateOfBirth = d;
        _dobCtrl.text = DateFormat('dd/MM/yyyy').format(d);
      });
    }
  }

  // ── Submit ────────────────────────────────────────────────────────

  Future<void> _submit() async {
    if (_isSubmitting) return;
    if (!_validatePage0()) return;
    if (!_validatePage1()) return;

    setState(() => _isSubmitting = true);

    try {
      final auth        = context.read<AuthProvider>();
      final familyProv  = context.read<FamilyProvider>();
      final fileUpload  = context.read<FileUploadProvider>();

      String? imageUrl = _isEditing ? widget.editFamily?.profileImageUrl : null;
      if (_imageBytes != null && _imageName != null) {
        imageUrl = await fileUpload.uploadProfileImage(
          userId: auth.currentUser!.id,
          fileBytes: _imageBytes!,
          fileName: _imageName!,
        );
      }

      final surnameId   = _selectedSurname?.id   ?? widget.editFamily?.surnameId;
      final surnameText = _selectedSurname?.nameEn ?? widget.editFamily?.surnameText ?? '';
      final villageId   = _selectedVillage?.id   ?? widget.editFamily?.villageId;
      final villageText = _selectedVillage?.nameEn ?? widget.editFamily?.villageText;

      final addressLine = _addressLine1Ctrl.text.trim();
      final data = {
        'user_id':         widget.editFamily?.userId ?? auth.currentUser!.id,
        'first_name':      _firstNameCtrl.text.trim(),
        'father_name':     _fatherNameCtrl.text.trim(),
        'surname_id':      surnameId,
        'surname_text':    surnameText,
        'full_name':       '$surnameText ${_firstNameCtrl.text.trim()}',
        'family_position': _familyPosition!.value,
        'gender':          _gender!,
        'date_of_birth':   _dateOfBirth!.toIso8601String().split('T')[0],
        'blood_group':     _bloodGroup?.value,
        'marital_status':  _maritalStatus!.value,
        'mobile_number':   _mobileCtrl.text.trim(),
        'village_id':      villageId,
        'village_text':    villageText,
        'native_village':  villageText ?? '',  // legacy NOT NULL column
        'address':         addressLine,        // legacy NOT NULL column
        'address_line1':   addressLine,
        'city':            _cityCtrl.text.trim(),
        'state':           _stateCtrl.text.trim(),
        'country':         _countryCtrl.text.trim(),
        'pincode':         _postalCtrl.text.trim(),
        'profile_image_url': imageUrl,
      };

      final ok = await familyProv.createOrUpdateFamily(data);
      if (!mounted) return;

      if (!ok) {
        _showError(
            '${_isEditing ? 'Update' : 'Registration'} failed: ${familyProv.error ?? "Unknown error"}');
        setState(() => _isSubmitting = false);
        return;
      }

      if (_isEditing) {
        await auth.refreshUser();
        if (!mounted) return;
        _showSuccess('Profile updated successfully!');
        Navigator.pop(context, true);
        return;
      }

      final headMember = {
        'family_head_id':  auth.currentUser!.id,
        'first_name':      _firstNameCtrl.text.trim(),
        'father_name':     _fatherNameCtrl.text.trim(),
        'surname_id':      surnameId,
        'surname_text':    surnameText,
        'surname':         surnameText,
        'relationship':    'Self',
        'family_position': _familyPosition!.value,
        'email':           auth.currentUser!.email,
        'mobile_number':   _mobileCtrl.text.trim(),
        'gender':          _gender!,
        'date_of_birth':   _dateOfBirth!.toIso8601String().split('T')[0],
        'blood_group':     _bloodGroup?.value,
        'marital_status':  _maritalStatus!.value,
        'village_id':      villageId,
        'village_text':    villageText,
        'profile_image_url': imageUrl,
      };

      final memberOk = await familyProv.addFamilyMember(headMember);
      if (!memberOk) {
        _showError(
            'Failed to create member record: ${familyProv.error ?? "Unknown error"}');
        setState(() => _isSubmitting = false);
        return;
      }

      await auth.refreshUser();
      if (!mounted) return;
      _showSuccess('Registration completed!');
    } catch (e) {
      _showError('An unexpected error occurred: $e');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  // ── Build ─────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.clrParchment,
      appBar: AppBar(
        backgroundColor: context.clrParchment,
        foregroundColor: context.clrInk,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        automaticallyImplyLeading: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('ઘરના', style: AppTextStyles.gujarati(AppColors.saffron600, size: 9).copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.3)),
            Text('Family Setup', style: AppTextStyles.title(context.clrInk).copyWith(fontWeight: FontWeight.w700, fontSize: 17)),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: context.clrBorder),
        ),
      
        actions: [const GamThemeToggle()],),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (i) => setState(() => _currentPage = i),
                  children: [
                    _buildPage0Identity(),
                    _buildPage1Address(),
                    _buildPage2Photo(),
                  ],
                ),
              ),
              _buildNavBar(),
            ],
          ),
        ),
      ),
    );
  }

  // ── Header with step indicator ────────────────────────────────────

  Widget _buildHeader() {
    const titles    = ['Identity', 'Village & Address', 'Profile Photo'];
    const subtitles = [
      'Tell us about yourself',
      'Where is your home?',
      'Add a face to the profile',
    ];

    return Container(
      color: context.clrParchment,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GamToran(),
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.s6, AppSpacing.s4, AppSpacing.s6, AppSpacing.s4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GamEyebrow('Step ${_currentPage + 1} of $_totalPages'),
                      const SizedBox(height: AppSpacing.s1),
                      Text(
                        titles[_currentPage],
                        style: AppTextStyles.headline(context.clrInk),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitles[_currentPage],
                        style: AppTextStyles.bodySmall(context.clrInk3),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.s4),
                // Step dots
                Column(
                  children: [
                    const SizedBox(height: AppSpacing.s2),
                    Row(
                      children: List.generate(_totalPages, (i) {
                        final active = i == _currentPage;
                        final done = i < _currentPage;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 280),
                          margin: const EdgeInsets.only(left: 5),
                          width: active ? 22 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: done
                                ? AppColors.saffron300
                                : active
                                    ? AppColors.saffron500
                                    : context.clrBorder,
                            borderRadius: AppRadii.chip,
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ],
            ),
          ),
          GamDottedDivider(
            padding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }

  // ─── Page 0: Identity ────────────────────────────────────────────

  Widget _buildPage0Identity() {
    final hPad = Responsive.horizontalPadding(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(hPad, AppSpacing.s5, hPad, AppSpacing.s8),
      child: ContentConstraint(
        maxWidth: kFormContentWidth,
        child: GamCard(
          surface: GamSurface.paper,
          padding: const EdgeInsets.all(AppSpacing.s5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SurnamePicker(
                label: 'Surname (અટક) *',
                selectedSurnameId:
                    _selectedSurname?.id ?? widget.editFamily?.surnameId,
                initialText: _selectedSurname?.nameEn ??
                    widget.editFamily?.surnameText,
                onChanged: (s) => setState(() => _selectedSurname = s),
              ),
              const SizedBox(height: AppSpacing.s4),
              _buildFormField(
                label: 'Father\'s Name',
                gujaratiLabel: 'પિતાનું નામ',
                controller: _fatherNameCtrl,
                hint: 'Enter father\'s name',
                validator: (v) =>
                    (v == null || v.trim().isEmpty)
                        ? 'Father\'s name is required'
                        : null,
              ),
              const SizedBox(height: AppSpacing.s4),
              _buildFormField(
                label: 'Your Name',
                gujaratiLabel: 'તમારું નામ',
                controller: _firstNameCtrl,
                hint: 'Enter your first name',
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Name is required' : null,
              ),
              const SizedBox(height: AppSpacing.s4),
              _buildDropdown<FamilyPosition>(
                label: 'Your Position in Family',
                gujaratiLabel: 'કુટુંબમાં સ્થાન',
                value: _familyPosition,
                hint: 'Select position',
                items: FamilyPosition.values,
                display: (p) => p.label,
                onChanged: (v) => setState(() => _familyPosition = v),
              ),
              const SizedBox(height: AppSpacing.s4),
              _buildDropdown<String>(
                label: 'Gender',
                gujaratiLabel: 'જાતિ',
                value: _gender,
                hint: 'Select gender',
                items: const ['Male', 'Female'],
                display: (g) => g == 'Male' ? 'Male · પુરૂષ' : 'Female · સ્ત્રી',
                onChanged: (v) => setState(() => _gender = v),
              ),
              const SizedBox(height: AppSpacing.s4),
              _buildDateFormField(),
              const SizedBox(height: AppSpacing.s4),
              _buildDropdown<BloodGroup>(
                label: 'Blood Group',
                gujaratiLabel: 'લોહીનો ગ્રૂપ',
                value: _bloodGroup,
                hint: 'Select blood group',
                items: BloodGroup.values,
                display: (b) => b.value,
                onChanged: (v) => setState(() => _bloodGroup = v),
              ),
              const SizedBox(height: AppSpacing.s4),
              _buildDropdown<MaritalStatus>(
                label: 'Marital Status',
                gujaratiLabel: 'વૈવાહિક સ્થિતિ',
                value: _maritalStatus,
                hint: 'Select status',
                items: MaritalStatus.values,
                display: (s) => s.displayName,
                onChanged: (v) => setState(() => _maritalStatus = v),
              ),
              if (_maritalStatus == MaritalStatus.married) ...[
                const SizedBox(height: AppSpacing.s3),
                _buildInfoBox(
                  'After registration you will be asked to add your spouse\'s details.',
                  icon: Icons.favorite_rounded,
                  color: AppColors.sindoor,
                  bgColor: AppColors.sindoorSoft,
                ),
              ],
              const SizedBox(height: AppSpacing.s4),
              _buildFormField(
                label: 'Mobile Number',
                gujaratiLabel: 'મોબાઈલ નંબર',
                controller: _mobileCtrl,
                hint: '10-digit number',
                prefix: Text('+91 ',
                    style: AppTextStyles.bodyMedium(context.clrInk2)
                        .copyWith(fontWeight: FontWeight.w700)),
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Mobile number is required';
                  if (v.length != 10) return 'Enter valid 10-digit number';
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Page 1: Address + Village ───────────────────────────────────

  Widget _buildPage1Address() {
    final hPad = Responsive.horizontalPadding(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(hPad, AppSpacing.s5, hPad, AppSpacing.s8),
      child: ContentConstraint(
        maxWidth: kFormContentWidth,
        child: GamCard(
          surface: GamSurface.paper,
          padding: const EdgeInsets.all(AppSpacing.s5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              VillagePicker(
                label: 'Native Village (વતન) *',
                selectedVillageId:
                    _selectedVillage?.id ?? widget.editFamily?.villageId,
                initialText: _selectedVillage?.nameEn ??
                    widget.editFamily?.villageText,
                onChanged: (v) => setState(() => _selectedVillage = v),
              ),
              const SizedBox(height: AppSpacing.s4),
              _buildFormField(
                label: 'Address Line 1',
                gujaratiLabel: 'સરનામું',
                controller: _addressLine1Ctrl,
                hint: 'House no., street, area…',
                maxLines: 2,
                validator: (v) =>
                    (v == null || v.trim().isEmpty)
                        ? 'Address is required'
                        : null,
              ),
              const SizedBox(height: AppSpacing.s4),
              _buildFormField(
                label: 'City',
                gujaratiLabel: 'શહેર',
                controller: _cityCtrl,
                hint: 'e.g. Ahmedabad',
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'City is required' : null,
              ),
              const SizedBox(height: AppSpacing.s4),
              _buildFormField(
                label: 'State',
                gujaratiLabel: 'રાજ્ય',
                controller: _stateCtrl,
                hint: 'e.g. Gujarat',
                validator: (v) =>
                    (v == null || v.trim().isEmpty)
                        ? 'State is required'
                        : null,
              ),
              const SizedBox(height: AppSpacing.s4),
              _buildFormField(
                label: 'Country',
                gujaratiLabel: 'દેશ',
                controller: _countryCtrl,
                hint: 'e.g. India',
                validator: (v) =>
                    (v == null || v.trim().isEmpty)
                        ? 'Country is required'
                        : null,
              ),
              const SizedBox(height: AppSpacing.s4),
              _buildFormField(
                label: 'Postal Code',
                gujaratiLabel: 'પોસ્ટ કોડ',
                controller: _postalCtrl,
                hint: '6-digit pincode',
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Postal code is required';
                  if (v.length != 6) return 'Enter valid 6-digit pincode';
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Page 2: Profile photo ────────────────────────────────────────

  Widget _buildPage2Photo() {
    final hPad = Responsive.horizontalPadding(context);
    final surnameText =
        _selectedSurname?.nameEn ?? widget.editFamily?.surnameText ?? '';
    final fullName = surnameText.isNotEmpty && _firstNameCtrl.text.isNotEmpty
        ? '$surnameText ${_fatherNameCtrl.text.trim()} ${_firstNameCtrl.text.trim()}'
        : '—';

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(hPad, AppSpacing.s5, hPad, AppSpacing.s8),
      child: ContentConstraint(
        maxWidth: kFormContentWidth,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GamCard(
              surface: GamSurface.paper,
              padding: const EdgeInsets.all(AppSpacing.s5),
              child: Column(
                children: [
                  Text(
                    'Add a photo to personalise your profile. You can skip this.',
                    style: AppTextStyles.bodySmall(context.clrInk3),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.s6),
                  Center(
                    child: GestureDetector(
                      onTap: _pickImage,
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          Container(
                            width: 140,
                            height: 140,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: context.clrSand50,
                              border: Border.all(
                                color: AppColors.saffron500.withValues(alpha: 0.5),
                                width: 3,
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: _imageBytes != null
                                ? Image.memory(_imageBytes!, fit: BoxFit.cover)
                                : _existingImageUrl != null
                                    ? Image.network(_existingImageUrl!,
                                        fit: BoxFit.cover)
                                    : Icon(Icons.person_rounded,
                                        size: 64, color: context.clrInk4),
                          ),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.saffron500,
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: context.clrParchment, width: 2),
                            ),
                            child: const Icon(Icons.camera_alt_rounded,
                                color: Colors.white, size: 16),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s3),
                  Text(
                    (_imageBytes == null && _existingImageUrl == null)
                        ? 'Tap to upload photo'
                        : 'Tap to change photo',
                    style: AppTextStyles.bodySmall(AppColors.saffron500)
                        .copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s5),
            // Summary card
            GamCard(
              surface: GamSurface.sand,
              padding: const EdgeInsets.all(AppSpacing.s5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GamEyebrow('Registration Summary'),
                  const SizedBox(height: AppSpacing.s3),
                  GamDottedDivider(padding: const EdgeInsets.only(bottom: AppSpacing.s3)),
                  _summaryRow('Full Name', fullName),
                  _summaryRow('Family Position', _familyPosition?.label ?? '—'),
                  _summaryRow('Gender', _gender ?? '—'),
                  _summaryRow('Marital Status', _maritalStatus?.displayName ?? '—'),
                  _summaryRow(
                      'Village',
                      _selectedVillage?.nameEn ??
                          widget.editFamily?.villageText ??
                          '—'),
                  _summaryRow(
                      'City',
                      _cityCtrl.text.trim().isEmpty
                          ? '—'
                          : _cityCtrl.text.trim()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s1),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(label, style: AppTextStyles.bodySmall(context.clrInk4)),
          ),
          Expanded(
            flex: 3,
            child: Text(value,
                style: AppTextStyles.bodyMedium(context.clrInk)
                    .copyWith(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  // ─── Nav bar ──────────────────────────────────────────────────────

  Widget _buildNavBar() {
    final isLast = _currentPage == _totalPages - 1;

    return Container(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.s6, AppSpacing.s3, AppSpacing.s6, AppSpacing.s6),
      decoration: BoxDecoration(
        color: context.clrParchment,
        border: Border(
          top: BorderSide(color: context.clrBorder, width: 1),
        ),
      ),
      child: Row(
        children: [
          if (_currentPage > 0) ...[
            Expanded(
              child: GamButton(
                'Back',
                variant: GamButtonStyle.secondary,
                size: GamButtonSize.large,
                icon: Icons.arrow_back_rounded,
                fullWidth: true,
                onPressed: _previousPage,
              ),
            ),
            const SizedBox(width: AppSpacing.s3),
          ],
          Expanded(
            flex: 2,
            child: Consumer2<FamilyProvider, FileUploadProvider>(
              builder: (_, fp, fu, _) {
                final loading = fp.isLoading || fu.isUploading || _isSubmitting;
                return GamButton(
                  isLast
                      ? (_isEditing ? 'Save Changes' : 'Complete Registration')
                      : 'Continue',
                  size: GamButtonSize.large,
                  fullWidth: true,
                  isLoading: loading,
                  trailing: isLast
                      ? Icons.check_circle_rounded
                      : Icons.arrow_forward_rounded,
                  onPressed: loading ? null : (isLast ? _submit : _nextPage),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ─── Shared form field helpers ────────────────────────────────────

  Widget _buildFormField({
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
              hint: hint, prefix: prefix, suffix: suffix),
        ),
      ],
    );
  }

  Widget _buildDateFormField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            GamEyebrow('Date of Birth', fontSize: 10),
            const SizedBox(width: 6),
            Text('જન્મ તારીખ',
                style: AppTextStyles.gujarati(context.clrInk3, size: 11)),
          ],
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: _dobCtrl,
          readOnly: true,
          onTap: _pickDate,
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
        borderSide:
            const BorderSide(color: AppColors.saffron500, width: 1.5),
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
    required String hint,
    required List<T> items,
    required String Function(T) display,
    required ValueChanged<T?> onChanged,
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
          initialValue: value,
          decoration: _inputDecoration(hint: null),
          hint: Text(hint, style: AppTextStyles.bodyMedium(context.clrInk4)),
          isExpanded: true,
          icon: Icon(Icons.expand_more_rounded,
              color: context.clrInk3, size: 18),
          dropdownColor: context.clrPaper,
          style: AppTextStyles.bodyLarge(context.clrInk),
          items: items
              .map((item) => DropdownMenuItem<T>(
                    value: item,
                    child: Text(display(item),
                        style: AppTextStyles.bodyMedium(context.clrInk),
                        overflow: TextOverflow.ellipsis),
                  ))
              .toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildInfoBox(String msg,
      {IconData? icon, Color? color, Color? bgColor}) {
    final c = color ?? AppColors.saffron500;
    final bg = bgColor ?? AppColors.saffron50;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadii.card,
        border: Border.all(color: c.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon ?? Icons.info_outline_rounded, color: c, size: 16),
          const SizedBox(width: AppSpacing.s2),
          Expanded(
            child: Text(msg,
                style: AppTextStyles.bodySmall(context.clrInk2)),
          ),
        ],
      ),
    );
  }
}
