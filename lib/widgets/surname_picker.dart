import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_colors.dart';
import '../config/app_text_styles.dart';
import '../config/app_spacing.dart';
import '../models/surname_model.dart';
import '../providers/surname_provider.dart';
import '../providers/auth_provider.dart';

class SurnamePicker extends StatefulWidget {
  final String? selectedSurnameId;
  final String? initialText;
  final ValueChanged<SurnameModel?> onChanged;
  final String label;

  const SurnamePicker({
    super.key,
    this.selectedSurnameId,
    this.initialText,
    required this.onChanged,
    this.label = 'Surname',
  });

  @override
  State<SurnamePicker> createState() => _SurnamePickerState();
}

class _SurnamePickerState extends State<SurnamePicker> {
  SurnameModel? _selected;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = context.read<SurnameProvider>();
      if (provider.surnames.isEmpty) {
        await provider.loadSurnames();
      }
      _updateSelected();
    });
  }

  @override
  void didUpdateWidget(covariant SurnamePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedSurnameId != oldWidget.selectedSurnameId) {
      _updateSelected();
    }
  }

  void _updateSelected() {
    if (!mounted) return;
    final provider = context.read<SurnameProvider>();
    if (widget.selectedSurnameId != null && provider.surnames.isNotEmpty) {
      try {
        final found = provider.surnames.firstWhere((s) => s.id == widget.selectedSurnameId);
        setState(() {
          _selected = found;
        });
      } catch (_) {
        setState(() {
          _selected = null;
        });
      }
    } else if (widget.selectedSurnameId == null) {
      setState(() {
        _selected = null;
      });
    }
  }

  void _openPicker() async {
    final provider = context.read<SurnameProvider>();
    if (provider.surnames.isEmpty) await provider.loadSurnames();
    if (!mounted) return;

    final result = await showModalBottomSheet<dynamic>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.clrPaper,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => _SurnamePickerSheet(
        surnames: provider.surnames,
        selected: _selected,
        userId: context.read<AuthProvider>().currentUser?.id ?? '',
      ),
    );

    if (!mounted) return;

    if (result == 'request_sent') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Surname request sent to admin for review'),
          backgroundColor: AppColors.mehndi,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: AppRadii.card),
        ),
      );
    } else if (result is SurnameModel) {
      setState(() => _selected = result);
      widget.onChanged(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: AppTextStyles.eyebrow(context.clrInk3)),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _openPicker,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: context.clrSand50,
              borderRadius: AppRadii.input,
              border: Border.all(color: context.clrBorder, width: 1.5),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _selected?.nameEn ?? widget.initialText ?? 'Select surname',
                    style: AppTextStyles.bodyLarge(
                      _selected != null || widget.initialText != null
                          ? context.clrInk
                          : context.clrInk4,
                    ),
                  ),
                ),
                Icon(Icons.expand_more_rounded, color: context.clrInk3),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SurnamePickerSheet extends StatefulWidget {
  final List<SurnameModel> surnames;
  final SurnameModel? selected;
  final String userId;

  const _SurnamePickerSheet({
    required this.surnames,
    required this.selected,
    required this.userId,
  });

  @override
  State<_SurnamePickerSheet> createState() => _SurnamePickerSheetState();
}

class _SurnamePickerSheetState extends State<_SurnamePickerSheet> {
  final _searchController = TextEditingController();
  List<SurnameModel> _filtered = [];

