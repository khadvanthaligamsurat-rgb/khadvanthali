import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../config/supabase_config.dart';
import '../config/app_constants.dart';
import '../models/celebration_model.dart';

class CelebrationService {
  final SupabaseClient _client = SupabaseConfig.client;
  final Uuid _uuid = const Uuid();

  static const _table = 'celebrations';

  Future<List<CelebrationModel>> loadActive() async {
    final rows = await _client
        .from(_table)
        .select()
        .eq('is_active', true)
        .order('created_at', ascending: false);
    return (rows as List).map((r) => CelebrationModel.fromJson(r)).toList();
  }

  Future<List<CelebrationModel>> loadAll() async {
    final rows = await _client
        .from(_table)
        .select()
        .order('created_at', ascending: false);
    return (rows as List).map((r) => CelebrationModel.fromJson(r)).toList();
  }

  Future<CelebrationModel> create({
    required String title,
    String? description,
    required List<String> imageUrls,
    required String uploadedById,
  }) async {
    final data = {
      'title': title,
      'description': description,
      'image_urls': imageUrls,
      'is_active': true,
      'uploaded_by_id': uploadedById,
    };
    final row = await _client.from(_table).insert(data).select().single();
    return CelebrationModel.fromJson(row);
  }

  Future<void> toggleActive(String id, bool isActive) async {
    await _client.from(_table).update({'is_active': isActive}).eq('id', id);
  }

  Future<void> delete(String id) async {
    await _client.from(_table).delete().eq('id', id);
  }

  Future<String> uploadImage(Uint8List bytes, String fileName) async {
    final ext = fileName.split('.').last;
    final path = '${SupabaseConfig.currentUserId!}/${_uuid.v4()}.$ext';
    await _client.storage
        .from(AppConstants.celebrationsBucket)
        .uploadBinary(path, bytes,
            fileOptions: FileOptions(
              upsert: false,
              contentType: _contentType(ext),
            ));
    return _client.storage
        .from(AppConstants.celebrationsBucket)
        .getPublicUrl(path);
  }

  String _contentType(String ext) {
    switch (ext.toLowerCase()) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      default:
        return 'image/jpeg';
    }
  }
}
