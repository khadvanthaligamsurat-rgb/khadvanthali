import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import 'dart:typed_data';
import '../../config/app_colors.dart';
import '../../config/app_spacing.dart';
import '../../config/app_text_styles.dart';
import '../../models/result_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/result_provider.dart';
import '../../providers/family_provider.dart';
import '../../models/family_member_model.dart';
import '../../services/ai_extraction_service.dart';
import '../../widgets/aangan/aangan.dart';

class UploadResultScreen extends StatefulWidget {
  const UploadResultScreen({super.key});

  @override
  State<UploadResultScreen> createState() => _UploadResultScreenState();
}

class _UploadResultScreenState extends State<UploadResultScreen> {
  int _step = 0;
  XFile? _pickedImage;
  Uint8List? _pickedImageBytes;
  bool _extracting = false;

  final _nameController = TextEditingController();
  final _schoolController = TextEditingController();
  String _standard = '10th SSC';
  int _year = DateTime.now().year;
  bool _isPublic = true;
  final List<_SubjectRow> _subjectRows = [];
  bool _saving = false;

  String? _selectedStudentUserId;
  bool _loadingFamily = false;
  List<FamilyMemberModel> _familyMembers = [];

  @override
  void initState() {
    super.initState();
    _loadFamilyMembers();
  }

  Future<void> _loadFamilyMembers() async {
    if (!mounted) return;
    setState(() => _loadingFamily = true);
    try {
      final authProvider = context.read<AuthProvider>();
      final user = authProvider.currentUser;
      if (user != null) {
        final familyProvider = context.read<FamilyProvider>();
        await familyProvider.loadFamilyByUserId(user.id);
        if (familyProvider.currentFamily != null) {
          await familyProvider.loadFamilyMembers(familyProvider.currentFamily!.userId);
          if (mounted) {
            setState(() {
              _familyMembers = familyProvider.familyMembers;
            });
          }
        }
      }
    } catch (e) {
      debugPrint('Error loading family members: $e');
    } finally {
      if (mounted) {
        setState(() => _loadingFamily = false);
      }
    }
  }



  static const _standardOptions = [
    '1st', '2nd', '3rd', '4th', '5th', '6th', '7th', '8th', '9th',
    '10th SSC', '11th', '12th HSC',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _schoolController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final picked =
        await picker.pickImage(source: source, imageQuality: 85);
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    setState(() {
      _pickedImage = picked;
      _pickedImageBytes = bytes;
    });
  }

  Future<void> _extractAndProceed() async {
    if (_pickedImage == null) {
      setState(() => _step = 1);
      return;
    }
    setState(() => _extracting = true);

    try {
      final extracted =
          await AiExtractionService.extractFromImage(_pickedImage!);
      if (!mounted) return;

      _nameController.text = (extracted['studentName'] as String?) ?? '';
      _schoolController.text = (extracted['schoolName'] as String?) ?? '';
      const validStandards = [
        '1st', '2nd', '3rd', '4th', '5th', '6th', '7th', '8th', '9th',
        '10th SSC', '11th', '12th HSC',
      ];
      final extractedStd = extracted['standard'] as String?;
      if (extractedStd != null && validStandards.contains(extractedStd)) {
        _standard = extractedStd;
      }
      final extractedYear = extracted['year'];
      if (extractedYear is int &&
          extractedYear >= 2000 &&
          extractedYear <= DateTime.now().year) {
        _year = extractedYear;
      }
      final rawSubjects = extracted['subjects'];
      if (rawSubjects is List) {
        _subjectRows.clear();
        for (final s in rawSubjects) {
          if (s is Map<String, dynamic>) {
            final row = _SubjectRow();
            row.subjectController.text = (s['subject'] as String?) ?? '';
            final obtained = s['marks_obtained'];
            final total = s['total_marks'];
            if (obtained != null) row.obtainedController.text = '$obtained';
            if (total != null) row.totalController.text = '$total';
            _subjectRows.add(row);
          }
        }
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('AI extraction failed: $e\n\nYou can fill in the details manually.'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 5),
        ),
      );
    }

