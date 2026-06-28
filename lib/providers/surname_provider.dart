import 'package:flutter/foundation.dart';
import '../models/surname_model.dart';
import '../models/surname_request_model.dart';
import '../services/surname_service.dart';

class SurnameProvider with ChangeNotifier {
  final SurnameService _service = SurnameService();

  List<SurnameModel> _surnames = [];
  List<SurnameRequestModel> _pendingRequests = [];
  List<SurnameRequestModel> _allRequests = [];
  bool _isLoading = false;
  String? _error;

  List<SurnameModel> get surnames => _surnames;
  List<SurnameRequestModel> get pendingRequests => _pendingRequests;
  List<SurnameRequestModel> get allRequests => _allRequests;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get pendingCount => _pendingRequests.length;

  Future<void> loadSurnames() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _surnames = await _service.getActiveSurnames();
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
    required String requestType,
    String? existingSurnameId,
    required String proposedNameEn,
    String? proposedNameGu,
  }) async {
    try {
      await _service.submitRequest(
        requestedByUserId: requestedByUserId,
        requestType: requestType,
        existingSurnameId: existingSurnameId,
        proposedNameEn: proposedNameEn,
        proposedNameGu: proposedNameGu,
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
      await Future.wait([loadSurnames(), loadPendingRequests(), loadAllRequests()]);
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

  Future<bool> addSurnameDirectly({
    required String nameEn,
    String? nameGu,
    required String adminId,
  }) async {
    try {
      await _service.addSurname(nameEn: nameEn, nameGu: nameGu, adminId: adminId);
      await Future.wait([loadSurnames(), loadPendingRequests(), loadAllRequests()]);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateSurnameDirectly({
    required String id,
    required String nameEn,
    String? nameGu,
  }) async {
    try {
      await _service.updateSurname(id: id, nameEn: nameEn, nameGu: nameGu);
      await Future.wait([loadSurnames(), loadPendingRequests(), loadAllRequests()]);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteSurnameDirectly(String id) async {
    try {
      await _service.deleteSurname(id);
      await Future.wait([loadSurnames(), loadPendingRequests(), loadAllRequests()]);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
}
