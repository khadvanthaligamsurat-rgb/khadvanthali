import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../config/supabase_config.dart';
import '../config/app_constants.dart';
import '../models/app_build_model.dart';

class AppBuildService {
  final SupabaseClient _client = SupabaseConfig.client;
  final Uuid _uuid = const Uuid();

  /// Fetch all builds ordered by newest first
  Future<List<AppBuildModel>> getAllBuilds() async {
    final rows = await _client
        .from('app_builds')
        .select()
        .order('created_at', ascending: false);
    return rows.map((r) => AppBuildModel.fromJson(r)).toList();
  }

  /// Fetch the latest build published by the admins
  Future<AppBuildModel?> getLatestBuild() async {
    try {
      final rows = await _client
          .from('app_builds')
          .select()
          .order('created_at', ascending: false)
          .limit(1);
      if (rows.isEmpty) return null;
      return AppBuildModel.fromJson(rows.first);
    } catch (_) {
      return null;
    }
  }

  /// Upload the Android APK file to the dedicated app-builds bucket.
  /// Throws a user-friendly message on 413 (file too large).
  Future<String> uploadBuildApk(Uint8List bytes, String fileName) async {
    final fileSizeMb = (bytes.lengthInBytes / 1024 / 1024).toStringAsFixed(1);

    try {
      final ext = fileName.split('.').last;
      final path = '${_uuid.v4()}.$ext';

      await _client.storage.from(AppConstants.appBuildsBucket).uploadBinary(
        path,
        bytes,
        fileOptions: const FileOptions(
          upsert: false,
          contentType: 'application/vnd.android.package-archive',
        ),
      );

      return _client.storage.from(AppConstants.appBuildsBucket).getPublicUrl(path);
    } on StorageException catch (e) {
      if (e.statusCode == '413' || (e.message.contains('413') || e.message.toLowerCase().contains('too large') || e.message.toLowerCase().contains('exceeded'))) {
        throw Exception(
          'APK file ($fileSizeMb MB) is too large for direct upload.\n\n'
          'Please use the "Paste Link" tab instead:\n'
          '1. Upload the APK to Google Drive or GitHub Releases\n'
          '2. Copy the direct download link\n'
          '3. Paste it in the "Paste Link" tab',
        );
      }
      throw Exception('Upload failed: ${e.message}');
    } catch (e) {
      throw Exception('Upload failed: $e');
    }
  }

  /// Add a new build record to the database
  Future<AppBuildModel> publishBuild({
    required String versionName,
    required int versionCode,
    required String downloadUrl,
    String? notes,
    bool isForceUpdate = false,
  }) async {
    final data = {
      'version_name': versionName,
      'version_code': versionCode,
      'download_url': downloadUrl,
      'notes': notes,
      'is_force_update': isForceUpdate,
    };
    final row = await _client.from('app_builds').insert(data).select().single();
    return AppBuildModel.fromJson(row);
  }
}
