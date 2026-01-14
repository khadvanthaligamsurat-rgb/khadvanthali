import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../models/approval_request_model.dart';
import 'package:flutter/foundation.dart';

/// Approval request management service
class ApprovalService {
  final _client = SupabaseConfig.client;

  /// Get all pending approval requests
  Future<List<ApprovalRequestModel>> getPendingApprovals() async {
    try {
      debugPrint('📋 Fetching pending approvals...');
      final data = await _client
          .from('approval_requests')
          .select('''
            *,
            users!approval_requests_user_id_fkey(
              id,
              email,
              full_name,
              profile_image_url
            )
          ''')
          .eq('status', 'pending')
          .order('created_at', ascending: true);

      debugPrint(
        '✅ Pending approvals fetched: ${(data as List).length} records',
      );

      final results = (data as List).map((json) {
        try {
          return ApprovalRequestModel.fromJson(json);
        } catch (e, stackTrace) {
          debugPrint('❌ Error parsing approval request: $e');
          debugPrint('Stack trace: $stackTrace');
          debugPrint('JSON data: $json');
          rethrow;
        }
      }).toList();

      return results;
    } catch (e, stackTrace) {
      debugPrint('❌ Failed to get pending approvals: $e');
      debugPrint('Stack trace: $stackTrace');
      throw Exception('Failed to get pending approvals: $e');
    }
  }

  /// Get approval request by user ID
  Future<ApprovalRequestModel?> getApprovalByUserId(String userId) async {
    try {
      final data = await _client
          .from('approval_requests')
          .select()
          .eq('user_id', userId)
          .single();
      return ApprovalRequestModel.fromJson(data);
    } catch (e) {
      return null;
    }
  }

  /// Approve a user
  Future<void> approveUser({
    required String userId,
    required String requestId,
    required String reviewerId,
    String? reviewNotes,
  }) async {
    try {
      // Update approval request
      await _client
          .from('approval_requests')
          .update({
            'status': 'approved',
            'reviewer_id': reviewerId,
            'reviewed_at': DateTime.now().toIso8601String(),
            'review_notes': reviewNotes,
          })
          .eq('id', requestId);

      // Update user status
      await _client
          .from('users')
          .update({'status': 'approved'})
          .eq('id', userId);
    } catch (e) {
      throw Exception('Failed to approve user: $e');
    }
  }

  /// Reject a user
  Future<void> rejectUser({
    required String userId,
    required String requestId,
    required String reviewerId,
    String? reviewNotes,
  }) async {
    try {
      // Update approval request
      await _client
          .from('approval_requests')
          .update({
            'status': 'rejected',
            'reviewer_id': reviewerId,
            'reviewed_at': DateTime.now().toIso8601String(),
            'review_notes': reviewNotes,
          })
          .eq('id', requestId);

      // Update user status
      await _client
          .from('users')
          .update({'status': 'rejected'})
          .eq('id', userId);
    } catch (e) {
      throw Exception('Failed to reject user: $e');
    }
  }

  /// Get approval history (approved + rejected)
  Future<List<ApprovalRequestModel>> getApprovalHistory({
    int limit = 50,
  }) async {
    try {
      debugPrint('📜 Fetching approval history (limit: $limit)...');
      final data = await _client
          .from('approval_requests')
          .select('''
            *,
            users!approval_requests_user_id_fkey(
              id,
              email,
              full_name,
              profile_image_url
            ),
            reviewer:users!reviewer_id(
              id,
              email,
              full_name
            )
          ''')
          .inFilter('status', ['approved', 'rejected'])
          .order('created_at', ascending: false)
          .limit(limit);

      debugPrint(
        '✅ Approval history fetched: ${(data as List).length} records',
      );
      debugPrint('Raw data: $data');

      final results = (data as List).map((json) {
        try {
          return ApprovalRequestModel.fromJson(json);
        } catch (e, stackTrace) {
          debugPrint('❌ Error parsing approval history record: $e');
          debugPrint('Stack trace: $stackTrace');
          debugPrint('JSON data: $json');
          rethrow;
        }
      }).toList();

      debugPrint('✅ Successfully parsed ${results.length} history records');
      return results;
    } catch (e, stackTrace) {
      debugPrint('❌ Failed to get approval history: $e');
      debugPrint('Stack trace: $stackTrace');
      throw Exception('Failed to get approval history: $e');
    }
  }

  /// Get approval statistics
  Future<Map<String, int>> getApprovalStats() async {
    try {
      debugPrint('📊 Fetching approval statistics...');

      final pending = await _client
          .from('approval_requests')
          .count(CountOption.exact)
          .eq('status', 'pending');

      final approved = await _client
          .from('approval_requests')
          .count(CountOption.exact)
          .eq('status', 'approved');

      final rejected = await _client
          .from('approval_requests')
          .count(CountOption.exact)
          .eq('status', 'rejected');

      final stats = {
        'pending': pending,
        'approved': approved,
        'rejected': rejected,
      };
      debugPrint('✅ Stats: $stats');
      return stats;
    } catch (e, stackTrace) {
      debugPrint('❌ Failed to get approval statistics: $e');
      debugPrint('Stack trace: $stackTrace');
      throw Exception('Failed to get approval statistics: $e');
    }
  }
}
