import 'package:flutter/foundation.dart';
import '../models/advertisement_model.dart';
import '../services/advertisement_service.dart';

/// Advertisement feed provider
class AdvertisementProvider with ChangeNotifier {
  final AdvertisementService _advertisementService = AdvertisementService();

  List<AdvertisementModel> _advertisements = [];
  List<AdvertisementModel> _userAdvertisements = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _error;

  List<AdvertisementModel> get advertisements => _advertisements;
  List<AdvertisementModel> get userAdvertisements => _userAdvertisements;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get error => _error;

  /// Load advertisement feed
  Future<void> loadAdvertisements({int limit = 20}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _advertisements = await _advertisementService.getAdvertisements(
        limit: limit,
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
      _userAdvertisements =
          await _advertisementService.getUserAdvertisements(userId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Create advertisement
  Future<bool> createAdvertisement({
    required String postedBy,
    required String imageUrl,
    String? caption,
  }) async {
    _error = null;
    try {
      final newAd = await _advertisementService.createAdvertisement(
        postedBy: postedBy,
        imageUrl: imageUrl,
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
