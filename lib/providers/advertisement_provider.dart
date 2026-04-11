import 'package:flutter/foundation.dart';
import '../models/advertisement_model.dart';
import '../models/comment_model.dart';
import '../services/advertisement_service.dart';
import '../config/supabase_config.dart';

/// Advertisement feed provider
class AdvertisementProvider with ChangeNotifier {
  final AdvertisementService _advertisementService = AdvertisementService();

  List<AdvertisementModel> _advertisements = [];
  List<AdvertisementModel> _userAdvertisements = [];
  Map<String, List<CommentModel>> _comments = {}; // adId -> comments
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _error;

  List<AdvertisementModel> get advertisements => _advertisements;
  List<AdvertisementModel> get userAdvertisements => _userAdvertisements;
  List<CommentModel> getComments(String adId) => _comments[adId] ?? [];
  bool _isActionLoading = false;
  bool get isActionLoading => _isActionLoading;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get error => _error;

  String? get _currentUserId => SupabaseConfig.client.auth.currentUser?.id;

  /// Load advertisement feed
  Future<void> loadAdvertisements({int limit = 20}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _advertisements = await _advertisementService.getAdvertisements(
        limit: limit,
        currentUserId: _currentUserId,
      );
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load more advertisements (pagination)
  Future<void> loadMoreAdvertisements({int limit = 20}) async {
    if (_advertisements.isEmpty || _isLoadingMore) return;

    _isLoadingMore = true;
    notifyListeners();

    try {
      // Get oldest ad timestamp
      final oldestAd = _advertisements.last;

      final moreAds = await _advertisementService.getAdvertisements(
        limit: limit,
        before: oldestAd.createdAt,
        currentUserId: _currentUserId,
      );

      // Add to end
      _advertisements.addAll(moreAds);

      _isLoadingMore = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  /// Load user's advertisements
  Future<void> loadUserAdvertisements(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _userAdvertisements = await _advertisementService.getUserAdvertisements(
        userId,
      );
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Toggle like on advertisement
  Future<void> toggleLike(String adId) async {
    final userId = _currentUserId;
    if (userId == null) return;

    // Optimistic update
    final adIndex = _advertisements.indexWhere((ad) => ad.id == adId);
    if (adIndex == -1) return;

    final ad = _advertisements[adIndex];
    final wasLiked = ad.isLiked;
    
    // Update local state
    _advertisements[adIndex] = AdvertisementModel(
      id: ad.id,
      userId: ad.userId,
      imageUrl: ad.imageUrl,
      caption: ad.caption,
      width: ad.width,
      height: ad.height,
      createdAt: ad.createdAt,
      updatedAt: ad.updatedAt,
      commentCount: ad.commentCount,
      likeCount: wasLiked ? ad.likeCount - 1 : ad.likeCount + 1,
      isLiked: !wasLiked,
      userName: ad.userName,
      userEmail: ad.userEmail,
      userProfileImage: ad.userProfileImage,
    );
    notifyListeners();

    try {
      await _advertisementService.toggleLike(adId, userId, wasLiked);
    } catch (e) {
      // Rollback on error
      _advertisements[adIndex] = ad;
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Load comments for an advertisement
  Future<void> loadComments(String adId) async {
    try {
      final comments = await _advertisementService.getComments(adId);
      
      // Organise comments and replies
      final rootComments = comments.where((c) => c.parentId == null).toList();
      final replies = comments.where((c) => c.parentId != null).toList();
      
      final mappedComments = rootComments.map((root) {
        return root.copyWith(
          replies: replies.where((r) => r.parentId == root.id).toList(),
        );
      }).toList();

      _comments[adId] = mappedComments;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Add a comment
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
      final newComment = await _advertisementService.addComment(
        adId: adId,
        userId: userId,
        content: content,
        parentId: parentId,
      );

      // Update local state
      if (parentId == null) {
        _comments[adId] = [newComment, ...?_comments[adId]];
      } else {
        // Find parent and add to replies
        final adComments = _comments[adId] ?? [];
        final parentIndex = adComments.indexWhere((c) => c.id == parentId);
        if (parentIndex != -1) {
          final parent = adComments[parentIndex];
          adComments[parentIndex] = parent.copyWith(
            replies: [...parent.replies, newComment],
          );
        }
      }

      // Update ad comment count in feed
      final adIndex = _advertisements.indexWhere((ad) => ad.id == adId);
      if (adIndex != -1) {
        final ad = _advertisements[adIndex];
        _advertisements[adIndex] = AdvertisementModel(
          id: ad.id,
          userId: ad.userId,
          imageUrl: ad.imageUrl,
          caption: ad.caption,
          width: ad.width,
          height: ad.height,
          createdAt: ad.createdAt,
          updatedAt: ad.updatedAt,
          commentCount: ad.commentCount + 1,
          likeCount: ad.likeCount,
          isLiked: ad.isLiked,
          userName: ad.userName,
          userEmail: ad.userEmail,
          userProfileImage: ad.userProfileImage,
        );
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

  /// Create advertisement
  Future<bool> createAdvertisement({
    required String postedBy,
    required String imageUrl,
    int? width,
    int? height,
    String? caption,
  }) async {
    _error = null;
    try {
      final newAd = await _advertisementService.createAdvertisement(
        postedBy: postedBy,
        imageUrl: imageUrl,
        width: width,
        height: height,
        caption: caption,
      );

      // Add to beginning of feed
      _advertisements.insert(0, newAd);

      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Update advertisement
  Future<bool> updateAdvertisement(
    String adId,
    Map<String, dynamic> updates,
  ) async {
    _error = null;
    try {
      await _advertisementService.updateAdvertisement(adId, updates);

      // Refresh the feed
      await loadAdvertisements();

      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Delete advertisement
  Future<bool> deleteAdvertisement(String adId) async {
    _error = null;
    try {
      await _advertisementService.deleteAdvertisement(adId);

      // Remove from lists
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

  /// Refresh feed
  Future<void> refreshFeed() async {
    await loadAdvertisements();
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Clear advertisements
  void clearAdvertisements() {
    _advertisements = [];
    _userAdvertisements = [];
    notifyListeners();
  }
}
