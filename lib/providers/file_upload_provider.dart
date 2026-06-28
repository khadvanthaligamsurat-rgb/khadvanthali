import 'package:flutter/foundation.dart';
import '../services/storage_service.dart';

/// File upload provider for handling image uploads
class FileUploadProvider with ChangeNotifier {
  final StorageService _storageService = StorageService();

  bool _isUploading = false;
  double _uploadProgress = 0.0;
  String? _error;

  bool get isUploading => _isUploading;
  double get uploadProgress => _uploadProgress;
  String? get error => _error;

  /// Upload profile image
  Future<String?> uploadProfileImage({
    required String userId,
    required Uint8List fileBytes,
    required String fileName,
  }) async {
    _isUploading = true;
    _uploadProgress = 0.0;
    _error = null;
    notifyListeners();

    try {
      final url = await _storageService.uploadProfileImage(fileBytes, fileName);

      _uploadProgress = 1.0;
      _isUploading = false;
      notifyListeners();

      return url;
    } catch (e) {
      _error = e.toString();
      _isUploading = false;
      notifyListeners();
      return null;
    }
  }

  /// Upload chat image
  Future<String?> uploadChatImage({
    required String userId,
    Uint8List? fileBytes,
    String? filePath,
    required String fileName,
  }) async {
    _isUploading = true;
    _uploadProgress = 0.0;
    _error = null;
    notifyListeners();

    try {
      final url = await _storageService.uploadChatImage(
        fileBytes: fileBytes,
        filePath: filePath,
        fileName: fileName,
      );

      _uploadProgress = 1.0;
      _isUploading = false;
      notifyListeners();

      return url;
    } catch (e) {
      _error = e.toString();
      _isUploading = false;
      notifyListeners();
      return null;
    }
  }

  /// Upload group image
  Future<String?> uploadGroupImage({
    required String groupId,
    required Uint8List fileBytes,
    required String fileName,
  }) async {
    _isUploading = true;
    _uploadProgress = 0.0;
    _error = null;
    notifyListeners();

    try {
      final url = await _storageService.uploadGroupImage(
        groupId: groupId,
        fileBytes: fileBytes,
        fileName: fileName,
      );

      _uploadProgress = 1.0;
      _isUploading = false;
      notifyListeners();

      return url;
    } catch (e) {
      _error = e.toString();
      _isUploading = false;
      notifyListeners();
      return null;
    }
  }

  /// Upload chat video
  Future<String?> uploadChatVideo({
    required String userId,
    required Uint8List fileBytes,
    required String fileName,
  }) async {
    _isUploading = true;
    _uploadProgress = 0.0;
    _error = null;
    notifyListeners();

    try {
      final url = await _storageService.uploadChatVideo(
        fileBytes: fileBytes,
        fileName: fileName,
      );

      _uploadProgress = 1.0;
      _isUploading = false;
      notifyListeners();

      return url;
    } catch (e) {
      _error = e.toString();
      _isUploading = false;
      notifyListeners();
      return null;
    }
  }

  /// Upload chat file / document
  Future<String?> uploadChatFile({
    required String userId,
    required Uint8List fileBytes,
    required String fileName,
  }) async {
    _isUploading = true;
    _uploadProgress = 0.0;
    _error = null;
    notifyListeners();

    try {
      final url = await _storageService.uploadChatFile(
        fileBytes: fileBytes,
        fileName: fileName,
      );

      _uploadProgress = 1.0;
      _isUploading = false;
      notifyListeners();

      return url;
    } catch (e) {
      _error = e.toString();
      _isUploading = false;
      notifyListeners();
      return null;
    }
  }

  /// Upload a single advertisement/post media file
  Future<String?> uploadAdvertisementImage({
    required String userId,
    required Uint8List fileBytes,
    required String fileName,
  }) async {
    _isUploading = true;
    _uploadProgress = 0.0;
    _error = null;
    notifyListeners();

    try {
      final url = await _storageService.uploadAdvertisementImage(
        fileBytes,
        fileName,
      );

      _uploadProgress = 1.0;
      _isUploading = false;
      notifyListeners();

      return url;
    } catch (e) {
      _error = e.toString();
      _isUploading = false;
      notifyListeners();
      return null;
    }
  }

  /// Upload multiple post media files (images + videos) with combined progress
  Future<List<String>?> uploadPostMediaFiles({
    required List<({Uint8List bytes, String name})> files,
  }) async {
    if (files.isEmpty) return [];
    _isUploading = true;
    _uploadProgress = 0.0;
    _error = null;
    notifyListeners();

    try {
      final List<String> urls = [];
      for (int i = 0; i < files.length; i++) {
        final url = await _storageService.uploadAdvertisementImage(
          files[i].bytes,
          files[i].name,
        );
        urls.add(url);
        _uploadProgress = (i + 1) / files.length;
        notifyListeners();
      }
      _isUploading = false;
      notifyListeners();
      return urls;
    } catch (e) {
      _error = e.toString();
      _isUploading = false;
      notifyListeners();
      return null;
    }
  }

  /// Upload form file
  Future<String?> uploadFormFile({
    required String userId,
    required Uint8List fileBytes,
    required String fileName,
  }) async {
    _isUploading = true;
    _uploadProgress = 0.0;
    _error = null;
    notifyListeners();

    try {
      final url = await _storageService.uploadFormFile(fileBytes, fileName);

      _uploadProgress = 1.0;
      _isUploading = false;
      notifyListeners();

      return url;
    } catch (e) {
      _error = e.toString();
      _isUploading = false;
      notifyListeners();
      return null;
    }
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Reset upload state
  void resetUpload() {
    _isUploading = false;
    _uploadProgress = 0.0;
    _error = null;
    notifyListeners();
  }
}
