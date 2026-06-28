import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../config/app_colors.dart';
import '../../config/app_sizes.dart';
import '../../config/app_spacing.dart';
import '../../config/app_text_styles.dart';
import '../../models/celebration_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/celebration_provider.dart';
import '../../widgets/aangan/aangan.dart';
import '../celebrations/celebration_gallery_screen.dart';

class CelebrationManagementScreen extends StatefulWidget {
  const CelebrationManagementScreen({super.key});

  @override
  State<CelebrationManagementScreen> createState() =>
      _CelebrationManagementScreenState();
}

class _CelebrationManagementScreenState
    extends State<CelebrationManagementScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CelebrationProvider>().loadAll();
    });
  }

  Future<void> _showAddDialog() async {
    await showDialog(
      context: context,
      builder: (_) => const _AddCelebrationDialog(),
    );
  }

  Future<void> _confirmDelete(CelebrationModel c) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: context.clrPaper,
        surfaceTintColor: context.clrPaper,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Delete Celebration',
          style: AppTextStyles.headline(AppColors.sindoor),
        ),
        content: Text(
          'Delete "${c.title}"? This cannot be undone.',
          style: AppTextStyles.bodyMedium(context.clrInk3),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: GamButton(
                    'Cancel',
                    variant: GamButtonStyle.secondary,
                    fullWidth: true,
                    onPressed: () => Navigator.pop(context, false),
                  ),
                ),
                const SizedBox(width: AppSpacing.s3),
                Expanded(
                  child: GamButton(
                    'Delete',
                    variant: GamButtonStyle.destructive,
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
    if (confirmed == true && mounted) {
      context.read<CelebrationProvider>().delete(c.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CelebrationProvider>();

    return Scaffold(
      backgroundColor: context.clrParchment,
      appBar: AppBar(
        backgroundColor: context.clrParchment,
        foregroundColor: context.clrInk,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('ઉત્સવ', style: AppTextStyles.gujarati(AppColors.saffron600, size: 9).copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.3)),
            Text('Celebrations', style: AppTextStyles.title(context.clrInk).copyWith(fontWeight: FontWeight.w700, fontSize: 17)),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: context.clrBorder),
        ),
      
        actions: [const GamThemeToggle()],),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddDialog,
        backgroundColor: AppColors.saffron500,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text(
          'Add',
          style: AppTextStyles.labelLarge(Colors.white),
        ),
      ),
      body: provider.isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.saffron500),
            )
          : provider.all.isEmpty
              ? _buildEmpty(context)
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                  itemCount: provider.all.length,
                  itemBuilder: (_, i) => _CelebrationTile(
                    celebration: provider.all[i],
                    onToggle: (val) => context
                        .read<CelebrationProvider>()
                        .toggleActive(provider.all[i].id, val),
                    onDelete: () => _confirmDelete(provider.all[i]),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            CelebrationGalleryScreen(celebration: provider.all[i]),
                      ),
                    ),
                  ).animate().fadeIn(
                      delay: Duration(milliseconds: i * 40), duration: 300.ms),
                ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: AppColors.saffron50,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.celebration_outlined,
              size: AppSizes.iconEmpty(context),
              color: AppColors.saffron500,
            ),
          ),
          const SizedBox(height: AppSpacing.s5),
          Text(
            'No celebrations yet',
            style: AppTextStyles.headline(context.clrInk),
          ),
          const SizedBox(height: AppSpacing.s2),
          Text(
            'Tap + to add one',
            style: AppTextStyles.bodyMedium(context.clrInk3),
          ),
        ],
      ),
    );
  }
}

// ─── Tile ─────────────────────────────────────────────────────────────────────

class _CelebrationTile extends StatelessWidget {
  const _CelebrationTile({
    required this.celebration,
    required this.onToggle,
    required this.onDelete,
    required this.onTap,
  });

  final CelebrationModel celebration;
  final ValueChanged<bool> onToggle;
  final VoidCallback onDelete;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GamCard(
        surface: GamSurface.paper,
        elevation: 1,
        padding: const EdgeInsets.all(AppSpacing.s4),
        onTap: onTap,
        child: Row(
          children: [
            // Thumbnail
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadii.r3),
              child: celebration.imageUrls.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: celebration.imageUrls.first,
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                      errorWidget: (_, e, s) => _placeholder(),
                    )
                  : _placeholder(),
            ),
            const SizedBox(width: AppSpacing.s3),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    celebration.title,
                    style: AppTextStyles.title(context.clrInk),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        '${celebration.imageUrls.length} image${celebration.imageUrls.length == 1 ? '' : 's'}',
                        style: AppTextStyles.bodySmall(context.clrInk3),
                      ),
                      const SizedBox(width: 8),
                      GamChip(
                        celebration.isActive ? 'ACTIVE' : 'HIDDEN',
                        tone: celebration.isActive
                            ? GamChipTone.mehndi
                            : GamChipTone.neutral,
                        compact: true,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Active toggle
            Switch(
              value: celebration.isActive,
              onChanged: onToggle,
              activeThumbColor: AppColors.saffron500,
              trackColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return AppColors.saffron200;
                }
                return context.clrBorder;
              }),
            ),
            // Delete
            IconButton(
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: AppColors.sindoor,
                size: 20,
              ),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() => Container(
        width: 56,
        height: 56,
        decoration: const BoxDecoration(
          color: AppColors.saffron50,
        ),
        child: const Icon(
          Icons.celebration_rounded,
          color: AppColors.saffron500,
          size: 24,
        ),
      );
}

