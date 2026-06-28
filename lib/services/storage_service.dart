import 'dart:io';
import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../config/supabase_config.dart';
import '../config/app_constants.dart';

/// Storage service for file uploads
class StorageService {
  final SupabaseClient _client = SupabaseConfig.client;
  final Uuid _uuid = const Uuid();

  /// Upload profile image
  Future<String> uploadProfileImage(
    Uint8List fileBytes,
    String fileName,
  ) async {
    return _uploadFile(
      bucketName: AppConstants.profileImagesBucket,
      fileBytes: fileBytes,
      fileName: fileName,
      folder: SupabaseConfig.currentUserId!,
    );
  }

  /// Upload chat image
  Future<String> uploadChatImage({
    Uint8List? fileBytes,
    String? filePath,
    required String fileName,
  }) async {
    return _uploadFile(
      bucketName: AppConstants.chatImagesBucket,
      fileBytes: fileBytes,
      filePath: filePath,
      fileName: fileName,
      folder: '${SupabaseConfig.currentUserId!}/images',
    );
  }

  /// Upload chat video
  Future<String> uploadChatVideo({
    required Uint8List fileBytes,
    required String fileName,
  }) async {
    return _uploadFile(
      bucketName: AppConstants.chatImagesBucket,
      fileBytes: fileBytes,
      fileName: fileName,
      folder: '${SupabaseConfig.currentUserId!}/videos',
    );
  }

  /// Upload chat file / document
  Future<String> uploadChatFile({
    required Uint8List fileBytes,
    required String fileName,
  }) async {
    return _uploadFile(
      bucketName: AppConstants.chatImagesBucket,
      fileBytes: fileBytes,
      fileName: fileName,
      folder: '${SupabaseConfig.currentUserId!}/files',
    );
  }

  /// Upload group image
  Future<String> uploadGroupImage({
    required String groupId,
    required Uint8List fileBytes,
    required String fileName,
  }) async {
    return _uploadFile(
      bucketName: AppConstants.profileImagesBucket,
      fileBytes: fileBytes,
      fileName: fileName,
      folder: 'groups/$groupId',
    );
  }

  /// Upload advertisement image
  Future<String> uploadAdvertisementImage(
    Uint8List fileBytes,
    String fileName,
  ) async {
    return _uploadFile(
      bucketName: AppConstants.advertisementsBucket,
      fileBytes: fileBytes,
      fileName: fileName,
      folder: SupabaseConfig.currentUserId!,
    );
  }

  /// Upload form file
  Future<String> uploadFormFile(Uint8List fileBytes, String fileName) async {
    return _uploadFile(
      bucketName: AppConstants.formUploadsBucket,
      fileBytes: fileBytes,
      fileName: fileName,
      folder: SupabaseConfig.currentUserId!,
    );
  }

  /// Generic file upload (supports bytes or File)
  Future<String> _uploadFile({
    required String bucketName,
    Uint8List? fileBytes,
    String? filePath,
    required String fileName,
    required String folder,
  }) async {
    try {
      // Generate unique filename
      final extension = fileName.split('.').last;
      final uniqueFileName = '${_uuid.v4()}.$extension';
      final path = '$folder/$uniqueFileName';

      if (filePath != null) {
        // Upload from path
        await _client.storage.from(bucketName).upload(
              path,
              File(filePath),
              fileOptions: FileOptions(
                upsert: false,
                contentType: _getContentType(extension),
              ),
            );
      } else if (fileBytes != null) {
        // Upload from bytes
        await _client.storage.from(bucketName).uploadBinary(
              path,
              fileBytes,
              fileOptions: FileOptions(
                upsert: false,
                contentType: _getContentType(extension),
              ),
            );
      } else {
        throw Exception('Neither fileBytes nor filePath provided');
      }

      // Get public URL
      final url = _client.storage.from(bucketName).getPublicUrl(path);
      return url;
    } catch (e) {
      throw Exception('Failed to upload file: $e');
    }
  }

  /// Delete file from storage
  Future<void> deleteFile(String bucketName, String path) async {
    try {
      await _client.storage.from(bucketName).remove([path]);
    } catch (e) {
      throw Exception('Failed to delete file: $e');
    }
  }

  /// Get content type from extension
  String _getContentType(String extension) {
    switch (extension.toLowerCase()) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'pdf':
        return 'application/pdf';
      case 'mp4':
        return 'video/mp4';
      case 'mov':
        return 'video/quicktime';
      case 'avi':
        return 'video/x-msvideo';
      case 'mkv':
        return 'video/x-matroska';
      case 'webm':
        return 'video/webm';
      default:
        return 'application/octet-stream';
    }
  }
}