    if (!mounted) return;
    setState(() {
      _extracting = false;
      _step = 1;
    });
  }

  Future<void> _submit() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter student name'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    final userId = context.read<AuthProvider>().currentUser!.id;
    setState(() => _saving = true);

    final subjects = _subjectRows
        .where((r) => r.subjectController.text.trim().isNotEmpty)
        .map((r) {
          final obtained = int.tryParse(r.obtainedController.text);
          final total = int.tryParse(r.totalController.text);
          return SubjectResult(
            subject: r.subjectController.text.trim(),
            marksObtained: obtained,
            totalMarks: total,
          );
        })
        .toList();

    double? totalPct;
    if (subjects.isNotEmpty) {
      final valid = subjects
          .where((s) =>
              s.marksObtained != null &&
              s.totalMarks != null &&
              s.totalMarks! > 0)
          .toList();
      if (valid.isNotEmpty) {
        final sumObtained =
            valid.fold<int>(0, (sum, s) => sum + s.marksObtained!);
        final sumTotal =
            valid.fold<int>(0, (sum, s) => sum + s.totalMarks!);
        if (sumTotal > 0) totalPct = (sumObtained / sumTotal) * 100;
      }
    }

    final now = DateTime.now();
    final result = ResultModel(
      id: const Uuid().v4(),
      studentName: _nameController.text.trim(),
      studentUserId: _selectedStudentUserId,
      standard: _standard,
      year: _year,
      schoolName: _schoolController.text.trim().isEmpty
          ? null
          : _schoolController.text.trim(),
      subjects: subjects,
      percentage: totalPct,
      isPublic: _isPublic,
      uploadedById: userId,
      createdAt: now,
      updatedAt: now,
    );

    if (!mounted) return;
    final provider = context.read<ResultProvider>();
    await provider.uploadResult(result);
    if (!mounted) return;
    setState(() => _saving = false);

    final uploadError = provider.error;
    if (uploadError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save result: $uploadError'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 5),
        ),
      );
      return;
    }
    Navigator.pop(context);
  }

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
        leading: _step == 1
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded,
                    size: 20, color: AppColors.saffron600),
                onPressed: () => setState(() => _step = 0),
              )
            : IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded,
                    size: 20, color: AppColors.saffron600),
                onPressed: () => Navigator.pop(context),
              ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('ચઢાવો', style: AppTextStyles.gujarati(AppColors.saffron600, size: 9).copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.3)),
            Text('Upload Result', style: AppTextStyles.title(context.clrInk).copyWith(fontWeight: FontWeight.w700, fontSize: 17)),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: context.clrBorder),
        ),
      
        actions: [const GamThemeToggle()],),
      body: _step == 0 ? _buildStep1() : _buildStep2(),
    );
  }

  Widget _buildStep1() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.s6),
      child: Column(
        children: [
          _buildStepIndicator(),
          const SizedBox(height: AppSpacing.s8),
          GestureDetector(
            onTap: _showImageSourceSheet,
            child: GamCard(
              surface: GamSurface.paper,
              elevation: 1,
              padding: EdgeInsets.zero,
              child: SizedBox(
                width: double.infinity,
                height: 220,
                child: _pickedImageBytes != null
                    ? ClipRRect(
                        borderRadius: AppRadii.card,
                        child: Image.memory(_pickedImageBytes!, fit: BoxFit.cover),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_photo_alternate_rounded,
                              size: 48, color: context.clrInk4),
                          const SizedBox(height: AppSpacing.s3),
                          Text('Tap to add result image',
                              style: AppTextStyles.bodyLarge(context.clrInk3)),
                          const SizedBox(height: 4),
                          Text('Camera or Gallery',
                              style:
                                  AppTextStyles.bodySmall(context.clrInk4)),
                        ],
                      ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s6),
          GamButton(
            _extracting ? 'Extracting…' : 'Extract with AI & Continue',
            variant: GamButtonStyle.primary,
            size: GamButtonSize.large,
            fullWidth: true,
            isLoading: _extracting,
            icon: Icons.auto_awesome_rounded,
            onPressed: _extracting ? null : _extractAndProceed,
          ),
          const SizedBox(height: AppSpacing.s3),
          GamButton(
            'Skip — Fill manually',
            variant: GamButtonStyle.ghost,
            fullWidth: true,
            onPressed: () => setState(() => _step = 1),
          ),
        ],
      ),
    );
  }

  Widget _buildStep2() {
    final years = List.generate(
        DateTime.now().year - 1999, (i) => DateTime.now().year - i);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.s6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepIndicator(),
          const SizedBox(height: AppSpacing.s6),
          GamEyebrow('Student Information'),
          const SizedBox(height: AppSpacing.s3),
          GamCard(
            surface: GamSurface.paper,
            elevation: 1,
            child: Column(
              children: [
                if (_loadingFamily)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8.0),
                    child: Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.saffron500,
                      ),
                    ),
                  )
                else if (_familyMembers.isNotEmpty) ...[
                  _buildDropdown<String?>(
                    label: 'Link to Family Member',
                    value: _selectedStudentUserId,
                    items: [
                      null,
                      ..._familyMembers.map((m) => m.userId).where((id) => id != null),
                    ],
                    itemLabel: (id) {
                      if (id == null) return 'Someone else (Manual Entry)';
                      final member = _familyMembers.firstWhere((m) => m.userId == id);
                      return '${member.fullName} (${member.relationship})';
                    },
                    onChanged: (id) {
                      setState(() {
                        _selectedStudentUserId = id;
                        if (id != null) {
                          final member = _familyMembers.firstWhere((m) => m.userId == id);
                          _nameController.text = member.fullName;
                        } else {
                          _nameController.text = '';
                        }
                      });
                    },
                  ),
                  const SizedBox(height: AppSpacing.s4),
                ],
                GamInput(
                  label: 'Student Name *',
                  controller: _nameController,
                  hint: 'Full name',
                  prefixIcon: Icons.person_rounded,
                ),
                const SizedBox(height: AppSpacing.s4),
                GamInput(
                  label: 'School Name (optional)',
                  controller: _schoolController,
                  hint: 'School or institution',
                  prefixIcon: Icons.school_rounded,
                ),
                const SizedBox(height: AppSpacing.s4),
                Row(
                  children: [
                    Expanded(
                      child: _buildDropdown<String>(
                        label: 'Standard',
                        value: _standard,
                        items: _standardOptions,
                        itemLabel: (s) => s,
                        onChanged: (v) =>
                            setState(() => _standard = v!),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s3),
                    Expanded(
                      child: _buildDropdown<int>(
                        label: 'Year',
                        value: _year,
                        items: years,
                        itemLabel: (y) => '$y',
                        onChanged: (v) =>
                            setState(() => _year = v!),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s6),
          GamEyebrow('Subjects'),
          const SizedBox(height: AppSpacing.s3),
          GamCard(
            surface: GamSurface.paper,
            elevation: 1,
            child: Column(
              children: [
                ..._subjectRows.asMap().entries.map(
                    (e) => _buildSubjectRow(e.key, e.value)),
                TextButton.icon(
                  onPressed: () =>
                      setState(() => _subjectRows.add(_SubjectRow())),
                  icon: const Icon(Icons.add_rounded,
                      size: 16, color: AppColors.primary),
                  label: Text('Add Subject',
                      style: AppTextStyles.bodyMedium(AppColors.primary)
                          .copyWith(fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s4),
          GamCard(
            surface: GamSurface.paper,
            elevation: 1,
            child: Row(
              children: [
                Switch(
                  value: _isPublic,
                  onChanged: (v) => setState(() => _isPublic = v),
                  activeThumbColor: AppColors.primary,
                ),
                const SizedBox(width: AppSpacing.s2),
                Text('Make result public',
                    style: AppTextStyles.bodyLarge(context.clrInk)),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s6),
          GamButton(
            'Submit Result',
            variant: GamButtonStyle.primary,
            size: GamButtonSize.large,
            fullWidth: true,
            isLoading: _saving,
            onPressed: _saving ? null : _submit,
          ),
          const SizedBox(height: AppSpacing.s12),
        ],
      ),
    );
  }

  Widget _buildStepIndicator() {
    return Row(
      children: List.generate(2, (i) {
        final active = i <= _step;
        return Expanded(
          child: Container(
            margin: EdgeInsets.only(
                right: i == 0 ? 6 : 0, left: i == 1 ? 6 : 0),
            height: 4,
            decoration: BoxDecoration(
              color: active ? AppColors.primary : context.clrBorder,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildDropdown<T>({
    required String label,
    required T value,
    required List<T> items,
    required String Function(T) itemLabel,
    required ValueChanged<T?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s3),
      decoration: BoxDecoration(
        color: context.clrPaper,
        borderRadius: AppRadii.input,
        border: Border.all(color: context.clrBorder),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          style: AppTextStyles.bodyMedium(context.clrInk),
          hint: Text(label,
              style: AppTextStyles.bodyMedium(context.clrInk4)),
          items: items
              .map((item) => DropdownMenuItem<T>(
                    value: item,
                    child: Text(itemLabel(item)),
                  ))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildSubjectRow(int index, _SubjectRow row) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s2),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: _compactField(row.subjectController, 'Subject'),
          ),
          const SizedBox(width: AppSpacing.s2),
          Expanded(
            child: _compactField(row.obtainedController, 'Got',
                isNumber: true),
          ),
          const SizedBox(width: AppSpacing.s2),
          Expanded(
            child: _compactField(row.totalController, 'Max',
                isNumber: true),
          ),
          IconButton(
            icon: const Icon(Icons.remove_circle_outline_rounded,
                size: 18, color: AppColors.error),
            onPressed: () =>
                setState(() => _subjectRows.removeAt(index)),
          ),
        ],
      ),
    );
  }

  Widget _compactField(TextEditingController controller, String hint,
      {bool isNumber = false}) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : null,
      style: AppTextStyles.bodySmall(context.clrInk),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: AppTextStyles.bodySmall(context.clrInk4),
        filled: true,
        fillColor: context.clrPaper,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s3, vertical: 10),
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
              const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
    );
  }

  void _showImageSourceSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      backgroundColor: context.clrPaper,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: AppSpacing.s2),
            Container(
              width: 36,
              height: 3,
              decoration: BoxDecoration(
                color: context.clrBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: AppSpacing.s4),
            ListTile(
              leading: const Icon(Icons.camera_alt_rounded,
                  color: AppColors.primary),
              title: Text('Camera',
                  style: AppTextStyles.bodyLarge(context.clrInk)
                      .copyWith(fontWeight: FontWeight.w600)),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded,
                  color: AppColors.primary),
              title: Text('Gallery',
                  style: AppTextStyles.bodyLarge(context.clrInk)
                      .copyWith(fontWeight: FontWeight.w600)),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            const SizedBox(height: AppSpacing.s2),
          ],
        ),
      ),
    );
  }
}

class _SubjectRow {
  final subjectController = TextEditingController();
  final obtainedController = TextEditingController();
  final totalController = TextEditingController();
}
