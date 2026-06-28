import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_colors.dart';
import '../config/app_text_styles.dart';
import '../config/app_spacing.dart';
import '../models/village_model.dart';
import '../providers/village_provider.dart';
import '../providers/auth_provider.dart';

class VillagePicker extends StatefulWidget {
  final String? selectedVillageId;
  final String? initialText;
  final ValueChanged<VillageModel?> onChanged;
  final String label;

  const VillagePicker({
    super.key,
    this.selectedVillageId,
    this.initialText,
    required this.onChanged,
    this.label = 'Village',
  });

  @override
  State<VillagePicker> createState() => _VillagePickerState();
}

class _VillagePickerState extends State<VillagePicker> {
  VillageModel? _selected;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = context.read<VillageProvider>();
      if (provider.villages.isEmpty) {
        await provider.loadVillages();
      }
      _updateSelected();
    });
  }

  @override
  void didUpdateWidget(covariant VillagePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedVillageId != oldWidget.selectedVillageId) {
      _updateSelected();
    }
  }

  void _updateSelected() {
    if (!mounted) return;
    final provider = context.read<VillageProvider>();
    if (widget.selectedVillageId != null && provider.villages.isNotEmpty) {
      try {
        final found = provider.villages.firstWhere((v) => v.id == widget.selectedVillageId);
        setState(() {
          _selected = found;
        });
      } catch (_) {
        setState(() {
          _selected = null;
        });
      }
    } else if (widget.selectedVillageId == null) {
      setState(() {
        _selected = null;
      });
    }
  }

  void _openPicker() async {
    final provider = context.read<VillageProvider>();
    if (provider.villages.isEmpty) await provider.loadVillages();
    if (!mounted) return;

    final result = await showModalBottomSheet<dynamic>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.clrPaper,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => _VillagePickerSheet(
        villages: provider.villages,
        selected: _selected,
        userId: context.read<AuthProvider>().currentUser?.id ?? '',
      ),
    );

    if (!mounted) return;

    if (result == 'request_sent') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Village request sent to admin for review'),
          backgroundColor: AppColors.mehndi,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: AppRadii.card),
        ),
      );
    } else if (result is VillageModel) {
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
                    _selected?.nameEn ?? widget.initialText ?? 'Select village',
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

class _VillagePickerSheet extends StatefulWidget {
  final List<VillageModel> villages;
  final VillageModel? selected;
  final String userId;

  const _VillagePickerSheet({
    required this.villages,
    required this.selected,
    required this.userId,
  });

  @override
  State<_VillagePickerSheet> createState() => _VillagePickerSheetState();
}

class _VillagePickerSheetState extends State<_VillagePickerSheet> {
  final _searchController = TextEditingController();
  List<VillageModel> _filtered = [];

  @override
  void initState() {
    super.initState();
    _filtered = widget.villages;
    _searchController.addListener(() {
      final q = _searchController.text.toLowerCase();
      setState(() {
        _filtered = widget.villages
            .where((v) =>
                v.nameEn.toLowerCase().contains(q) ||
                (v.district?.toLowerCase().contains(q) ?? false))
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
    final districtCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.clrPaper,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.cardLarge),
        title: Text('Request New Village', style: AppTextStyles.headline(context.clrInk)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameEnCtrl,
                decoration: InputDecoration(
                  labelText: 'Village Name (English) *',
                  border: OutlineInputBorder(borderRadius: AppRadii.card),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: nameGuCtrl,
                decoration: InputDecoration(
                  labelText: 'Village Name (Gujarati)',
                  border: OutlineInputBorder(borderRadius: AppRadii.card),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: districtCtrl,
                decoration: InputDecoration(
                  labelText: 'District (optional)',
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
              final villageProvider = context.read<VillageProvider>();
              await villageProvider.submitRequest(
                requestedByUserId: widget.userId,
                proposedNameEn: nameEnCtrl.text.trim(),
                proposedNameGu: nameGuCtrl.text.trim().isEmpty
                    ? null
                    : nameGuCtrl.text.trim(),
                district: districtCtrl.text.trim().isEmpty
                    ? null
                    : districtCtrl.text.trim(),
              );
              if (ctx.mounted) Navigator.pop(ctx);
              if (mounted) Navigator.pop(context, 'request_sent');
            },
            child: const Text('Submit', style: TextStyle(color: Colors.white)),
          ),
        ],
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
            child: Text('Select Village', style: AppTextStyles.headline(context.clrInk)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search villages...',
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
                if (_filtered.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(32),
                    child: Center(
                      child: Text('No villages found',
                          style: AppTextStyles.bodyMedium(context.clrInk4)),
                    ),
                  ),
                ..._filtered.map((v) => ListTile(
                      title: Text(v.nameEn,
                          style: AppTextStyles.bodyMedium(context.clrInk)),
                      subtitle: v.district != null
                          ? Text(v.district!,
                              style: AppTextStyles.bodySmall(context.clrInk4))
                          : null,
                      leading: CircleAvatar(
                        backgroundColor: AppColors.mehndiSoft,
                        child: const Icon(Icons.location_city_rounded,
                            color: AppColors.mehndi, size: 18),
                      ),
                      trailing: widget.selected?.id == v.id
                          ? const Icon(Icons.check_circle_rounded,
                              color: AppColors.saffron500)
                          : null,
                      shape: RoundedRectangleBorder(borderRadius: AppRadii.card),
                      onTap: () => Navigator.pop(context, v),
                    )),
                Divider(color: context.clrBorder),
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.saffron100,
                    child: const Icon(Icons.add_location_alt_rounded,
                        color: AppColors.saffron600),
                  ),
                  title: Text('Request new village',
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
