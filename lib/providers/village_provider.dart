import 'package:flutter/foundation.dart';
import '../models/village_model.dart';
import '../models/village_request_model.dart';
import '../services/village_service.dart';

class VillageProvider with ChangeNotifier {
  final VillageService _service = VillageService();

  List<VillageModel> _villages = [];
  List<VillageRequestModel> _pendingRequests = [];
  List<VillageRequestModel> _allRequests = [];
  bool _isLoading = false;
  String? _error;

  List<VillageModel> get villages => _villages;
  List<VillageRequestModel> get pendingRequests => _pendingRequests;
  List<VillageRequestModel> get allRequests => _allRequests;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get pendingCount => _pendingRequests.length;

  Future<void> loadVillages() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _villages = await _service.getActiveVillages();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadPendingRequests() async {
    try {
      _pendingRequests = await _service.getPendingRequests();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadAllRequests() async {
    _isLoading = true;
    notifyListeners();
    try {
      _allRequests = await _service.getAllRequests();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> submitRequest({
    required String requestedByUserId,
    required String proposedNameEn,
    String? proposedNameGu,
    String? district,
  }) async {
    try {
      await _service.submitRequest(
        requestedByUserId: requestedByUserId,
        proposedNameEn: proposedNameEn,
        proposedNameGu: proposedNameGu,
        district: district,
      );
      await loadPendingRequests();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> approveRequest(String requestId, String reviewerId) async {
    try {
      await _service.approveRequest(requestId, reviewerId);
      await Future.wait([loadVillages(), loadPendingRequests(), loadAllRequests()]);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> rejectRequest(String requestId, String reviewerId, String? note) async {
    try {
      await _service.rejectRequest(requestId, reviewerId, note);
      await Future.wait([loadPendingRequests(), loadAllRequests()]);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> addVillageDirectly({
    required String nameEn,
    String? nameGu,
    String? district,
    required String adminId,
  }) async {
    try {
      await _service.addVillage(
        nameEn: nameEn,
        nameGu: nameGu,
        district: district,
        adminId: adminId,
      );
      await Future.wait([loadVillages(), loadPendingRequests(), loadAllRequests()]);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateVillageDirectly({
    required String id,
    required String nameEn,
    String? nameGu,
    String? district,
  }) async {
    try {
      await _service.updateVillage(id: id, nameEn: nameEn, nameGu: nameGu, district: district);
      await Future.wait([loadVillages(), loadPendingRequests(), loadAllRequests()]);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteVillageDirectly(String id) async {
    try {
      await _service.deleteVillage(id);
      await Future.wait([loadVillages(), loadPendingRequests(), loadAllRequests()]);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
}
