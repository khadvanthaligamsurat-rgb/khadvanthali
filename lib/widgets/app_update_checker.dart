import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/app_colors.dart';
import '../config/app_text_styles.dart';
import '../providers/app_build_provider.dart';
import 'aangan/aangan.dart';

/// Wraps [child] and shows an update dialog/sheet whenever
/// [AppBuildProvider.updateStatus] is not [UpdateStatus.none].
///
/// Trigger the check by calling [AppBuildProvider.checkForUpdate()] from
/// your screen's initState (e.g. MainDashboardScreen).
class AppUpdateChecker extends StatefulWidget {
  const AppUpdateChecker({super.key, required this.child});

  final Widget child;

  @override
  State<AppUpdateChecker> createState() => _AppUpdateCheckerState();
}

class _AppUpdateCheckerState extends State<AppUpdateChecker> {
  bool _dialogShown = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (kIsWeb) return;
    final status = context.watch<AppBuildProvider>().updateStatus;
    if (status != UpdateStatus.none && !_dialogShown) {
      _dialogShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _show(status));
    }
    if (status == UpdateStatus.none) {
      _dialogShown = false;
    }
  }

  void _show(UpdateStatus status) {
    if (!mounted) return;
    final provider = context.read<AppBuildProvider>();
    final build = provider.latestBuild;
    if (build == null) return;

    if (status == UpdateStatus.forceRequired) {
      _showForceDialog(build.versionName, build.downloadUrl, build.notes);
    } else {
      _showSoftSheet(build.versionName, build.versionCode, build.downloadUrl, build.notes);
    }
  }

  // ── Force update — cannot be dismissed ────────────────────────────────────

  void _showForceDialog(String version, String url, String? notes) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => PopScope(
        canPop: false,
        child: _ForceUpdateDialog(
          version: version,
          notes: notes,
          onUpdate: () => _launch(url),
        ),
      ),
    );
  }

  // ── Soft update — user can dismiss ────────────────────────────────────────

  void _showSoftSheet(String version, int versionCode, String url, String? notes) {
    showModalBottomSheet(
      context: context,
      isDismissible: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _SoftUpdateSheet(
        version: version,
        versionCode: versionCode,
        notes: notes,
        onUpdate: () {
          Navigator.pop(context);
          _launch(url);
        },
        onLater: () {
          Navigator.pop(context);
          context.read<AppBuildProvider>().dismissUpdate();
        },
      ),
    );
  }

  Future<void> _launch(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

// ─── Force Update Dialog ──────────────────────────────────────────────────────

class _ForceUpdateDialog extends StatelessWidget {
  const _ForceUpdateDialog({
    required this.version,
    required this.notes,
    required this.onUpdate,
  });

  final String version;
  final String? notes;
  final VoidCallback onUpdate;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? AppColors.darkInk : context.clrInk;
    final ink3 = dark ? AppColors.darkInk3 : context.clrInk3;

    return Dialog(
      backgroundColor: context.clrParchment,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.saffron500, AppColors.saffron800],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.saffron600.withValues(alpha: 0.35),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Icon(Icons.system_update_rounded, color: Colors.white, size: 36),
            ).animate().scale(duration: 500.ms, curve: Curves.elasticOut),

            const SizedBox(height: 20),

            Text(
              'Update Required',
              style: AppTextStyles.headline(ink).copyWith(fontWeight: FontWeight.w800),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              'Version $version is now available.\nYou must update to continue using the app.',
              style: AppTextStyles.bodyMedium(ink3).copyWith(height: 1.5),
              textAlign: TextAlign.center,
            ),

            if (notes != null && notes!.isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.saffron50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.saffron200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GamEyebrow("What's New", color: AppColors.saffron700),
                    const SizedBox(height: 6),
                    Text(
                      notes!,
                      style: AppTextStyles.bodySmall(ink3).copyWith(height: 1.5),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onUpdate,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.saffron600,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.download_rounded),
                label: Text(
                  'Update Now  (v$version)',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),

            const SizedBox(height: 10),
            Text(
              'This update is required to proceed.',
              style: AppTextStyles.bodySmall(ink3).copyWith(fontSize: 11),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    ).animate().scale(begin: const Offset(0.85, 0.85), duration: 400.ms, curve: Curves.easeOutBack);
  }
}

// ─── Soft Update Bottom Sheet ─────────────────────────────────────────────────

class _SoftUpdateSheet extends StatelessWidget {
  const _SoftUpdateSheet({
    required this.version,
    required this.versionCode,
    required this.notes,
    required this.onUpdate,
    required this.onLater,
  });

  final String version;
  final int versionCode;
  final String? notes;
  final VoidCallback onUpdate;
  final VoidCallback onLater;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? AppColors.darkInk : context.clrInk;
    final ink3 = dark ? AppColors.darkInk3 : context.clrInk3;
    final ink4 = dark ? AppColors.darkInk4 : context.clrInk4;

    return Container(
      decoration: BoxDecoration(
        color: context.clrParchment,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 40, height: 4,
            decoration: BoxDecoration(
              color: context.clrInk4,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),

          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.saffron500, AppColors.saffron700],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.saffron600.withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(Icons.system_update_rounded, color: Colors.white, size: 26),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Update Available',
                      style: AppTextStyles.headline(ink),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'v$version  ·  Build $versionCode',
                      style: AppTextStyles.bodySmall(ink4),
                    ),
                  ],
                ),
              ),
            ],
          ),

          if (notes != null && notes!.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.saffron50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.saffron200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GamEyebrow("What's New", color: AppColors.saffron700),
                  const SizedBox(height: 6),
                  Text(
                    notes!,
                    style: AppTextStyles.bodySmall(ink3).copyWith(height: 1.5),
                  ),
                ],
              ),
            ),
          ] else ...[
            const SizedBox(height: 12),
            Text(
              'A new version of Aangan is available.\nUpdate now for the latest features and fixes.',
              style: AppTextStyles.bodyMedium(ink3).copyWith(height: 1.5),
            ),
          ],

          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onUpdate,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.saffron600,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.download_rounded),
              label: Text(
                'Update Now',
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: onLater,
              child: Text(
                'Later',
                style: AppTextStyles.bodyMedium(ink4),
              ),
            ),
          ),
        ],
      ),
    ).animate().slideY(begin: 0.3, end: 0, duration: 350.ms, curve: Curves.easeOutCubic);
  }
}
