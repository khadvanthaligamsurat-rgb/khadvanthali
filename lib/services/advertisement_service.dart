import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../models/advertisement_model.dart';

/// Advertisement management service
class AdvertisementService {
  final _client = SupabaseConfig.client;

  /// Create a new advertisement
  Future<AdvertisementModel> createAdvertisement({
    required String postedBy,
    required String imageUrl,
    String? caption,
  }) async {
    try {
      final data = await _client
          .from('advertisements')
          .insert({
            'posted_by': postedBy,
            'image_url': imageUrl,
            'caption': caption,
          })
          .select('''
        *,
        poster:users!advertisements_posted_by_fkey(id, email, full_name, profile_image_url)
      ''')
          .single();

      return AdvertisementModel.fromJson(data);
    } catch (e) {
      throw Exception('Failed to create advertisement: $e');
    }
  }

  /// Get all advertisements (feed)
  Future<List<AdvertisementModel>> getAdvertisements({
    int limit = 20,
    DateTime? before,
  }) async {
    try {
      var query = _client.from('advertisements').select('''
            *,
            poster:users!advertisements_posted_by_fkey(id, email, full_name, profile_image_url)
          ''');

      if (before != null) {
        query = query.lt('created_at', before.toIso8601String());
      }

      final data = await query
          .order('created_at', ascending: false)
          .limit(limit);

      return (data as List)
          .map((json) => AdvertisementModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to get advertisements: $e');
    }
  }

  /// Get advertisement by ID
  Future<AdvertisementModel?> getAdvertisementById(String adId) async {
    try {
      final data = await _client
          .from('advertisements')
          .select('''
            *,
            poster:users!advertisements_posted_by_fkey(id, email, full_name, profile_image_url)
          ''')
          .eq('id', adId)
          .single();

      return AdvertisementModel.fromJson(data);
    } catch (e) {
      return null;
    }
  }

  /// Get advertisements by user
  Future<List<AdvertisementModel>> getUserAdvertisements(String userId) async {
    try {
      final data = await _client
          .from('advertisements')
          .select('''
            *,
            poster:users!advertisements_posted_by_fkey(id, email, full_name, profile_image_url)
          ''')
          .eq('posted_by', userId)
          .order('created_at', ascending: false);

      return (data as List)
          .map((json) => AdvertisementModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to get user advertisements: $e');
    }
  }

  /// Update advertisement caption
  Future<void> updateAdvertisement(
    String adId,
    Map<String, dynamic> updates,
  ) async {
    try {
      await _client.from('advertisements').update(updates).eq('id', adId);
    } catch (e) {
      throw Exception('Failed to update advertisement: $e');
    }
  }

  /// Delete advertisement
  Future<void> deleteAdvertisement(String adId) async {
    try {
      await _client.from('advertisements').delete().eq('id', adId);
    } catch (e) {
      throw Exception('Failed to delete advertisement: $e');
    }
  }

  /// Get total advertisement count
  Future<int> getTotalAdvertisementCount() async {
    try {
      final count = await _client
          .from('advertisements')
          .count(CountOption.exact);

      return count;
    } catch (e) {
      return 0;
    }
  }

  /// Get user advertisement count
  Future<int> getUserAdvertisementCount(String userId) async {
    try {
      final count = await _client
          .from('advertisements')
          .count(CountOption.exact)
          .eq('posted_by', userId);

      return count;
    } catch (e) {
      return 0;
    }
  }
}
