import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/approval_provider.dart';
import '../../models/enums.dart';
import '../../config/app_colors.dart';
import '../../widgets/custom/app_card.dart';
import '../../widgets/custom/app_button.dart';
import '../../widgets/custom/app_loading.dart';
import '../../widgets/custom/app_text_field.dart';

class ApprovalQueueScreen extends StatefulWidget {
  const ApprovalQueueScreen({super.key});

  @override
  State<ApprovalQueueScreen> createState() => _ApprovalQueueScreenState();
}

class _ApprovalQueueScreenState extends State<ApprovalQueueScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final approvalProvider = context.read<ApprovalProvider>();
    try {
      await Future.wait([
        approvalProvider.loadPendingApprovals(),
        approvalProvider.loadApprovalStats(),
        approvalProvider.loadApprovalHistory(),
      ]);
    } catch (e) {
      debugPrint('Error loading approval data: $e');
    }
  }

  Future<void> _approveUser(String userId, String requestId) async {
    final authProvider = context.read<AuthProvider>();
    final approvalProvider = context.read<ApprovalProvider>();
    final notesController = TextEditingController();

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        title: Text(
          'Approve application',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Add a personal note or welcome message for this community member (optional).',
              style: GoogleFonts.plusJakartaSans(fontSize: 14, color: AppColors.textSecondary, height: 1.5),
            ),
            const SizedBox(height: 20),
            AppTextField(
              label: 'Welcome notes',
              controller: notesController,
              hint: 'Welcome to the community...',
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: Text(
                      'Cancel',
                      style: GoogleFonts.plusJakartaSans(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppButton(
                    text: 'Confirm',
                    onPressed: () => Navigator.pop(context, true),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final success = await approvalProvider.approveUser(
      userId: userId,
      requestId: requestId,
      reviewerId: authProvider.currentUser!.id,
      reviewNotes: notesController.text.trim().isEmpty ? null : notesController.text.trim(),
    );

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Member approved and notified'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      } else {
        _showError('Approval failed: ${approvalProvider.error}');
      }
    }
  }

  Future<void> _rejectUser(String userId, String requestId) async {
    final authProvider = context.read<AuthProvider>();
    final approvalProvider = context.read<ApprovalProvider>();
    final notesController = TextEditingController();

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        title: Text(
          'Declined application',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 22, color: AppColors.error),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Please provide a clear reason for declining this request. This will be visible to the applicant.',
              style: GoogleFonts.plusJakartaSans(fontSize: 14, color: AppColors.textSecondary, height: 1.5),
            ),
            const SizedBox(height: 20),
            AppTextField(
              label: 'Reason for decline',
              controller: notesController,
              hint: 'e.g. Identity verification pending...',
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: Text(
                      'Back',
                      style: GoogleFonts.plusJakartaSans(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppButton(
                    text: 'Decline',
                    backgroundColor: AppColors.error,
                    onPressed: () => Navigator.pop(context, true),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final success = await approvalProvider.rejectUser(
      userId: userId,
      requestId: requestId,
      reviewerId: authProvider.currentUser!.id,
      reviewNotes: notesController.text.trim().isEmpty ? null : notesController.text.trim(),
    );

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Application declined'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      } else {
        _showError('Rejection error: ${approvalProvider.error}');
      }
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Administrative gate',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          indicatorPadding: const EdgeInsets.symmetric(horizontal: 24),
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textMuted,
          labelStyle: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 15),
          tabs: const [
            Tab(text: 'Awating action'),
            Tab(text: 'Previous history'),
          ],
        ),
      ),
      body: Consumer<ApprovalProvider>(
        builder: (context, approvalProvider, child) {
          return Column(
            children: [
              _buildStatsBar(approvalProvider),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildPendingTab(approvalProvider),
                    _buildHistoryTab(approvalProvider),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatsBar(ApprovalProvider provider) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(bottom: BorderSide(color: AppColors.border.withAlpha(30))),
      ),
      child: Row(
        children: [
          _buildStatCard('Pending', provider.stats['pending'] ?? 0, Colors.orange),
          const SizedBox(width: 12),
          _buildStatCard('Accepted', provider.stats['approved'] ?? 0, AppColors.success),
          const SizedBox(width: 12),
          _buildStatCard('Declined', provider.stats['rejected'] ?? 0, AppColors.error),
        ],
      ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.1, end: 0),
    );
  }

  Widget _buildStatCard(String label, int count, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withAlpha(20)),
          boxShadow: [
            BoxShadow(color: color.withAlpha(5), blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: Column(
          children: [
            Text(
              count.toString(),
              style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.bold, color: color),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                color: AppColors.textMuted,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPendingTab(ApprovalProvider provider) {
    if (provider.isLoading && provider.pendingApprovals.isEmpty) {
      return Center(child: AppLoading.circular());
    }

    if (provider.pendingApprovals.isEmpty) {
      return _buildEmptyState(Icons.verified_rounded, 'Perfectly managed', 'All registration requests have been cleared.');
    }

    return RefreshIndicator(
      color: AppColors.primary,
      backgroundColor: Colors.white,
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
        physics: const BouncingScrollPhysics(),
        itemCount: provider.pendingApprovals.length,
        itemBuilder: (context, index) {
          final request = provider.pendingApprovals[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.border.withAlpha(40)),
              boxShadow: [
                BoxShadow(color: Colors.black.withAlpha(5), blurRadius: 15, offset: const Offset(0, 8)),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(2.5),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withAlpha(20),
                          shape: BoxShape.circle,
                        ),
                        child: CircleAvatar(
                          radius: 26,
                          backgroundColor: Colors.white,
                          backgroundImage: request.userAvatar != null ? NetworkImage(request.userAvatar!) : null,
                          child: request.userAvatar == null 
                            ? Icon(Icons.person_rounded, color: AppColors.primary.withAlpha(200), size: 28) 
                            : null,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              request.userName ?? 'New joiner',
                              style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 17, color: AppColors.textPrimary)
                            ),
                            const SizedBox(height: 2),
                            Text(
                              request.userEmail ?? 'No email provided',
                              style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textSecondary)
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Divider(height: 1, thickness: 0.8),
                  ),
                  Row(
                    children: [
                      Icon(Icons.event_available_rounded, size: 14, color: AppColors.textMuted),
                      const SizedBox(width: 6),
                      Text(
                        'Joined ${_formatDate(request.createdAt)}',
                        style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textMuted, fontWeight: FontWeight.w500)
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _rejectUser(request.userId, request.id),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.error,
                            side: BorderSide(color: AppColors.error.withAlpha(100)),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: Text('Decline', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 14)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppButton(
                          text: 'Accept',
                          onPressed: () => _approveUser(request.userId, request.id),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ).animate().fadeIn(delay: (index * 80).ms).slideX(begin: 0.05, end: 0, curve: Curves.easeOutQuart);
        },
      ),
    );
  }

  Widget _buildHistoryTab(ApprovalProvider provider) {
    if (provider.isLoading && provider.approvalHistory.isEmpty) {
      return Center(child: AppLoading.circular());
    }

    if (provider.approvalHistory.isEmpty) {
      return _buildEmptyState(Icons.auto_stories_rounded, 'Clean slate', 'Past decisions will be logged and archived here.');
    }

    return RefreshIndicator(
      color: AppColors.primary,
      backgroundColor: Colors.white,
      onRefresh: () => provider.loadApprovalHistory(),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
        physics: const BouncingScrollPhysics(),
        itemCount: provider.approvalHistory.length,
        itemBuilder: (context, index) {
          final record = provider.approvalHistory[index];
          final isApproved = record.status == ApprovalStatus.approved;

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border.withAlpha(40)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: AppColors.background,
                      backgroundImage: record.userAvatar != null ? NetworkImage(record.userAvatar!) : null,
                      child: record.userAvatar == null 
                        ? const Icon(Icons.person_outline_rounded, size: 20) 
                        : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(record.userName ?? 'User', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 15)),
                          const SizedBox(height: 2),
                          Text(record.userEmail ?? '', style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: (isApproved ? AppColors.success : AppColors.error).withAlpha(15),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: (isApproved ? AppColors.success : AppColors.error).withAlpha(30)),
                      ),
                      child: Text(
                        isApproved ? 'APPROVED' : 'DECLINED',
                        style: GoogleFonts.outfit(
                          fontSize: 9, 
                          fontWeight: FontWeight.w900, 
                          color: isApproved ? AppColors.success : AppColors.error,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
                if (record.reviewNotes != null && record.reviewNotes!.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.background, 
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border.withAlpha(20)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.notes_rounded, size: 14, color: AppColors.primary.withAlpha(150)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            record.reviewNotes!, 
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12, 
                              color: AppColors.textSecondary, 
                              fontStyle: FontStyle.italic,
                              height: 1.4,
                            )
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Row(
                  children: [
                    Icon(Icons.verified_user_outlined, size: 12, color: AppColors.textMuted),
                    const SizedBox(width: 6),
                    Text(
                      'Action by ${record.reviewerName ?? 'Admin'}', 
                      style: GoogleFonts.plusJakartaSans(fontSize: 10, color: AppColors.textSecondary, fontWeight: FontWeight.w500)
                    ),
                    const Spacer(),
                    Text(
                      _formatDate(record.reviewedAt ?? record.createdAt), 
                      style: GoogleFonts.plusJakartaSans(fontSize: 10, color: AppColors.textMuted)
                    ),
                  ],
                ),
              ],
            ),
          ).animate(delay: (index * 40).ms).fadeIn().slideY(begin: 0.05, end: 0);
        },
      ),
    );
  }

  Widget _buildEmptyState(IconData icon, String title, String subtitle) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(10),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 48, color: AppColors.primary.withAlpha(180)),
            ),
            const SizedBox(height: 24),
            Text(
              title, 
              style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary)
            ),
            const SizedBox(height: 8),
            Text(
              subtitle, 
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(fontSize: 14, color: AppColors.textSecondary, height: 1.5)
            ),
          ],
        ),
      ),
    ).animate().fadeIn();
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd MMM yyyy • hh:mm a').format(date);
  }
}
