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
    String familyId,
    Map<String, dynamic> updates,
  ) async {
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

  /// Create or update family (upsert operation)
  Future<bool> createOrUpdateFamily(Map<String, dynamic> familyData) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Check if family already exists for this user
      final existingFamily = await _familyService.getFamilyByUserId(
        familyData['user_id'] as String,
      );

      if (existingFamily != null) {
        // Update existing family
        await _familyService.updateFamily(existingFamily.id, familyData);
        // Ensure user is marked as family head (in case they were partially registered)
        await _familyService.markUserAsFamilyHead(familyData['user_id'] as String);
        
        _currentFamily = await _familyService.getFamilyByUserId(
          familyData['user_id'] as String,
        );
      } else {
        // Create new family
        _currentFamily = await _familyService.createFamily(familyData);
      }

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

  /// Mark user as family head in users table
  Future<bool> markUserAsFamilyHead(String userId) async {
    try {
      await _familyService.markUserAsFamilyHead(userId);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    }
  }

  /// Add family member
  Future<bool> addFamilyMember(Map<String, dynamic> memberData) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final newMember = await _familyService.addFamilyMember(memberData);
      _familyMembers.add(newMember);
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

  /// Add family member and return the created model (needed for couple linking)
  Future<FamilyMemberModel?> addFamilyMemberAndReturn(Map<String, dynamic> memberData) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final newMember = await _familyService.addFamilyMember(memberData);
      _familyMembers.add(newMember);
      _isLoading = false;
      notifyListeners();
      return newMember;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  /// Automatically add family head as a member
  Future<bool> addFamilyHeadAsMember() async {
    if (_currentFamily == null) return false;

    // Check if head is already added
    if (_familyMembers.any((m) => m.relationship == 'Self')) {
      return true;
    }

    // Split name into first and last name
    final nameParts = _currentFamily!.fullName.split(' ');
    final firstName = nameParts.first;
    final surname = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';

    final memberData = {
      'family_head_id': _currentFamily!.userId,
      'first_name': firstName,
      'surname': surname,
      'email':
          'head_${_currentFamily!.userId}@placeholder.com', // Placeholder or null depending on schema
      'mobile_number': _currentFamily!.mobileNumber,
      'relationship': 'Self',
      'gender': _currentFamily!.gender,
      'marital_status': _currentFamily!.maritalStatus.value,
      'date_of_birth': _currentFamily!.dateOfBirth.toIso8601String().split(
        'T',
      )[0],
      'blood_group': _currentFamily!.bloodGroup?.value,
      'profile_image_url': _currentFamily!.profileImageUrl,
    };

    return await addFamilyMember(memberData);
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
    String memberId,
    Map<String, dynamic> updates,
  ) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _familyService.updateFamilyMember(memberId, updates);

      // Refresh family members if current family is loaded
      if (_currentFamily != null) {
        await loadFamilyMembers(_currentFamily!.userId);
      }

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

  /// Delete family member
  Future<bool> deleteFamilyMember(String memberId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _familyService.deleteFamilyMember(memberId);

      // Remove from local list
      _familyMembers.removeWhere((m) => m.id == memberId);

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

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Check if email is available
  Future<bool> isEmailAvailable(String email) async {
    try {
      return await _familyService.isEmailAvailable(email);
    } catch (e) {
      return false;
    }
  }

  /// Link two members as a couple (assigns shared couple_id to both)
  Future<bool> linkCouple(String member1Id, String member2Id) async {
    try {
      await _familyService.linkCouple(member1Id, member2Id);
      if (_currentFamily != null) {
        await loadFamilyMembers(_currentFamily!.userId);
      }
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Unlink a member from their partner (clears couple_id + sets both to unmarried)
  Future<bool> unlinkCouple(String memberId) async {
    try {
      await _familyService.unlinkCouple(memberId);
      if (_currentFamily != null) {
        await loadFamilyMembers(_currentFamily!.userId);
      }
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Get the partner of a member (other member with same couple_id)
  Future<FamilyMemberModel?> getPartner(String memberId) async {
    return _familyService.getPartner(memberId);
  }

  /// Clear family data
  void clearFamily() {
    _currentFamily = null;
    _familyMembers = [];
    notifyListeners();
  }
}
