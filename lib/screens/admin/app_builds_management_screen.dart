import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../config/app_colors.dart';
import '../../config/app_spacing.dart';
import '../../config/app_text_styles.dart';
import '../../models/app_build_model.dart';
import '../../providers/app_build_provider.dart';
import '../../utils/responsive.dart';
import '../../widgets/aangan/aangan.dart';

class AppBuildsManagementScreen extends StatefulWidget {
  const AppBuildsManagementScreen({super.key});

  @override
  State<AppBuildsManagementScreen> createState() =>
      _AppBuildsManagementScreenState();
}

class _AppBuildsManagementScreenState
    extends State<AppBuildsManagementScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppBuildProvider>().loadAllBuilds();
    });
  }

  void _showPublishSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _PublishBuildSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppBuildProvider>();

    return Scaffold(
      backgroundColor: context.clrParchment,
      appBar: GamAppBar(
        englishTitle: 'App Builds',
        gujaratiTitle: 'એપ્લિકેશન બિલ્ડ',
        automaticallyImplyLeading: true,
        bottomDivider: false,
        actions: [
          IconButton(
            onPressed: _showPublishSheet,
            icon: const Icon(Icons.upload_rounded),
            tooltip: 'Publish New Build',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showPublishSheet,
        backgroundColor: AppColors.saffron600,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.upload_rounded),
        label: const Text('Publish Build'),
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : provider.error != null
              ? _ErrorState(
                  message: provider.error!,
                  onRetry: () => context.read<AppBuildProvider>().loadAllBuilds(),
                )
              : provider.builds.isEmpty
                  ? _EmptyState(onPublish: _showPublishSheet)
                  : ResponsivePageBody(
                      maxWidth: kMaxContentWidth,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        itemCount: provider.builds.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.s3),
                        itemBuilder: (context, i) => _BuildCard(
                          appBuild: provider.builds[i],
                          isLatest: i == 0,
                          delay: i * 60,
                        ),
                      ),
                    ),
    );
  }
}

// ─── Publish Sheet ────────────────────────────────────────────────────────────

class _PublishBuildSheet extends StatefulWidget {
  const _PublishBuildSheet();

  @override
  State<_PublishBuildSheet> createState() => _PublishBuildSheetState();
}

class _PublishBuildSheetState extends State<_PublishBuildSheet> {
  final _formKey = GlobalKey<FormState>();
  final _versionNameCtrl = TextEditingController();
  final _versionCodeCtrl = TextEditingController();
  final _linkCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  // 0 = upload file, 1 = paste link  (default to link — APKs often exceed free-tier 50 MB limit)
  int _mode = 1;
  PlatformFile? _pickedFile;
  bool _isForceUpdate = false;

