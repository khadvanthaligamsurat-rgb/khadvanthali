import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import '../../providers/auth_provider.dart';
import '../../providers/advertisement_provider.dart';
import '../../providers/file_upload_provider.dart';
import '../../models/advertisement_model.dart';
import '../../config/app_colors.dart';
import 'package:google_fonts/google_fonts.dart';

/// Screen to create or edit an advertisement
class CreateAdvertisementScreen extends StatefulWidget {
  final AdvertisementModel? advertisement;

  const CreateAdvertisementScreen({super.key, this.advertisement});

  @override
  State<CreateAdvertisementScreen> createState() => _CreateAdvertisementScreenState();
}

class _CreateAdvertisementScreenState extends State<CreateAdvertisementScreen> {
  late final TextEditingController _captionController;
  Uint8List? _imageBytes;
  String? _imageName;
  int? _width;
  int? _height;
  bool get isEditing => widget.advertisement != null;

  @override
  void initState() {
    super.initState();
    _captionController = TextEditingController(text: widget.advertisement?.caption);
    _width = widget.advertisement?.width;
    _height = widget.advertisement?.height;
  }

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 85,
    );

    if (image != null) {
      final bytes = await image.readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final frameInfo = await codec.getNextFrame();

      setState(() {
        _imageBytes = bytes;
        _imageName = image.name;
        _width = frameInfo.image.width;
        _height = frameInfo.image.height;
      });
    }
  }

  Future<void> _handleSubmit() async {
    final authProvider = context.read<AuthProvider>();
    final adProvider = context.read<AdvertisementProvider>();
    final fileUploadProvider = context.read<FileUploadProvider>();

    String? imageUrl = widget.advertisement?.imageUrl;

    // Upload new image if selected
    if (_imageBytes != null) {
      imageUrl = await fileUploadProvider.uploadAdvertisementImage(
        userId: authProvider.currentUser!.id,
        fileBytes: _imageBytes!,
        fileName: _imageName!,
      );

      if (imageUrl == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to upload image')),
        );
        return;
      }
    }

    if (imageUrl == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an image')),
      );
      return;
    }

    bool success;
    if (isEditing) {
      success = await adProvider.updateAdvertisement(
        widget.advertisement!.id,
        {
          'caption': _captionController.text.trim().isEmpty ? null : _captionController.text.trim(),
          'image_url': imageUrl,
          'width': _width,
          'height': _height,
        },
      );
    } else {
      success = await adProvider.createAdvertisement(
        postedBy: authProvider.currentUser!.id,
        imageUrl: imageUrl,
        width: _width,
        height: _height,
        caption: _captionController.text.trim().isEmpty ? null : _captionController.text.trim(),
      );
    }

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(isEditing ? 'Advertisement updated!' : 'Advertisement posted!')),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed: ${adProvider.error}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Post' : 'New Post',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Consumer2<AdvertisementProvider, FileUploadProvider>(
            builder: (context, adProvider, fileProvider, child) {
              final isLoading = adProvider.isLoading || fileProvider.isUploading;

              return TextButton(
                onPressed: isLoading ? null : _handleSubmit,
                child: isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                      )
                    : Text(
                        isEditing ? 'Update' : 'Post',
                        style: GoogleFonts.outfit(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Image picker
          GestureDetector(
            onTap: _pickImage,
            child: Container(
              height: 300,
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.grey.shade100),
              ),
              clipBehavior: Clip.antiAlias,
              child: _imageBytes != null
                  ? Image.memory(_imageBytes!, fit: BoxFit.cover)
                  : (isEditing
                      ? Image.network(widget.advertisement!.imageUrl, fit: BoxFit.cover)
                      : Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.add_a_photo_rounded, size: 32, color: AppColors.primary),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Add a Photo',
                                style: GoogleFonts.outfit(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                'Recommended size 1200x1200px',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        )),
            ),
          ),
          const SizedBox(height: 24),

          // Caption field
          Text(
            'Caption',
            style: GoogleFonts.outfit(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _captionController,
            decoration: InputDecoration(
              hintText: 'What would you like to share with the community?',
              hintStyle: GoogleFonts.plusJakartaSans(color: Colors.grey.shade400, fontSize: 14),
              filled: true,
              fillColor: Colors.grey.shade50,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.all(16),
            ),
            maxLines: 5,
            textCapitalization: TextCapitalization.sentences,
          ),

          const SizedBox(height: 24),

          // Upload progress
          Consumer<FileUploadProvider>(
            builder: (context, fileProvider, child) {
              if (fileProvider.isUploading) {
                return Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: fileProvider.uploadProgress,
                        backgroundColor: Colors.grey.shade100,
                        color: AppColors.primary,
                        minHeight: 8,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Uploading image... ${(fileProvider.uploadProgress * 100).toInt()}%',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                );
              }
              return const SizedBox();
            },
          ),
        ],
      ),
    );
  }
}
