import 'package:flutter/foundation.dart';
import '../models/family_model.dart';
import '../models/family_member_model.dart';
import '../services/family_service.dart';

/// Family and family member management provider
class FamilyProvider with ChangeNotifier {
  final FamilyService _familyService = FamilyService();

  FamilyModel? _currentFamily;
  List<FamilyMemberModel> _familyMembers = [];
  bool _isLoading = false;
  String? _error;

  FamilyModel? get currentFamily => _currentFamily;
  List<FamilyMemberModel> get familyMembers => _familyMembers;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Create family head record
  Future<bool> createFamily(Map<String, dynamic> familyData) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _currentFamily = await _familyService.createFamily(familyData);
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

  /// Load family by user ID
  Future<void> loadFamilyByUserId(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _currentFamily = await _familyService.getFamilyByUserId(userId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Update family data
  Future<bool> updateFamily(
      String familyId, Map<String, dynamic> updates) async {
    _error = null;
    try {
      await _familyService.updateFamily(familyId, updates);

      // Refresh current family if it's the same
      if (_currentFamily?.id == familyId) {
        await loadFamilyByUserId(_currentFamily!.userId);
      }

      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Add family member
  Future<bool> addFamilyMember(Map<String, dynamic> memberData) async {
    _error = null;
    try {
      final newMember = await _familyService.addFamilyMember(memberData);

      // Add to local list
      _familyMembers.add(newMember);

      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Load family members
  Future<void> loadFamilyMembers(String familyHeadId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _familyMembers = await _familyService.getFamilyMembers(familyHeadId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Update family member
  Future<bool> updateFamilyMember(
      String memberId, Map<String, dynamic> updates) async {
    _error = null;
    try {
      await _familyService.updateFamilyMember(memberId, updates);

      // Refresh family members if current family is loaded
      if (_currentFamily != null) {
        await loadFamilyMembers(_currentFamily!.id);
      }

      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Delete family member
  Future<bool> deleteFamilyMember(String memberId) async {
    _error = null;
    try {
      await _familyService.deleteFamilyMember(memberId);

      // Remove from local list
      _familyMembers.removeWhere((m) => m.id == memberId);

      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Clear family data
  void clearFamily() {
    _currentFamily = null;
    _familyMembers = [];
    notifyListeners();
  }
}
