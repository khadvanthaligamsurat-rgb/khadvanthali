import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';
import '../../providers/app_build_provider.dart';
import '../../utils/responsive.dart';
import '../../widgets/aangan/aangan.dart';

class DownloadScreen extends StatefulWidget {
  const DownloadScreen({super.key});

  @override
  State<DownloadScreen> createState() => _DownloadScreenState();
}

class _DownloadScreenState extends State<DownloadScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppBuildProvider>().loadLatestBuild();
    });
  }

  Future<void> _download(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open download link.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppBuildProvider>();

    return Scaffold(
      backgroundColor: context.clrParchment,
      appBar: const GamAppBar(
        englishTitle: 'Download App',
        gujaratiTitle: 'એપ ડાઉનલોડ',
        automaticallyImplyLeading: true,
        bottomDivider: false,
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : provider.latestBuild == null
              ? _NoBuildsState(
                  onRetry: () =>
                      context.read<AppBuildProvider>().loadLatestBuild(),
                )
              : _DownloadBody(
                  appBuild: provider.latestBuild!,
                  onDownload: _download,
                ),
    );
  }
}

// ─── Download Body ────────────────────────────────────────────────────────────

class _DownloadBody extends StatelessWidget {
  const _DownloadBody({required this.appBuild, required this.onDownload});

  final dynamic appBuild;
  final void Function(String url) onDownload;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? AppColors.darkInk : context.clrInk;
    final ink3 = dark ? AppColors.darkInk3 : context.clrInk3;
    final ink4 = dark ? AppColors.darkInk4 : context.clrInk4;

    return ResponsivePageBody(
      maxWidth: kNarrowContentWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 24),

          // ── App Icon Hero ──
          Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  left: -16,
                  top: -8,
                  child: GamMarigold(
                    size: 18,
                    color: AppColors.saffron400.withValues(alpha: 0.25),
                  ),
                ),
                Positioned(
                  right: -16,
                  bottom: -8,
                  child: GamMarigold(
                    size: 22,
                    color: AppColors.saffron500.withValues(alpha: 0.25),
                  ),
                ),
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.saffron500,
                        AppColors.saffron800,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.saffron600.withValues(alpha: 0.35),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.android_rounded,
                    color: Colors.white,
                    size: 52,
                  ),
                ),
              ],
            ),
          ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),

          const SizedBox(height: 20),

          Text(
            'Aangan',
            style: AppTextStyles.displayMedium(ink).copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ).animate().fadeIn(delay: 150.ms),

          const SizedBox(height: 4),
          Text(
            'Khadvanthali Family App',
            style: AppTextStyles.bodyMedium(ink3),
          ).animate().fadeIn(delay: 200.ms),

          const SizedBox(height: 24),
          const GamDottedDivider(),
          const SizedBox(height: 20),

          // ── Version Card ──
          GamCard(
            surface: GamSurface.paper,
            elevation: 1,
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  children: [
                    _InfoChip(
                      icon: Icons.new_releases_rounded,
                      label: 'Version',
                      value: 'v${appBuild.versionName}',
                      color: AppColors.saffron600,
                    ),
                    const SizedBox(width: 12),
                    _InfoChip(
                      icon: Icons.build_rounded,
                      label: 'Build',
                      value: '${appBuild.versionCode}',
                      color: AppColors.mehndi,
                    ),
                  ],
                ),
                if (appBuild.notes != null && appBuild.notes!.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const GamDottedDivider(),
                  const SizedBox(height: 14),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: GamEyebrow(
                      "What's New",
                      color: AppColors.saffron600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      appBuild.notes!,
                      style: AppTextStyles.bodyMedium(ink3).copyWith(
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.08, end: 0),

          const SizedBox(height: 20),

          // ── Install Instructions ──
          GamCard(
            surface: GamSurface.sand,
            elevation: 0,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: AppColors.saffron700,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Install Instructions',
                      style: AppTextStyles.labelLarge(AppColors.saffron700),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _StepRow(
                  step: '1',
                  text: 'Tap Download APK below',
                  color: ink3,
                ),
                const SizedBox(height: 6),
                _StepRow(
                  step: '2',
                  text:
                      'Enable "Install from unknown sources" in Android settings if prompted',
                  color: ink3,
                ),
                const SizedBox(height: 6),
                _StepRow(
                  step: '3',
                  text: 'Open the downloaded APK file and install',
                  color: ink3,
                ),
              ],
            ),
          ).animate().fadeIn(delay: 400.ms),

          const SizedBox(height: 28),

          // ── Download Button ──
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => onDownload(appBuild.downloadUrl),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.saffron600,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.download_rounded, size: 22),
              label: Text(
                'Download APK  (v${appBuild.versionName})',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.1, end: 0),

          const SizedBox(height: 12),

          Text(
            'Android only · Free to install',
            style: AppTextStyles.bodySmall(ink4),
          ).animate().fadeIn(delay: 600.ms),

          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

// ─── Info Chip ────────────────────────────────────────────────────────────────

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 14, color: color),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: AppTextStyles.eyebrow(color).copyWith(fontSize: 10),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: AppTextStyles.title(context.clrInk).copyWith(fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Step Row ─────────────────────────────────────────────────────────────────

class _StepRow extends StatelessWidget {
  const _StepRow({required this.step, required this.text, required this.color});

  final String step;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: AppColors.saffron600,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text(
              step,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text, style: AppTextStyles.bodySmall(color)),
        ),
      ],
    );
  }
}

// ─── No Builds State ──────────────────────────────────────────────────────────

class _NoBuildsState extends StatelessWidget {
  const _NoBuildsState({required this.onRetry});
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
                color: AppColors.saffron50,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.download_rounded,
                color: AppColors.saffron400,
                size: 44,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No Download Available',
              style: AppTextStyles.headline(context.clrInk),
            ),
            const SizedBox(height: 6),
            Text(
              'No app build has been published yet.\nCheck back soon.',
              style: AppTextStyles.bodySmall(context.clrInk3),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Refresh'),
            ),
          ],
        ),
      ),
    ).animate().fadeIn();
  }
}
