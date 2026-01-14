import 'package:flutter/foundation.dart';
import '../models/group_model.dart';
import '../services/group_service.dart';

/// Group management provider
class GroupProvider with ChangeNotifier {
  final GroupService _groupService = GroupService();

  List<GroupModel> _userGroups = [];
  List<GroupModel> _allGroups = [];
  GroupModel? _selectedGroup;
  List<Map<String, dynamic>> _groupMembers = [];
  bool _isLoading = false;
  String? _error;

  List<GroupModel> get userGroups => _userGroups;
  List<GroupModel> get allGroups => _allGroups;
  GroupModel? get selectedGroup => _selectedGroup;
  List<Map<String, dynamic>> get groupMembers => _groupMembers;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Create a new group
  Future<bool> createGroup({
    required String name,
    required String createdBy,
    String? description,
    String? imageUrl,
    bool isDefault = false,
  }) async {
    _error = null;
    try {
      final newGroup = await _groupService.createGroup(
        name: name,
        createdBy: createdBy,
        description: description,
        imageUrl: imageUrl,
        isDefault: isDefault,
      );

      // Add to all groups list
      _allGroups.insert(0, newGroup);

      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Load all groups (admin only)
  Future<void> loadAllGroups() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _allGroups = await _groupService.getAllGroups();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load user's groups
  Future<void> loadUserGroups(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _userGroups = await _groupService.getUserGroups(userId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Set user groups directly (for custom filtering)
  void setUserGroups(List<GroupModel> groups) {
    _userGroups = groups;
    _isLoading = false;
    notifyListeners();
  }

  /// Select a group
  Future<void> selectGroup(String groupId) async {
    _error = null;
    try {
      _selectedGroup = await _groupService.getGroupById(groupId);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Update group
  Future<bool> updateGroup(String groupId, Map<String, dynamic> updates) async {
    _error = null;
    try {
      await _groupService.updateGroup(groupId, updates);

      // Refresh selected group if it's the same
      if (_selectedGroup?.id == groupId) {
        await selectGroup(groupId);
      }

      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Delete group
  Future<bool> deleteGroup(String groupId) async {
    _error = null;
    try {
      await _groupService.deleteGroup(groupId);

      // Remove from lists
      _allGroups.removeWhere((g) => g.id == groupId);
      _userGroups.removeWhere((g) => g.id == groupId);

      // Clear selected group if it was deleted
      if (_selectedGroup?.id == groupId) {
        _selectedGroup = null;
      }

      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Load group members
  Future<void> loadGroupMembers(String groupId) async {
    _error = null;
    try {
      _groupMembers = await _groupService.getGroupMembers(groupId);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Add user to group
  Future<bool> addUserToGroup({
    required String groupId,
    required String userId,
  }) async {
    _error = null;
    try {
      await _groupService.addUserToGroup(groupId: groupId, userId: userId);

      // Refresh group members if viewing this group
      if (_selectedGroup?.id == groupId) {
        await loadGroupMembers(groupId);
      }

      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Remove user from group
  Future<bool> removeUserFromGroup({
    required String groupId,
    required String userId,
  }) async {
    _error = null;
    try {
      await _groupService.removeUserFromGroup(groupId: groupId, userId: userId);

      // Refresh group members if viewing this group
      if (_selectedGroup?.id == groupId) {
        await loadGroupMembers(groupId);
      }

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

  /// Clear selected group
  void clearSelectedGroup() {
    _selectedGroup = null;
    _groupMembers = [];
    notifyListeners();
  }
}
