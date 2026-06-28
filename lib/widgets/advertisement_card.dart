import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:video_player/video_player.dart';
import '../models/advertisement_model.dart';
import '../providers/advertisement_provider.dart';
import '../config/app_colors.dart';
import '../config/app_spacing.dart';
import '../config/app_text_styles.dart';
import '../screens/advertisements/advertisement_details_screen.dart';
import '../widgets/custom/app_loading.dart';
import 'aangan/aangan.dart';

// ─── Card ─────────────────────────────────────────────────────────────────────

class AdvertisementCard extends StatefulWidget {
  final AdvertisementModel ad;
  final int index;
  final bool showActions;
  final bool tapToOpen;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const AdvertisementCard({
    super.key,
    required this.ad,
    required this.index,
    this.showActions = true,
    this.tapToOpen = true,
    this.onEdit,
    this.onDelete,
  });

  @override
  State<AdvertisementCard> createState() => _AdvertisementCardState();
}

class _AdvertisementCardState extends State<AdvertisementCard> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = widget.ad;
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s4, vertical: AppSpacing.s3),
      child: GamCard(
        surface: GamSurface.paper,
        elevation: 1,
        padding: EdgeInsets.zero,
        onTap: widget.tapToOpen ? () => _openDetails(context) : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, ad),
            if (ad.hasMedia) _buildCarousel(context, ad),
            _buildCaption(ad),
            if (widget.showActions) ...[
              const GamDottedDivider(
                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.s4)),
              _buildFooter(context, ad),
            ],
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(delay: (widget.index * 50).ms)
        .slideY(begin: 0.06, end: 0, curve: Curves.easeOutCubic);
  }

  Widget _buildHeader(BuildContext context, AdvertisementModel ad) {
    final name =
        ad.userName ?? ad.userEmail?.split('@')[0] ?? 'Community Member';
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.s4, AppSpacing.s4, AppSpacing.s2, AppSpacing.s3),
      child: Row(children: [
        GamAvatar(name: name, imageUrl: ad.userProfileImage, size: 38, hue: 30),
        const SizedBox(width: AppSpacing.s3),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name, style: AppTextStyles.title(context.clrInk)),
            const SizedBox(height: 2),
            Text(_formatDate(ad.createdAt),
                style: AppTextStyles.bodySmall(context.clrInk4)),
          ]),
        ),
        if (widget.onEdit != null || widget.onDelete != null)
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert_rounded, color: context.clrInk4, size: 20),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadii.r3)),
            color: context.clrPaper,
            onSelected: (v) {
              if (v == 'edit') widget.onEdit?.call();
              if (v == 'delete') widget.onDelete?.call();
            },
            itemBuilder: (_) => [
              if (widget.onEdit != null)
                PopupMenuItem(
                  value: 'edit',
                  child: Row(children: [
                    Icon(Icons.edit_outlined, size: 16, color: context.clrInk3),
                    const SizedBox(width: AppSpacing.s2),
                    Text('Edit', style: AppTextStyles.bodyMedium(context.clrInk)),
                  ]),
                ),
              if (widget.onDelete != null)
                PopupMenuItem(
                  value: 'delete',
                  child: Row(children: [
                    const Icon(Icons.delete_outline_rounded,
                        size: 16, color: AppColors.sindoor),
                    const SizedBox(width: AppSpacing.s2),
                    Text('Delete',
                        style: AppTextStyles.bodyMedium(AppColors.sindoor)),
                  ]),
                ),
            ],
          ),
      ]),
    );
  }

  Widget _buildCarousel(BuildContext context, AdvertisementModel ad) {
    final items = ad.mediaItems;
    return GestureDetector(
      onTap: widget.tapToOpen ? () => _openDetails(context) : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s3),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadii.r3),
          child: AspectRatio(
            aspectRatio: items.first.aspectRatio,
            child: Stack(children: [
              PageView.builder(
                controller: _pageController,
                itemCount: items.length,
                onPageChanged: (p) => setState(() => _currentPage = p),
                itemBuilder: (_, i) => _MediaPage(item: items[i]),
              ),
              if (items.length > 1) ...[
                Positioned(
                  bottom: AppSpacing.s3,
                  left: 0,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(items.length, (i) {
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: _currentPage == i ? 16 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: _currentPage == i
                              ? Colors.white
                              : Colors.white54,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      );
                    }),
                  ),
                ),
                Positioned(
                  top: AppSpacing.s3,
                  right: AppSpacing.s3,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
                    child: Text(
                      '${_currentPage + 1} / ${items.length}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ]),
          ),
        ),
      ),
    );
  }

  Widget _buildCaption(AdvertisementModel ad) {
    if (ad.caption == null || ad.caption!.isEmpty) {
      return const SizedBox(height: AppSpacing.s3);
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.s4, AppSpacing.s3, AppSpacing.s4, AppSpacing.s2),
      child: Text(ad.caption!,
          style: AppTextStyles.bodyMedium(context.clrInk2),
          maxLines: 3,
          overflow: TextOverflow.ellipsis),
    );
  }

  Widget _buildFooter(BuildContext context, AdvertisementModel ad) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.s2, AppSpacing.s1, AppSpacing.s2, AppSpacing.s3),
      child: Row(children: [
        _ActionBtn(
          icon: ad.isLiked
              ? Icons.favorite_rounded
              : Icons.favorite_outline_rounded,
          label: ad.likeCount.toString(),
          color: ad.isLiked ? AppColors.sindoor : context.clrInk4,
          onTap: () =>
              context.read<AdvertisementProvider>().toggleLike(ad.id),
        ),
        const SizedBox(width: AppSpacing.s1),
        _ActionBtn(
          icon: Icons.chat_bubble_outline_rounded,
          label: ad.commentCount.toString(),
          color: context.clrInk4,
          onTap: widget.tapToOpen ? () => _openDetails(context) : () {},
        ),
        const Spacer(),
        _ActionBtn(
          icon: Icons.ios_share_rounded,
          label: 'Share',
          color: context.clrInk4,
          onTap: () => Share.share(
              '${ad.caption ?? ""}\nView more in the community app!'),
        ),
      ]),
    );
  }

  void _openDetails(BuildContext context) => Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute(
            builder: (_) => AdvertisementDetailsScreen(ad: widget.ad)),
      );

  String _formatDate(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inDays > 7) return DateFormat('MMM dd, yyyy').format(dt);
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'Just now';
  }
}

