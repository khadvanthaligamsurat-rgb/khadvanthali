import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../models/advertisement_model.dart';
import '../models/comment_model.dart';

/// Advertisement management service
class AdvertisementService {
  final _client = SupabaseConfig.client;

  /// Create a new advertisement
  Future<AdvertisementModel> createAdvertisement({
    required String postedBy,
    required String imageUrl,
    int? width,
    int? height,
    String? caption,
  }) async {
    try {
      final data = await _client
          .rpc('create_advertisement_rpc', params: {
            'p_user_id': postedBy,
            'p_image_url': imageUrl,
            'p_caption': caption,
            'p_width': width,
            'p_height': height,
          });

      return AdvertisementModel.fromJson(data);
    } catch (e) {
      throw Exception('Failed to create advertisement: $e');
    }
  }

  /// Get all advertisements (feed)
  Future<List<AdvertisementModel>> getAdvertisements({
    int limit = 20,
    DateTime? before,
    String? currentUserId,
  }) async {
    try {
      final data = await _client.rpc('get_advertisements_with_metadata', params: {
        'p_limit': limit,
        'p_before': before?.toIso8601String(),
        'p_current_user_id': currentUserId,
      });

      return (data as List)
          .map((json) => AdvertisementModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to get advertisements: $e');
    }
  }

  /// Get advertisement by ID
  Future<AdvertisementModel?> getAdvertisementById(String adId, {String? currentUserId}) async {
    try {
      // We can use the same RPC but filter by ID if we want, or just select
      // For simplicity, let's use select but add the counts if needed
      // Or just call the RPC and filter locally for now, or just use select
      final data = await _client
          .from('advertisements')
          .select('''
            *,
            poster:users(id, email, full_name, profile_image_url),
            comment_count:advertisement_comments(count),
            like_count:advertisement_likes(count),
            is_liked:advertisement_likes!left(user_id)
          ''')
          .eq('id', adId)
          .eq('advertisement_likes.user_id', currentUserId ?? '')
          .single();

      // Flat mapping for count and is_liked
      final map = Map<String, dynamic>.from(data);
      map['comment_count'] = (data['comment_count'] as List).first['count'];
      map['like_count'] = (data['like_count'] as List).first['count'];
      map['is_liked'] = (data['is_liked'] as List).isNotEmpty;

      return AdvertisementModel.fromJson(map);
    } catch (e) {
      return null;
    }
  }

  /// Get advertisements by user
  Future<List<AdvertisementModel>> getUserAdvertisements(String userId) async {
    try {
      // Using select with counts
      final data = await _client
          .from('advertisements')
          .select('''
            *,
            poster:users(id, email, full_name, profile_image_url),
            comment_count:advertisement_comments(count),
            like_count:advertisement_likes(count)
          ''')
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return (data as List).map((json) {
        final map = Map<String, dynamic>.from(json);
        map['comment_count'] = (json['comment_count'] as List).first['count'];
        map['like_count'] = (json['like_count'] as List).first['count'];
        map['is_liked'] = false; // Not needed for user's own ads usually
        return AdvertisementModel.fromJson(map);
      }).toList();
    } catch (e) {
      throw Exception('Failed to get user advertisements: $e');
    }
  }

  /// Toggle like on advertisement
  Future<bool> toggleLike(String adId, String userId, bool isLiked) async {
    try {
      if (isLiked) {
        // Unlike
        await _client
            .from('advertisement_likes')
            .delete()
            .eq('advertisement_id', adId)
            .eq('user_id', userId);
        return false;
      } else {
        // Like
        await _client.from('advertisement_likes').insert({
          'advertisement_id': adId,
          'user_id': userId,
        });
        return true;
      }
    } catch (e) {
      throw Exception('Failed to toggle like: $e');
    }
  }

  /// Get comments for an advertisement
  Future<List<CommentModel>> getComments(String adId) async {
    try {
      final data = await _client
          .from('advertisement_comments')
          .select('''
            *,
            user:users(id, full_name, profile_image_url)
          ''')
          .eq('advertisement_id', adId)
          .order('created_at', ascending: true);

      return (data as List)
          .map((json) => CommentModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to get comments: $e');
    }
  }

  /// Add a comment
  Future<CommentModel> addComment({
    required String adId,
    required String userId,
    required String content,
    String? parentId,
  }) async {
    try {
      final data = await _client.from('advertisement_comments').insert({
        'advertisement_id': adId,
        'user_id': userId,
        'parent_id': parentId,
        'content': content,
      }).select('''
            *,
            user:users(id, full_name, profile_image_url)
          ''').single();

      return CommentModel.fromJson(data);
    } catch (e) {
      throw Exception('Failed to add comment: $e');
    }
  }

  /// Delete a comment
  Future<void> deleteComment(String commentId) async {
    try {
      await _client.from('advertisement_comments').delete().eq('id', commentId);
    } catch (e) {
      throw Exception('Failed to delete comment: $e');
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
          .eq('user_id', userId);

      return count;
    } catch (e) {
      return 0;
    }
  }
}
