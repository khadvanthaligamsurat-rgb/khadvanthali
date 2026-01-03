import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import '../../providers/auth_provider.dart';
import '../../providers/advertisement_provider.dart';
import '../../providers/file_upload_provider.dart';

/// Screen to create a new advertisement
class CreateAdvertisementScreen extends StatefulWidget {
  const CreateAdvertisementScreen({super.key});

  @override
  State<CreateAdvertisementScreen> createState() =>
      _CreateAdvertisementScreenState();
}

class _CreateAdvertisementScreenState extends State<CreateAdvertisementScreen> {
  final _captionController = TextEditingController();
  Uint8List? _imageBytes;
  String? _imageName;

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
      setState(() {
        _imageBytes = bytes;
        _imageName = image.name;
      });
    }
  }

  Future<void> _createAdvertisement() async {
    if (_imageBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an image')),
      );
      return;
    }

    final authProvider = context.read<AuthProvider>();
    final adProvider = context.read<AdvertisementProvider>();
    final fileUploadProvider = context.read<FileUploadProvider>();

    // Upload image
    final imageUrl = await fileUploadProvider.uploadAdvertisementImage(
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

    // Create advertisement
    final success = await adProvider.createAdvertisement(
      postedBy: authProvider.currentUser!.id,
      imageUrl: imageUrl,
      caption: _captionController.text.trim().isEmpty
          ? null
          : _captionController.text.trim(),
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Advertisement posted successfully!')),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to post: ${adProvider.error}'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Advertisement'),
        actions: [
          Consumer2<AdvertisementProvider, FileUploadProvider>(
            builder: (context, adProvider, fileProvider, child) {
              final isLoading = adProvider.isLoading || fileProvider.isUploading;

              return TextButton(
                onPressed: isLoading ? null : _createAdvertisement,
                child: isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Post'),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Image picker
          GestureDetector(
            onTap: _pickImage,
            child: Container(
              height: 300,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: _imageBytes != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.memory(
                        _imageBytes!,
                        fit: BoxFit.cover,
                      ),
                    )
                  : const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_photo_alternate, size: 64),
                          SizedBox(height: 16),
                          Text('Tap to select image'),
                        ],
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 16),

          // Caption field
          TextField(
            controller: _captionController,
            decoration: const InputDecoration(
              labelText: 'Caption (Optional)',
              border: OutlineInputBorder(),
              hintText: 'Write a caption...',
            ),
            maxLines: 5,
          ),

          const SizedBox(height: 16),

          // Upload progress
          Consumer<FileUploadProvider>(
            builder: (context, fileProvider, child) {
              if (fileProvider.isUploading) {
                return Column(
                  children: [
                    LinearProgressIndicator(
                      value: fileProvider.uploadProgress,
                    ),
                    const SizedBox(height: 8),
                    Text(
                        'Uploading... ${(fileProvider.uploadProgress * 100).toInt()}%'),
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