// ─── Single media page ────────────────────────────────────────────────────────

class _MediaPage extends StatefulWidget {
  final MediaItem item;
  const _MediaPage({required this.item});

  @override
  State<_MediaPage> createState() => _MediaPageState();
}

class _MediaPageState extends State<_MediaPage> {
  VideoPlayerController? _vpc;
  bool _vReady = false;

  @override
  void initState() {
    super.initState();
    if (widget.item.isVideo) _initVideo();
  }

  Future<void> _initVideo() async {
    _vpc = VideoPlayerController.networkUrl(Uri.parse(widget.item.url));
    await _vpc!.initialize();
    if (mounted) setState(() => _vReady = true);
  }

  @override
  void dispose() {
    _vpc?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.item.isVideo) return _buildVideo();
    return CachedNetworkImage(
      imageUrl: widget.item.url,
      fit: BoxFit.cover,
      placeholder: (ctx, _) => Container(color: ctx.clrSand50),
      errorWidget: (ctx, _, _) => Container(
        color: ctx.clrSand50,
        child: Center(
          child: Icon(Icons.broken_image_outlined,
              color: ctx.clrBorder, size: 40),
        ),
      ),
    );
  }

  Widget _buildVideo() {
    if (!_vReady || _vpc == null) {
      return Container(
        color: Colors.black87,
        child: const Center(
          child: CircularProgressIndicator(
              color: AppColors.saffron500, strokeWidth: 2),
        ),
      );
    }
    return GestureDetector(
      onTap: () {
        _vpc!.value.isPlaying ? _vpc!.pause() : _vpc!.play();
        setState(() {});
      },
      child: Stack(fit: StackFit.expand, children: [
        FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: _vpc!.value.size.width,
            height: _vpc!.value.size.height,
            child: VideoPlayer(_vpc!),
          ),
        ),
        if (!_vpc!.value.isPlaying)
          Container(
            color: Colors.black26,
            child: const Center(
              child: Icon(Icons.play_circle_fill_rounded,
                  color: Colors.white, size: 52),
            ),
          ),
      ]),
    );
  }
}

// ─── Instagram-style shimmer skeleton ─────────────────────────────────────────

class AdvertisementCardShimmer extends StatelessWidget {
  const AdvertisementCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s4, vertical: AppSpacing.s3),
      child: GamCard(
        surface: GamSurface.paper,
        elevation: 1,
        padding: EdgeInsets.zero,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.s4, AppSpacing.s4, AppSpacing.s4, AppSpacing.s3),
            child: Row(children: const [
              AppLoading(width: 38, height: 38, borderRadius: 19),
              SizedBox(width: AppSpacing.s3),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                AppLoading(width: 130, height: 13, borderRadius: 4),
                SizedBox(height: 6),
                AppLoading(width: 80, height: 11, borderRadius: 4),
              ]),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s3),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadii.r3),
              child: const AppLoading(
                  width: double.infinity, height: 240, borderRadius: 0),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(
                AppSpacing.s4, AppSpacing.s3, AppSpacing.s4, AppSpacing.s2),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              AppLoading(width: double.infinity, height: 12, borderRadius: 4),
              SizedBox(height: 6),
              AppLoading(width: 200, height: 12, borderRadius: 4),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.s4, AppSpacing.s2, AppSpacing.s4, AppSpacing.s4),
            child: Row(children: const [
              AppLoading(width: 50, height: 20, borderRadius: 4),
              SizedBox(width: AppSpacing.s4),
              AppLoading(width: 50, height: 20, borderRadius: 4),
              Spacer(),
              AppLoading(width: 50, height: 20, borderRadius: 4),
            ]),
          ),
        ]),
      ),
    );
  }
}

// ─── Action button ────────────────────────────────────────────────────────────

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionBtn({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.r3),
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s3, vertical: AppSpacing.s2),
          child: Row(children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: AppSpacing.s1 + 2),
            Text(label, style: AppTextStyles.labelMedium(color)),
          ]),
        ),
      ),
    );
  }
}
