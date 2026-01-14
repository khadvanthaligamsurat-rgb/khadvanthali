import 'package:flutter/foundation.dart';
import '../models/approval_request_model.dart';
import '../services/approval_service.dart';
import 'package:flutter/material.dart' show debugPrint;

/// Approval request management provider
class ApprovalProvider with ChangeNotifier {
  final ApprovalService _approvalService = ApprovalService();

  List<ApprovalRequestModel> _pendingApprovals = [];
  List<ApprovalRequestModel> _approvalHistory = [];
  Map<String, int> _stats = {'pending': 0, 'approved': 0, 'rejected': 0};
  bool _isLoading = false;
  String? _error;

  List<ApprovalRequestModel> get pendingApprovals => _pendingApprovals;
  List<ApprovalRequestModel> get approvalHistory => _approvalHistory;
  Map<String, int> get stats => _stats;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Load pending approval requests
  Future<void> loadPendingApprovals() async {
    debugPrint('🔄 ApprovalProvider: Loading pending approvals...');
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _pendingApprovals = await _approvalService.getPendingApprovals();
      debugPrint(
        '✅ ApprovalProvider: Loaded ${_pendingApprovals.length} pending approvals',
      );
      _isLoading = false;
      notifyListeners();
    } catch (e, stackTrace) {
      debugPrint('❌ ApprovalProvider: Error loading pending approvals: $e');
      debugPrint('Stack trace: $stackTrace');
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load approval statistics
  Future<void> loadApprovalStats() async {
    try {
      _stats = await _approvalService.getApprovalStats();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Load approval history
  Future<void> loadApprovalHistory({int limit = 50}) async {
    debugPrint(
      '🔄 ApprovalProvider: Loading approval history (limit: $limit)...',
    );
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _approvalHistory = await _approvalService.getApprovalHistory(
        limit: limit,
      );
      debugPrint(
        '✅ ApprovalProvider: Loaded ${_approvalHistory.length} history records',
      );
      _isLoading = false;
      notifyListeners();
    } catch (e, stackTrace) {
      debugPrint('❌ ApprovalProvider: Error loading approval history: $e');
      debugPrint('Stack trace: $stackTrace');
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Approve a user
  Future<bool> approveUser({
    required String userId,
    required String requestId,
    required String reviewerId,
    String? reviewNotes,
  }) async {
    _error = null;
    try {
      await _approvalService.approveUser(
        userId: userId,
        requestId: requestId,
        reviewerId: reviewerId,
        reviewNotes: reviewNotes,
      );

      // Remove from pending list
      _pendingApprovals.removeWhere((a) => a.id == requestId);

      // Refresh stats
      await loadApprovalStats();

      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Reject a user
  Future<bool> rejectUser({
    required String userId,
    required String requestId,
    required String reviewerId,
    String? reviewNotes,
  }) async {
    _error = null;
    try {
      await _approvalService.rejectUser(
        userId: userId,
        requestId: requestId,
        reviewerId: reviewerId,
        reviewNotes: reviewNotes,
      );

      // Remove from pending list
      _pendingApprovals.removeWhere((a) => a.id == requestId);

      // Refresh stats
      await loadApprovalStats();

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

  /// Refresh all data
  Future<void> refreshAll() async {
    await Future.wait([loadPendingApprovals(), loadApprovalStats()]);
  }
}