// ─── Add Dialog ───────────────────────────────────────────────────────────────

class _AddCelebrationDialog extends StatefulWidget {
  const _AddCelebrationDialog();

  @override
  State<_AddCelebrationDialog> createState() => _AddCelebrationDialogState();
}

class _AddCelebrationDialogState extends State<_AddCelebrationDialog> {
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final List<Uint8List> _imageBytes = [];
  final List<String> _fileNames = [];
  bool _saving = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: true,
      withData: true,
    );
    if (result == null) return;
    for (final f in result.files) {
      if (f.bytes != null) {
        setState(() {
          _imageBytes.add(f.bytes!);
          _fileNames.add(f.name);
        });
      }
    }
  }

  Future<void> _save() async {
    if (_titleCtrl.text.trim().isEmpty || _imageBytes.isEmpty) return;
    setState(() => _saving = true);
    final user = context.read<AuthProvider>().currentUser;
    final success = await context.read<CelebrationProvider>().create(
          title: _titleCtrl.text.trim(),
          description: _descCtrl.text.trim().isEmpty
              ? null
              : _descCtrl.text.trim(),
          imageBytes: _imageBytes,
          fileNames: _fileNames,
          uploadedById: user!.id,
        );
    if (mounted) {
      Navigator.pop(context);
      if (!success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to save celebration',
              style: AppTextStyles.bodyMedium(Colors.white),
            ),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final canSave = !_saving &&
        _titleCtrl.text.trim().isNotEmpty &&
        _imageBytes.isNotEmpty;

    return AlertDialog(
      backgroundColor: context.clrPaper,
      surfaceTintColor: context.clrPaper,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        'Add Celebration',
        style: AppTextStyles.headline(context.clrInk),
      ),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _titleCtrl,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'Title *',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadii.r3)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadii.r3),
                    borderSide:
                        const BorderSide(color: AppColors.saffron500, width: 1.5),
                  ),
                  filled: true,
                  fillColor: context.clrParchment,
                ),
                style: AppTextStyles.bodyMedium(context.clrInk),
              ),
              const SizedBox(height: AppSpacing.s3),
              TextField(
                controller: _descCtrl,
                decoration: InputDecoration(
                  labelText: 'Description (optional)',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadii.r3)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadii.r3),
                    borderSide:
                        const BorderSide(color: AppColors.saffron500, width: 1.5),
                  ),
                  filled: true,
                  fillColor: context.clrParchment,
                ),
                maxLines: 2,
                style: AppTextStyles.bodyMedium(context.clrInk),
              ),
              const SizedBox(height: AppSpacing.s4),
              GamButton(
                'Pick Images',
                variant: GamButtonStyle.secondary,
                icon: Icons.image_rounded,
                onPressed: _pickImages,
              ),
              if (_imageBytes.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.s3),
                SizedBox(
                  height: 72,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _imageBytes.length,
                    itemBuilder: (_, i) => Stack(
                      children: [
                        Container(
                          margin: const EdgeInsets.only(right: 8),
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(AppRadii.r3),
                            image: DecorationImage(
                              image: MemoryImage(_imageBytes[i]),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Positioned(
                          top: 2,
                          right: 10,
                          child: GestureDetector(
                            onTap: () => setState(() {
                              _imageBytes.removeAt(i);
                              _fileNames.removeAt(i);
                            }),
                            child: Container(
                              decoration: const BoxDecoration(
                                color: Colors.black54,
                                shape: BoxShape.circle,
                              ),
                              padding: const EdgeInsets.all(2),
                              child: const Icon(Icons.close,
                                  color: Colors.white, size: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: GamButton(
                  'Cancel',
                  variant: GamButtonStyle.secondary,
                  fullWidth: true,
                  onPressed: _saving ? null : () => Navigator.pop(context),
                ),
              ),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: GamButton(
                  'Save',
                  variant: GamButtonStyle.primary,
                  fullWidth: true,
                  isLoading: _saving,
                  onPressed: canSave ? _save : null,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