  @override
  void dispose() {
    _versionNameCtrl.dispose();
    _versionCodeCtrl.dispose();
    _linkCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  static const _maxApkMb = 45; // Supabase free tier caps at 50 MB

  Future<void> _pickApk() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['apk'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;

    final file = result.files.first;
    final sizeMb = file.size / 1024 / 1024;

    if (sizeMb > _maxApkMb) {
      setState(() => _mode = 1); // switch to Paste Link
      _showSnack(
        'APK is ${sizeMb.toStringAsFixed(1)} MB — exceeds the 50 MB storage limit. '
        'Upload it to Google Drive or GitHub Releases and paste the link instead.',
      );
      return;
    }

    setState(() => _pickedFile = file);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_mode == 0 && _pickedFile?.bytes == null) {
      _showSnack('Please pick an APK file first.');
      return;
    }
    if (_mode == 1 && _linkCtrl.text.trim().isEmpty) {
      _showSnack('Please enter a download link.');
      return;
    }

    final provider = context.read<AppBuildProvider>();
    final versionName = _versionNameCtrl.text.trim();
    final versionCode = int.tryParse(_versionCodeCtrl.text.trim()) ?? 0;
    final notes = _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim();

    bool success;
    if (_mode == 0) {
      success = await provider.publishBuildWithFile(
        versionName: versionName,
        versionCode: versionCode,
        fileBytes: _pickedFile!.bytes!,
        fileName: _pickedFile!.name,
        notes: notes,
        isForceUpdate: _isForceUpdate,
      );
    } else {
      success = await provider.publishBuildWithLink(
        versionName: versionName,
        versionCode: versionCode,
        downloadUrl: _linkCtrl.text.trim(),
        notes: notes,
        isForceUpdate: _isForceUpdate,
      );
    }

    if (!mounted) return;
    if (success) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Build published successfully!'),
          backgroundColor: AppColors.mehndi,
        ),
      );
    } else {
      _showSnack(provider.error ?? 'Failed to publish build.');
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppColors.sindoor),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppBuildProvider>();
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? AppColors.darkInk : context.clrInk;
    final ink3 = dark ? AppColors.darkInk3 : context.clrInk3;
    final ink4 = dark ? AppColors.darkInk4 : context.clrInk4;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: context.clrParchment,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Handle
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: context.clrInk4,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  Text(
                    'Publish New Build',
                    style: AppTextStyles.headline(ink),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Upload APK or paste a direct download link',
                    style: AppTextStyles.bodySmall(ink3),
                  ),
                  const SizedBox(height: 20),

                  // Mode toggle
                  SegmentedButton<int>(
                    segments: const [
                      ButtonSegment(
                        value: 0,
                        label: Text('Upload APK'),
                        icon: Icon(Icons.upload_file_rounded),
                      ),
                      ButtonSegment(
                        value: 1,
                        label: Text('Paste Link'),
                        icon: Icon(Icons.link_rounded),
                      ),
                    ],
                    selected: {_mode},
                    onSelectionChanged: (s) =>
                        setState(() => _mode = s.first),
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.resolveWith((states) {
                        if (states.contains(WidgetState.selected)) {
                          return AppColors.saffron600;
                        }
                        return null;
                      }),
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (_mode == 0)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.haldi.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.haldi.withValues(alpha: 0.4)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.warning_amber_rounded, size: 14, color: AppColors.haldi),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Free plan: 50 MB max. APKs are usually larger — use Paste Link instead.',
                              style: AppTextStyles.bodySmall(ink3).copyWith(fontSize: 11),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.mehndi.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.tips_and_updates_rounded, size: 14, color: AppColors.mehndi),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Upload APK to Google Drive or GitHub Releases, then paste the public download URL.',
                              style: AppTextStyles.bodySmall(ink3).copyWith(fontSize: 11),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 16),

                  // Version Name
                  GamInput(
                    controller: _versionNameCtrl,
                    label: 'Version Name',
                    hint: 'e.g. 1.2.0',
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),

                  // Version Code
                  GamInput(
                    controller: _versionCodeCtrl,
                    label: 'Version Code',
                    hint: 'e.g. 5',
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Required';
                      if (int.tryParse(v.trim()) == null) {
                        return 'Must be a number';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  // Upload or Link
                  if (_mode == 0) ...[
                    GestureDetector(
                      onTap: _pickedFile == null ? _pickApk : null,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            vertical: 16, horizontal: 16),
                        decoration: BoxDecoration(
                          color: _pickedFile != null
                              ? AppColors.mehndi.withValues(alpha: 0.08)
                              : context.clrSand100,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _pickedFile != null
                                ? AppColors.mehndi
                                : context.clrInk4,
                            width: 1.5,
                          ),
                        ),
                        child: _pickedFile != null
                            ? Row(
                                children: [
                                  const Icon(Icons.android_rounded,
                                      color: AppColors.mehndi, size: 22),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _pickedFile!.name,
                                          style:
                                              AppTextStyles.labelLarge(ink),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          '${(_pickedFile!.size / 1024 / 1024).toStringAsFixed(1)} MB',
                                          style: AppTextStyles.bodySmall(ink3),
                                        ),
                                      ],
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: _pickApk,
                                    child: const Text('Change'),
                                  ),
                                ],
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.upload_rounded,
                                      color: context.clrInk3),
                                  const SizedBox(width: 10),
                                  Text(
                                    'Tap to select APK file',
                                    style: AppTextStyles.bodyMedium(ink3),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ] else ...[
                    GamInput(
                      controller: _linkCtrl,
                      label: 'Download Link',
                      hint: 'https://...',
                      keyboardType: TextInputType.url,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                  ],
                  const SizedBox(height: 12),

                  // Notes
                  GamInput(
                    controller: _notesCtrl,
                    label: 'Release Notes (optional)',
                    hint: "What's new in this build?",
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),

                  // Force update toggle
                  GamCard(
                    surface: GamSurface.sand,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _isForceUpdate,
                      onChanged: (v) => setState(() => _isForceUpdate = v),
                      activeThumbColor: AppColors.sindoor,
                      title: Text(
                        'Force Update',
                        style: AppTextStyles.labelLarge(ink),
                      ),
                      subtitle: Text(
                        'Users must update before they can use the app',
                        style: AppTextStyles.bodySmall(ink3),
                      ),
                      secondary: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: _isForceUpdate
                              ? AppColors.sindoor.withValues(alpha: 0.1)
                              : context.clrSand100,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.warning_amber_rounded,
                          size: 20,
                          color: _isForceUpdate ? AppColors.sindoor : ink4,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Upload progress
                  if (provider.isUploading) ...[
                    LinearProgressIndicator(
                      value: provider.uploadProgress > 0
                          ? provider.uploadProgress
                          : null,
                      backgroundColor: AppColors.saffron100,
                      color: AppColors.saffron600,
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: Text(
                        provider.uploadProgress < 0.5
                            ? 'Uploading APK…'
                            : 'Saving build record…',
                        style: AppTextStyles.bodySmall(ink3),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: provider.isUploading ? null : _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.saffron600,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.publish_rounded),
                      label: Text(
                        provider.isUploading ? 'Publishing…' : 'Publish Build',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Build Card ───────────────────────────────────────────────────────────────

class _BuildCard extends StatelessWidget {
  const _BuildCard({
    required this.appBuild,
    required this.isLatest,
    required this.delay,
  });

  final AppBuildModel appBuild;
  final bool isLatest;
  final int delay;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? AppColors.darkInk : context.clrInk;
    final ink3 = dark ? AppColors.darkInk3 : context.clrInk3;
    final ink4 = dark ? AppColors.darkInk4 : context.clrInk4;
    final date = DateFormat('d MMM y · HH:mm').format(appBuild.createdAt.toLocal());

    return GamCard(
      surface: GamSurface.paper,
      elevation: 1,
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isLatest
                  ? AppColors.saffron50
                  : context.clrSand100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.android_rounded,
              color: isLatest ? AppColors.saffron600 : ink4,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'v${appBuild.versionName}',
                      style: AppTextStyles.title(ink),
                    ),
                    const SizedBox(width: 8),
                    if (isLatest)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.saffron600,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'LATEST',
                          style: AppTextStyles.eyebrow(Colors.white)
                              .copyWith(fontSize: 9),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'Build ${appBuild.versionCode}  ·  $date',
                  style: AppTextStyles.bodySmall(ink4),
                ),
                if (appBuild.notes != null && appBuild.notes!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    appBuild.notes!,
                    style: AppTextStyles.bodySmall(ink3).copyWith(height: 1.4),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(Icons.link_rounded, size: 13, color: ink4),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        appBuild.downloadUrl,
                        style: AppTextStyles.bodySmall(AppColors.saffron700)
                            .copyWith(fontSize: 11),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: () => Share.share(
                        'Download GAM v${appBuild.versionName} (build ${appBuild.versionCode})\n\n${appBuild.downloadUrl}',
                        subject: 'GAM App v${appBuild.versionName}',
                      ),
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Icon(Icons.share_rounded, size: 16, color: ink4),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: delay)).slideY(
        begin: 0.06,
        end: 0,
        delay: Duration(milliseconds: delay));
  }
}

// ─── Error State ─────────────────────────────────────────────────────────────

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.sindoor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.error_outline_rounded,
                color: AppColors.sindoor,
                size: 48,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Could Not Load Builds',
              style: AppTextStyles.headline(context.clrInk),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              style: AppTextStyles.bodySmall(context.clrInk3),
              textAlign: TextAlign.center,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onRetry,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.saffron600,
              ),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 400.ms);
  }
}

// ─── Empty State ──────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onPublish});
  final VoidCallback onPublish;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.saffron50,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.android_rounded,
                color: AppColors.saffron400,
                size: 48,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No Builds Published',
              style: AppTextStyles.headline(context.clrInk),
            ),
            const SizedBox(height: 6),
            Text(
              'Upload your first APK to let users download the app.',
              style: AppTextStyles.bodySmall(context.clrInk3),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onPublish,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.saffron600,
              ),
              icon: const Icon(Icons.upload_rounded),
              label: const Text('Publish First Build'),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 500.ms).scale(begin: const Offset(0.9, 0.9));
  }
}
