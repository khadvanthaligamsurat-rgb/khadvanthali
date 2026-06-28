import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/advertisement_provider.dart';
import '../../providers/file_upload_provider.dart';
import '../../models/advertisement_model.dart';
import '../../config/app_colors.dart';
import '../../config/app_spacing.dart';
import '../../config/app_text_styles.dart';
import '../../utils/responsive.dart';
import '../../widgets/aangan/aangan.dart';

// ─── Local picked-media record ────────────────────────────────────────────────
class _PickedMedia {
  final Uint8List bytes;
  final String name;
  final String type; // 'image' | 'video'
  final int? width;
  final int? height;

  _PickedMedia({
    required this.bytes,
    required this.name,
    required this.type,
    this.width,
    this.height,
  });
}

// ─── Screen ───────────────────────────────────────────────────────────────────
class CreateAdvertisementScreen extends StatefulWidget {
  final AdvertisementModel? advertisement;

  const CreateAdvertisementScreen({super.key, this.advertisement});

  @override
  State<CreateAdvertisementScreen> createState() =>
      _CreateAdvertisementScreenState();
}

class _CreateAdvertisementScreenState
    extends State<CreateAdvertisementScreen> {
  late final TextEditingController _captionController;
  final ImagePicker _picker = ImagePicker();

  List<MediaItem> _existingItems = [];
  final List<_PickedMedia> _newPicks = [];

  static const int _maxItems = 10;

  bool get isEditing => widget.advertisement != null;
  int get _totalCount => _existingItems.length + _newPicks.length;
  bool get _hasMedia => _totalCount > 0;

  @override
  void initState() {
    super.initState();
    _captionController =
        TextEditingController(text: widget.advertisement?.caption);
    if (isEditing) {
      _existingItems = List.of(widget.advertisement!.mediaItems);
    }
  }

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  // ── Pickers ────────────────────────────────────────────────────────────────

  void _showMediaPicker() {
    if (_totalCount >= _maxItems) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Maximum $_maxItems media items allowed')),
      );
      return;
    }
    showModalBottomSheet(
      context: context,
      backgroundColor: context.clrPaper,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.r4)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: AppSpacing.s2),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: context.clrBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: AppSpacing.s4),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded,
                  color: AppColors.saffron600),
              title: Text('Photos from Gallery',
                  style: AppTextStyles.bodyMedium(context.clrInk)),
              onTap: () {
                Navigator.pop(context);
                _pickImages();
              },
            ),
            ListTile(
              leading: const Icon(Icons.videocam_rounded,
                  color: AppColors.saffron600),
              title: Text('Video from Gallery',
                  style: AppTextStyles.bodyMedium(context.clrInk)),
              onTap: () {
                Navigator.pop(context);
                _pickVideo();
              },
            ),
            const SizedBox(height: AppSpacing.s3),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImages() async {
    final remaining = _maxItems - _totalCount;
    if (remaining <= 0) return;
    final images = await _picker.pickMultiImage(
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 85,
      limit: remaining,
    );
    for (final image in images) {
      final bytes = await image.readAsBytes();
      int? w, h;
      try {
        final codec = await ui.instantiateImageCodec(bytes);
        final frame = await codec.getNextFrame();
        w = frame.image.width;
        h = frame.image.height;
      } catch (_) {}
      if (mounted) {
        setState(() => _newPicks.add(_PickedMedia(
              bytes: bytes,
              name: image.name,
              type: 'image',
              width: w,
              height: h,
            )));
      }
    }
  }

  Future<void> _pickVideo() async {
    final video = await _picker.pickVideo(
      source: ImageSource.gallery,
      maxDuration: const Duration(minutes: 5),
    );
    if (video == null) return;
    final bytes = await video.readAsBytes();
    if (mounted) {
      setState(() => _newPicks.add(_PickedMedia(
            bytes: bytes,
            name: video.name,
            type: 'video',
          )));
    }
  }

  // ── Submit ─────────────────────────────────────────────────────────────────

  Future<void> _handleSubmit() async {
    if (!_hasMedia) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please add at least one photo or video')),
      );
      return;
    }

    final authProvider = context.read<AuthProvider>();
    final adProvider = context.read<AdvertisementProvider>();
    final fileProvider = context.read<FileUploadProvider>();

    List<MediaItem> uploadedNew = [];
    if (_newPicks.isNotEmpty) {
      final urls = await fileProvider.uploadPostMediaFiles(
        files: _newPicks.map((p) => (bytes: p.bytes, name: p.name)).toList(),
      );
      if (urls == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Upload failed: ${fileProvider.error}')),
        );
        return;
      }
      for (int i = 0; i < _newPicks.length; i++) {
        uploadedNew.add(MediaItem(
          url: urls[i],
          type: _newPicks[i].type,
          width: _newPicks[i].width,
          height: _newPicks[i].height,
        ));
      }
    }

    final allItems = [..._existingItems, ...uploadedNew];
    final caption = _captionController.text.trim().isEmpty
        ? null
        : _captionController.text.trim();

    bool success;
    if (isEditing) {
      success = await adProvider.updateAdvertisement(
        widget.advertisement!.id,
        {
          'media_items': allItems.map((e) => e.toJson()).toList(),
          'caption': caption,
        },
      );
    } else {
      success = await adProvider.createAdvertisement(
        postedBy: authProvider.currentUser!.id,
        mediaItems: allItems,
        caption: caption,
      );
    }

    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
                Text(isEditing ? 'Post updated!' : 'Post published!')),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed: ${adProvider.error}')),
      );
    }
  }

  // ── Build ──────────────────────────────────────────────────────────────────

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
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: AppColors.saffron600),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'સમુદાય',
              style: AppTextStyles.gujarati(AppColors.saffron600, size: 9)
                  .copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.3),
            ),
            Text(
              isEditing ? 'Edit Post' : 'New Post',
              style: AppTextStyles.title(context.clrInk)
                  .copyWith(fontWeight: FontWeight.w700, fontSize: 17),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: context.clrBorder),
        ),
        actions: [
          Consumer2<AdvertisementProvider, FileUploadProvider>(
            builder: (context, adProv, fileProv, _) {
              final busy = adProv.isLoading || fileProv.isUploading;
              return Padding(
                padding: const EdgeInsets.only(right: AppSpacing.s2),
                child: GamButton(
                  isEditing ? 'Update' : 'Post',
                  variant: GamButtonStyle.primary,
                  size: GamButtonSize.small,
                  isLoading: busy,
                  onPressed: busy ? null : _handleSubmit,
                ),
              );
            },
          ),
        ],
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: kFormContentWidth),
          child: ListView(
            padding: EdgeInsets.symmetric(
              horizontal: Responsive.horizontalPadding(context),
              vertical: AppSpacing.s5,
            ),
            children: [
              _buildMediaSection(),
              const SizedBox(height: AppSpacing.s5),
              GamInput(
                label: 'Caption',
                controller: _captionController,
                hint: 'What would you like to share with the community?',
                maxLines: 5,
              ),
              const SizedBox(height: AppSpacing.s4),
              // Upload progress
              Consumer<FileUploadProvider>(
                builder: (context, fileProv, _) {
                  if (!fileProv.isUploading) return const SizedBox.shrink();
                  return GamCard(
                    surface: GamSurface.sand,
                    elevation: 0,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          const Icon(Icons.cloud_upload_outlined,
                              size: 16, color: AppColors.saffron600),
                          const SizedBox(width: AppSpacing.s2),
                          Text(
                            'Uploading… '
                            '${(fileProv.uploadProgress * 100).toInt()}%',
                            style: AppTextStyles.labelLarge(AppColors.ink3),
                          ),
                        ]),
                        const SizedBox(height: AppSpacing.s3),
                        ClipRRect(
                          borderRadius:
                              BorderRadius.circular(AppRadii.pill),
                          child: LinearProgressIndicator(
                            value: fileProv.uploadProgress,
                            backgroundColor: AppColors.sand100,
                            color: AppColors.saffron500,
                            minHeight: 6,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.s6),
              Consumer2<AdvertisementProvider, FileUploadProvider>(
                builder: (context, adProv, fileProv, _) {
                  final busy = adProv.isLoading || fileProv.isUploading;
                  return GamButton(
                    isEditing ? 'Update Post' : 'Share with Community',
                    variant: GamButtonStyle.primary,
                    size: GamButtonSize.large,
                    icon: isEditing
                        ? Icons.check_rounded
                        : Icons.send_rounded,
                    fullWidth: true,
                    isLoading: busy,
                    onPressed: busy ? null : _handleSubmit,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Media section ──────────────────────────────────────────────────────────

  Widget _buildMediaSection() {
    if (!_hasMedia) return _buildEmptyPicker();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 200,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _totalCount + (_totalCount < _maxItems ? 1 : 0),
            separatorBuilder: (_, _) =>
                const SizedBox(width: AppSpacing.s3),
            itemBuilder: (context, i) {
              if (i == _totalCount) return _buildAddMoreButton();
              if (i < _existingItems.length) {
                return _buildExistingThumb(_existingItems[i], i);
              }
              return _buildNewThumb(_newPicks[i - _existingItems.length]);
            },
          ),
        ),
        const SizedBox(height: AppSpacing.s2),
        Text(
          '$_totalCount / $_maxItems media added',
          style: AppTextStyles.bodySmall(context.clrInk4),
        ),
      ],
    );
  }

  Widget _buildEmptyPicker() {
    return GestureDetector(
      onTap: _showMediaPicker,
      child: GamCard(
        surface: GamSurface.sand,
        elevation: 0,
        padding: EdgeInsets.zero,
        borderRadius: AppRadii.cardLarge,
        child: SizedBox(
          height: 260,
          child: ClipRRect(
            borderRadius: AppRadii.cardLarge,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.saffron50,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.saffron200),
                  ),
                  child: const Icon(Icons.add_photo_alternate_outlined,
                      color: AppColors.saffron600, size: 30),
                ),
                const SizedBox(height: AppSpacing.s4),
                Text('Add Photos or Videos',
                    style: AppTextStyles.title(context.clrInk3)),
                const SizedBox(height: 4),
                Text('Tap to choose from gallery',
                    style: AppTextStyles.bodySmall(context.clrInk4)),
                const SizedBox(height: 2),
                Text('Up to $_maxItems items  ·  Images & Videos',
                    style: AppTextStyles.bodySmall(context.clrInk4)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExistingThumb(MediaItem item, int i) => _MediaThumb(
        isVideo: item.isVideo,
        imageBytes: null,
        networkUrl: item.url,
        onRemove: () => setState(() => _existingItems.removeAt(i)),
      );

  Widget _buildNewThumb(_PickedMedia pick) => _MediaThumb(
        isVideo: pick.type == 'video',
        imageBytes: pick.type == 'image' ? pick.bytes : null,
        networkUrl: null,
        onRemove: () => setState(() => _newPicks.remove(pick)),
      );

  Widget _buildAddMoreButton() => GestureDetector(
        onTap: _showMediaPicker,
        child: Container(
          width: 130,
          decoration: BoxDecoration(
            color: context.clrSand50,
            borderRadius: BorderRadius.circular(AppRadii.r3),
            border:
                Border.all(color: AppColors.saffron200),
          ),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_rounded, color: AppColors.saffron600, size: 32),
              SizedBox(height: AppSpacing.s2),
              Text('Add More',
                  style: TextStyle(
                      color: AppColors.saffron600,
                      fontSize: 13,
                      fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      );
}

// ─── Thumbnail tile ───────────────────────────────────────────────────────────
class _MediaThumb extends StatelessWidget {
  final bool isVideo;
  final Uint8List? imageBytes;
  final String? networkUrl;
  final VoidCallback onRemove;

  const _MediaThumb({
    required this.isVideo,
    required this.imageBytes,
    required this.networkUrl,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadii.r3),
          child: SizedBox(
            width: 130,
            height: 200,
            child: _buildContent(context),
          ),
        ),
        if (isVideo)
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadii.r3),
                color: Colors.black38,
              ),
              child: const Icon(Icons.play_circle_fill_rounded,
                  color: Colors.white, size: 36),
            ),
          ),
        Positioned(
          top: 6,
          right: 6,
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              width: 24,
              height: 24,
              decoration: const BoxDecoration(
                  color: Colors.black54, shape: BoxShape.circle),
              child: const Icon(Icons.close_rounded,
                  color: Colors.white, size: 14),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContent(BuildContext context) {
    if (isVideo) {
      return Container(
        color: Colors.black87,
        child: const Center(
          child: Icon(Icons.videocam_rounded, color: Colors.white54, size: 40),
        ),
      );
    }
    if (imageBytes != null) return Image.memory(imageBytes!, fit: BoxFit.cover);
    if (networkUrl != null) return Image.network(networkUrl!, fit: BoxFit.cover);
    return Container(color: context.clrSand100);
  }
}
