import '../config/supabase_config.dart';
import '../models/advertisement_model.dart';
import '../models/comment_model.dart';

/// Advertisement / community-post service
class AdvertisementService {
  final _client = SupabaseConfig.client;

  // Supabase needs the explicit FK hint when multiple relationships exist
  // between advertisements and users (user_id FK + advertisement_likes).
  static const _posterEmbed =
      'poster:users!advertisements_user_id_fkey(id, email, full_name, profile_image_url)';

  /// Create a new post with one or more media items
  Future<AdvertisementModel> createAdvertisement({
    required String postedBy,
    required List<MediaItem> mediaItems,
    String? caption,
  }) async {
    try {
      final data = await _client.from('advertisements').insert({
        'user_id': postedBy,
        'media_items': mediaItems.map((e) => e.toJson()).toList(),
        'caption': caption,
      }).select('*, $_posterEmbed').single();

      final map = Map<String, dynamic>.from(data);
      map['comment_count'] = 0;
      map['like_count'] = 0;
      map['is_liked'] = false;
      return AdvertisementModel.fromJson(map);
    } catch (e) {
      throw Exception('Failed to create post: $e');
    }
  }

  /// Get paginated feed
  Future<List<AdvertisementModel>> getAdvertisements({
    int limit = 20,
    DateTime? before,
    String? currentUserId,
  }) async {
    try {
      var query = _client.from('advertisements').select(
            '*, $_posterEmbed, '
            'comment_count:advertisement_comments(count), '
            'like_count:advertisement_likes(count)',
          );

      if (before != null) {
        query = query.lt('created_at', before.toIso8601String());
      }

      final data = await query
          .order('created_at', ascending: false)
          .limit(limit) as List;

      // Fetch which ads the current user liked (separate query — no ambiguous join)
      Set<String> likedIds = {};
      if (currentUserId != null && data.isNotEmpty) {
        final adIds = data.map((d) => d['id'] as String).toList();
        final likes = await _client
            .from('advertisement_likes')
            .select('advertisement_id')
            .eq('user_id', currentUserId)
            .inFilter('advertisement_id', adIds) as List;
        likedIds =
            Set.from(likes.map((l) => l['advertisement_id'] as String));
      }

      return data.map((json) {
        final map = Map<String, dynamic>.from(json);
        map['comment_count'] =
            (json['comment_count'] as List).first['count'];
        map['like_count'] = (json['like_count'] as List).first['count'];
        map['is_liked'] = likedIds.contains(json['id']);
        return AdvertisementModel.fromJson(map);
      }).toList();
    } catch (e) {
      throw Exception('Failed to get posts: $e');
    }
  }

  /// Get posts by a specific user
  Future<List<AdvertisementModel>> getUserAdvertisements(
    String userId, {
    String? currentUserId,
  }) async {
    try {
      final data = await _client.from('advertisements').select(
            '*, $_posterEmbed, '
            'comment_count:advertisement_comments(count), '
            'like_count:advertisement_likes(count)',
          ).eq('user_id', userId).order('created_at', ascending: false)
          as List;

      // Fetch which ads the current user liked
      Set<String> likedIds = {};
      if (currentUserId != null && data.isNotEmpty) {
        final adIds = data.map((d) => d['id'] as String).toList();
        final likes = await _client
            .from('advertisement_likes')
            .select('advertisement_id')
            .eq('user_id', currentUserId)
            .inFilter('advertisement_id', adIds) as List;
        likedIds =
            Set.from(likes.map((l) => l['advertisement_id'] as String));
      }

      return data.map((json) {
        final map = Map<String, dynamic>.from(json);
        map['comment_count'] =
            (json['comment_count'] as List).first['count'];
        map['like_count'] = (json['like_count'] as List).first['count'];
        map['is_liked'] = likedIds.contains(json['id']);
        return AdvertisementModel.fromJson(map);
      }).toList();
    } catch (e) {
      throw Exception('Failed to get user posts: $e');
    }
  }

  /// Toggle like
  Future<bool> toggleLike(
      String adId, String userId, bool isLiked) async {
    try {
      if (isLiked) {
        await _client
            .from('advertisement_likes')
            .delete()
            .eq('advertisement_id', adId)
            .eq('user_id', userId);
        return false;
      } else {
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

  /// Get a single post by ID (used by realtime to fetch full data after INSERT)
  Future<AdvertisementModel?> getAdvertisementById(
      String id, {String? currentUserId}) async {
    try {
      final data = await _client.from('advertisements').select(
            '*, $_posterEmbed, '
            'comment_count:advertisement_comments(count), '
            'like_count:advertisement_likes(count)',
          ).eq('id', id).single();

      bool isLiked = false;
      if (currentUserId != null) {
        final likes = await _client
            .from('advertisement_likes')
            .select('advertisement_id')
            .eq('user_id', currentUserId)
            .eq('advertisement_id', id) as List;
        isLiked = likes.isNotEmpty;
      }

      final map = Map<String, dynamic>.from(data);
      map['comment_count'] = (data['comment_count'] as List).first['count'];
      map['like_count'] = (data['like_count'] as List).first['count'];
      map['is_liked'] = isLiked;
      return AdvertisementModel.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  /// Get comments for a post
  Future<List<CommentModel>> getComments(String adId) async {
    try {
      final data = await _client
          .from('advertisement_comments')
          .select('*, user:users(id, full_name, profile_image_url)')
          .eq('advertisement_id', adId)
          .order('created_at', ascending: true) as List;

      return data.map((json) => CommentModel.fromJson(json)).toList();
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
      }).select('*, user:users(id, full_name, profile_image_url)').single();

      return CommentModel.fromJson(data);
    } catch (e) {
      throw Exception('Failed to add comment: $e');
    }
  }

  /// Delete a comment
  Future<void> deleteComment(String commentId) async {
    try {
      await _client
          .from('advertisement_comments')
          .delete()
          .eq('id', commentId);
    } catch (e) {
      throw Exception('Failed to delete comment: $e');
    }
  }

  /// Update post (caption and/or media_items)
  Future<void> updateAdvertisement(
      String adId, Map<String, dynamic> updates) async {
    try {
      await _client.from('advertisements').update(updates).eq('id', adId);
    } catch (e) {
      throw Exception('Failed to update post: $e');
    }
  }

  /// Delete a post
  Future<void> deleteAdvertisement(String adId) async {
    try {
      await _client.from('advertisements').delete().eq('id', adId);
    } catch (e) {
      throw Exception('Failed to delete post: $e');
    }
  }
}
