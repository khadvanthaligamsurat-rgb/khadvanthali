import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/advertisement_model.dart';
import '../models/comment_model.dart';
import '../services/advertisement_service.dart';
import '../config/supabase_config.dart';

class AdvertisementProvider with ChangeNotifier {
  final AdvertisementService _service = AdvertisementService();

  List<AdvertisementModel> _advertisements = [];
  List<AdvertisementModel> _userAdvertisements = [];
  final Map<String, List<CommentModel>> _comments = {};
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _isActionLoading = false;
  String? _error;

  RealtimeChannel? _realtimeChannel;
  bool _realtimeActive = false;

  List<AdvertisementModel> get advertisements => _advertisements;
  List<AdvertisementModel> get userAdvertisements => _userAdvertisements;
  List<CommentModel> getComments(String adId) => _comments[adId] ?? [];
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isActionLoading => _isActionLoading;
  String? get error => _error;

  String? get _currentUserId => SupabaseConfig.client.auth.currentUser?.id;

  // ── Realtime ──────────────────────────────────────────────────────────────

  void _subscribeToRealtime() {
    if (_realtimeActive) return;
    _realtimeActive = true;

    _realtimeChannel = SupabaseConfig.client.channel('gam-ad-feed')
      ..onPostgresChanges(
        event: PostgresChangeEvent.insert,
        schema: 'public',
        table: 'advertisements',
        callback: _onAdInserted,
      )
      ..onPostgresChanges(
        event: PostgresChangeEvent.delete,
        schema: 'public',
        table: 'advertisements',
        callback: _onAdDeleted,
      )
      ..onPostgresChanges(
        event: PostgresChangeEvent.insert,
        schema: 'public',
        table: 'advertisement_comments',
        callback: _onCommentInserted,
      )
      ..subscribe();
  }

  Future<void> _onAdInserted(PostgresChangePayload payload) async {
    final id = payload.newRecord['id'] as String?;
    if (id == null || _advertisements.any((a) => a.id == id)) return;
    final ad = await _service.getAdvertisementById(id, currentUserId: _currentUserId);
    if (ad != null) {
      _advertisements.insert(0, ad);
      notifyListeners();
    }
  }

  void _onAdDeleted(PostgresChangePayload payload) {
    final id = payload.oldRecord['id'] as String?;
    if (id == null) return;
    _advertisements.removeWhere((a) => a.id == id);
    _userAdvertisements.removeWhere((a) => a.id == id);
    notifyListeners();
  }

  void _onCommentInserted(PostgresChangePayload payload) {
    final adId = payload.newRecord['advertisement_id'] as String?;
    final userId = payload.newRecord['user_id'] as String?;
    if (adId == null) return;
    // Skip own comments — already handled optimistically in addComment
    if (userId != null && userId == _currentUserId) return;

    final adIdx = _advertisements.indexWhere((a) => a.id == adId);
    if (adIdx != -1) {
      _advertisements[adIdx] = _advertisements[adIdx]
          .copyWith(commentCount: _advertisements[adIdx].commentCount + 1);
    }
    final userAdIdx = _userAdvertisements.indexWhere((a) => a.id == adId);
    if (userAdIdx != -1) {
      _userAdvertisements[userAdIdx] = _userAdvertisements[userAdIdx]
          .copyWith(commentCount: _userAdvertisements[userAdIdx].commentCount + 1);
    }
    // Reload the live comment thread if already open
    if (_comments.containsKey(adId)) loadComments(adId);
    notifyListeners();
  }

  // ── Feed ──────────────────────────────────────────────────────────────────