  @override
  void initState() {
    super.initState();
    _filtered = widget.surnames;
    _searchController.addListener(() {
      final q = _searchController.text.toLowerCase();
      setState(() {
        _filtered = widget.surnames
            .where((s) => s.nameEn.toLowerCase().contains(q))
            .toList();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showRequestDialog() {
    final nameEnCtrl = TextEditingController();
    final nameGuCtrl = TextEditingController();
    String requestType = 'add_new';
    SurnameModel? existingSurname;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: context.clrPaper,
          shape: RoundedRectangleBorder(borderRadius: AppRadii.cardLarge),
          title: Text('Request Surname', style: AppTextStyles.headline(context.clrInk)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RadioGroup<String>(
                  groupValue: requestType,
                  onChanged: (v) => setDialogState(() => requestType = v!),
                  child: Column(
                    children: [
                      RadioListTile<String>(
                        title: Text('Add new surname', style: AppTextStyles.bodyMedium(context.clrInk)),
                        value: 'add_new',
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        activeColor: AppColors.saffron500,
                      ),
                      RadioListTile<String>(
                        title: Text('Correct existing surname', style: AppTextStyles.bodyMedium(context.clrInk)),
                        value: 'change_existing',
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        activeColor: AppColors.saffron500,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (requestType == 'change_existing') ...[
                  Text('Select surname to correct',
                      style: AppTextStyles.labelMedium(context.clrInk3)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<SurnameModel>(
                    initialValue: existingSurname,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(borderRadius: AppRadii.card),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                    items: widget.surnames
                        .map((s) => DropdownMenuItem(value: s, child: Text(s.nameEn)))
                        .toList(),
                    onChanged: (v) => setDialogState(() => existingSurname = v),
                  ),
                  const SizedBox(height: 12),
                ],
                TextField(
                  controller: nameEnCtrl,
                  decoration: InputDecoration(
                    labelText: 'Name (English) *',
                    border: OutlineInputBorder(borderRadius: AppRadii.card),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: nameGuCtrl,
                  decoration: InputDecoration(
                    labelText: 'Name (Gujarati)',
                    border: OutlineInputBorder(borderRadius: AppRadii.card),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Cancel', style: AppTextStyles.labelMedium(context.clrInk3)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.saffron500,
                shape: RoundedRectangleBorder(borderRadius: AppRadii.button),
              ),
              onPressed: () async {
                if (nameEnCtrl.text.trim().isEmpty) return;
                final surnameProvider = context.read<SurnameProvider>();
                await surnameProvider.submitRequest(
                  requestedByUserId: widget.userId,
                  requestType: requestType,
                  existingSurnameId: existingSurname?.id,
                  proposedNameEn: nameEnCtrl.text.trim(),
                  proposedNameGu: nameGuCtrl.text.trim().isEmpty
                      ? null
                      : nameGuCtrl.text.trim(),
                );
                if (ctx.mounted) Navigator.pop(ctx);
                if (mounted) Navigator.pop(context, 'request_sent');
              },
              child: const Text('Submit', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      builder: (_, scrollCtrl) => Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40, height: 4,
            decoration: BoxDecoration(
              color: context.clrBorder,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Text('Select Surname',
                style: AppTextStyles.headline(context.clrInk)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search surnames...',
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                border: OutlineInputBorder(
                  borderRadius: AppRadii.input,
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: context.clrSand50,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView(
              controller: scrollCtrl,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                ..._filtered.map((s) => ListTile(
                      title: Text(s.nameEn,
                          style: AppTextStyles.bodyMedium(context.clrInk)),
                      subtitle: s.nameGu != null
                          ? Text(s.nameGu!,
                              style: AppTextStyles.bodySmall(context.clrInk4))
                          : null,
                      leading: CircleAvatar(
                        backgroundColor: AppColors.saffron100,
                        child: Text(s.nameEn[0],
                            style: AppTextStyles.labelLarge(AppColors.saffron700)),
                      ),
                      trailing: widget.selected?.id == s.id
                          ? const Icon(Icons.check_circle_rounded,
                              color: AppColors.saffron500)
                          : null,
                      shape: RoundedRectangleBorder(borderRadius: AppRadii.card),
                      onTap: () => Navigator.pop(context, s),
                    )),
                Divider(color: context.clrBorder),
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.saffron100,
                    child: const Icon(Icons.add_rounded, color: AppColors.saffron600),
                  ),
                  title: Text('Request new surname',
                      style: AppTextStyles.labelLarge(AppColors.saffron600)),
                  subtitle: Text('Not in list? Ask admin to add it',
                      style: AppTextStyles.bodySmall(context.clrInk4)),
                  shape: RoundedRectangleBorder(borderRadius: AppRadii.card),
                  onTap: _showRequestDialog,
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