  Future<void> loadAdvertisements({int limit = 20}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _advertisements = await _service.getAdvertisements(
        limit: limit,
        currentUserId: _currentUserId,
      );
      _subscribeToRealtime();
    } catch (e) {
      _error = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadMoreAdvertisements({int limit = 20}) async {
    if (_advertisements.isEmpty || _isLoadingMore) return;
    _isLoadingMore = true;
    notifyListeners();
    try {
      final more = await _service.getAdvertisements(
        limit: limit,
        before: _advertisements.last.createdAt,
        currentUserId: _currentUserId,
      );
      _advertisements.addAll(more);
    } catch (e) {
      _error = e.toString();
    }
    _isLoadingMore = false;
    notifyListeners();
  }

  Future<void> loadUserAdvertisements(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _userAdvertisements = await _service.getUserAdvertisements(
        userId,
        currentUserId: _currentUserId,
      );
    } catch (e) {
      _error = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  // ── CRUD ──────────────────────────────────────────────────────────────────

  Future<bool> createAdvertisement({
    required String postedBy,
    required List<MediaItem> mediaItems,
    String? caption,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final newAd = await _service.createAdvertisement(
        postedBy: postedBy,
        mediaItems: mediaItems,
        caption: caption,
      );
      _advertisements.insert(0, newAd);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateAdvertisement(
      String adId, Map<String, dynamic> updates) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _service.updateAdvertisement(adId, updates);
      await loadAdvertisements();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteAdvertisement(String adId) async {
    _error = null;
    try {
      await _service.deleteAdvertisement(adId);
      _advertisements.removeWhere((ad) => ad.id == adId);
      _userAdvertisements.removeWhere((ad) => ad.id == adId);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // ── Likes ─────────────────────────────────────────────────────────────────

  Future<void> toggleLike(String adId) async {
    final userId = _currentUserId;
    if (userId == null) return;

    final idx = _advertisements.indexWhere((a) => a.id == adId);
    final userIdx = _userAdvertisements.indexWhere((a) => a.id == adId);

    if (idx == -1 && userIdx == -1) return;

    // Get the current like state
    final wasLiked = idx != -1
        ? _advertisements[idx].isLiked
        : _userAdvertisements[userIdx].isLiked;

    // Keep originals for rollback
    final originalAd = idx != -1 ? _advertisements[idx] : null;
    final originalUserAd = userIdx != -1 ? _userAdvertisements[userIdx] : null;

    // Optimistic update
    if (idx != -1) {
      final ad = _advertisements[idx];
      _advertisements[idx] = ad.copyWith(
        likeCount: wasLiked ? ad.likeCount - 1 : ad.likeCount + 1,
        isLiked: !wasLiked,
      );
    }
    if (userIdx != -1) {
      final ad = _userAdvertisements[userIdx];
      _userAdvertisements[userIdx] = ad.copyWith(
        likeCount: wasLiked ? ad.likeCount - 1 : ad.likeCount + 1,
        isLiked: !wasLiked,
      );
    }
    notifyListeners();

    try {
      await _service.toggleLike(adId, userId, wasLiked);
    } catch (e) {
      // Rollback
      if (idx != -1 && originalAd != null) {
        _advertisements[idx] = originalAd;
      }
      if (userIdx != -1 && originalUserAd != null) {
        _userAdvertisements[userIdx] = originalUserAd;
      }
      _error = e.toString();
      notifyListeners();
    }
  }

  // ── Comments ──────────────────────────────────────────────────────────────

  Future<void> loadComments(String adId) async {
    try {
      final comments = await _service.getComments(adId);
      final roots = comments.where((c) => c.parentId == null).toList();
      final replies = comments.where((c) => c.parentId != null).toList();
      _comments[adId] = roots.map((root) {
        return root.copyWith(
            replies: replies.where((r) => r.parentId == root.id).toList());
      }).toList();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<bool> addComment({
    required String adId,
    required String content,
    String? parentId,
  }) async {
    final userId = _currentUserId;
    if (userId == null) return false;

    _isActionLoading = true;
    notifyListeners();

    try {
      final newComment = await _service.addComment(
        adId: adId,
        userId: userId,
        content: content,
        parentId: parentId,
      );

      if (parentId == null) {
        _comments[adId] = [newComment, ...?_comments[adId]];
      } else {
        final list = _comments[adId] ?? [];
        final pIdx = list.indexWhere((c) => c.id == parentId);
        if (pIdx != -1) {
          list[pIdx] = list[pIdx]
              .copyWith(replies: [...list[pIdx].replies, newComment]);
        }
      }

      // Bump comment count in feed and user ads
      final adIdx = _advertisements.indexWhere((a) => a.id == adId);
      if (adIdx != -1) {
        _advertisements[adIdx] = _advertisements[adIdx]
            .copyWith(commentCount: _advertisements[adIdx].commentCount + 1);
      }
      final userAdIdx = _userAdvertisements.indexWhere((a) => a.id == adId);
      if (userAdIdx != -1) {
        _userAdvertisements[userAdIdx] = _userAdvertisements[userAdIdx]
            .copyWith(commentCount: _userAdvertisements[userAdIdx].commentCount + 1);
      }

      _isActionLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isActionLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ── Misc ──────────────────────────────────────────────────────────────────

  Future<void> refreshFeed() => loadAdvertisements();

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void clearAdvertisements() {
    _advertisements = [];
    _userAdvertisements = [];
    notifyListeners();
  }

  @override
  void dispose() {
    if (_realtimeChannel != null) {
      SupabaseConfig.client.removeChannel(_realtimeChannel!);
    }
    super.dispose();
  }
}
