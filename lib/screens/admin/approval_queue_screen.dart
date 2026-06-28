import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/approval_provider.dart';
import '../../models/enums.dart';
import '../../config/app_colors.dart';
import '../../config/app_spacing.dart';
import '../../config/app_text_styles.dart';
import '../../utils/responsive.dart';
import '../../widgets/aangan/aangan.dart';
import 'admin_member_detail_screen.dart';
import '../../config/supabase_config.dart';

class ApprovalQueueScreen extends StatefulWidget {
  const ApprovalQueueScreen({super.key, this.embedded = false});

  final bool embedded;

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
        backgroundColor: context.clrPaper,
        surfaceTintColor: context.clrPaper,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Approve application',
          style: AppTextStyles.headline(context.clrInk),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Add a personal note or welcome message for this community member (optional).',
              style: AppTextStyles.bodyMedium(context.clrInk3).copyWith(height: 1.5),
            ),
            const SizedBox(height: AppSpacing.s5),
            TextField(
              controller: notesController,
              decoration: InputDecoration(
                labelText: 'Welcome notes',
                hintText: 'Welcome to the community...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadii.r3)),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.r3),
                  borderSide: const BorderSide(color: AppColors.saffron700, width: 1.5),
                ),
                filled: true,
                fillColor: context.clrParchment,
              ),
              style: AppTextStyles.bodyMedium(context.clrInk),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: GamButton(
                    'Cancel',
                    variant: GamButtonStyle.secondary,
                    fullWidth: true,
                    onPressed: () => Navigator.pop(context, false),
                  ),
                ),
                const SizedBox(width: AppSpacing.s3),
                Expanded(
                  child: GamButton(
                    'Confirm',
                    variant: GamButtonStyle.success,
                    fullWidth: true,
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
            content: Text('Member approved and notified',
                style: AppTextStyles.bodyMedium(Colors.white)),
            backgroundColor: AppColors.mehndi,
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
        backgroundColor: context.clrPaper,
        surfaceTintColor: context.clrPaper,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Decline application',
          style: AppTextStyles.headline(AppColors.sindoor),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Please provide a clear reason for declining this request. This will be visible to the applicant.',
              style: AppTextStyles.bodyMedium(context.clrInk3).copyWith(height: 1.5),
            ),
            const SizedBox(height: AppSpacing.s5),
            TextField(
              controller: notesController,
              decoration: InputDecoration(
                labelText: 'Reason for decline',
                hintText: 'e.g. Identity verification pending...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadii.r3)),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.r3),
                  borderSide: const BorderSide(color: AppColors.sindoor, width: 1.5),
                ),
                filled: true,
                fillColor: context.clrParchment,
              ),
              style: AppTextStyles.bodyMedium(context.clrInk),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: GamButton(
                    'Back',
                    variant: GamButtonStyle.secondary,
                    fullWidth: true,
                    onPressed: () => Navigator.pop(context, false),
                  ),
                ),
                const SizedBox(width: AppSpacing.s3),
                Expanded(
                  child: GamButton(
                    'Decline',
                    variant: GamButtonStyle.destructive,
                    fullWidth: true,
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
            content: Text('Application declined',
                style: AppTextStyles.bodyMedium(Colors.white)),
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
        content: Text(msg, style: AppTextStyles.bodyMedium(Colors.white)),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.clrParchment,
      appBar: AppBar(
        backgroundColor: context.clrParchment,
        foregroundColor: context.clrInk,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        automaticallyImplyLeading: !widget.embedded,
        leading: widget.embedded
            ? null
            : IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                onPressed: () => Navigator.pop(context),
              ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('મંજૂરી', style: AppTextStyles.gujarati(AppColors.saffron600, size: 9).copyWith(fontWeight: FontWeight.w700)),
            Text('Approvals', style: AppTextStyles.title(context.clrInk).copyWith(fontWeight: FontWeight.w700, fontSize: 17)),
          ],
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.saffron500,
          indicatorWeight: 2.5,
          labelColor: AppColors.saffron600,
          unselectedLabelColor: context.clrInk3,
          labelStyle: AppTextStyles.labelLarge(AppColors.saffron600),
          unselectedLabelStyle: AppTextStyles.labelMedium(context.clrInk3),
          tabs: const [
            Tab(text: 'Awaiting action'),
            Tab(text: 'Previous history'),
          ],
        ),
      
        actions: [const GamThemeToggle()],),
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
    final hPad = Responsive.horizontalPadding(context);
    return Container(
      padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 16),
      decoration: BoxDecoration(
        color: context.clrParchment,
        border: Border(bottom: BorderSide(color: context.clrBorder, width: 1)),
      ),
      child: ContentConstraint(
        child: Row(
          children: [
            _buildStatCard('Pending', provider.stats['pending'] ?? 0, AppColors.haldi, AppColors.haldiSoft),
            const SizedBox(width: AppSpacing.s3),
            _buildStatCard('Accepted', provider.stats['approved'] ?? 0, AppColors.mehndi, AppColors.mehndiSoft),
            const SizedBox(width: AppSpacing.s3),
            _buildStatCard('Declined', provider.stats['rejected'] ?? 0, AppColors.sindoor, AppColors.sindoorSoft),
          ],
        ),
      ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.1, end: 0),
    );
  }

  Widget _buildStatCard(String label, int count, Color accent, Color softBg) {
    return Expanded(
      child: GamCard(
        surface: GamSurface.cream,
        elevation: 1,
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          children: [
            Text(
              count.toString(),
              style: AppTextStyles.numerals(accent, size: 22, weight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            GamEyebrow(label, color: context.clrInk4, fontSize: 9),
          ],
        ),
      ),
    );
  }

  Widget _buildPendingTab(ApprovalProvider provider) {
    if (provider.isLoading && provider.pendingApprovals.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.saffron700),
      );
    }

    if (provider.pendingApprovals.isEmpty) {
      return _buildEmptyState(
        Icons.verified_rounded,
        'Perfectly managed',
        'All registration requests have been cleared.',
      );
    }

    final hPad = Responsive.horizontalPadding(context);
    return RefreshIndicator(
      color: AppColors.saffron700,
      backgroundColor: context.clrPaper,
      onRefresh: _loadData,
      child: ListView.builder(
        padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 40),
        physics: const BouncingScrollPhysics(),
        itemCount: provider.pendingApprovals.length,
        itemBuilder: (context, index) {
          final request = provider.pendingApprovals[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: GamCard(
              surface: GamSurface.paper,
              elevation: 1,
              padding: const EdgeInsets.all(AppSpacing.s5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      GamAvatar(
                        name: request.userName ?? 'New joiner',
                        imageUrl: request.userAvatar,
                        size: 52,
                        hue: 30,
                      ),
                      const SizedBox(width: AppSpacing.s4),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              request.userName ?? 'New joiner',
                              style: AppTextStyles.title(context.clrInk),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              request.userEmail ?? 'No email provided',
                              style: AppTextStyles.bodySmall(context.clrInk3),
                            ),
                          ],
                        ),
                      ),
                      GamChip('PENDING', tone: GamChipTone.haldi, compact: true),
                    ],
                  ),
                  const GamDottedDivider(padding: EdgeInsets.symmetric(vertical: 16)),
                  Row(
                    children: [
                      Icon(Icons.event_available_rounded, size: 13, color: context.clrInk4),
                      const SizedBox(width: 6),
                      Text(
                        'Joined ${_formatDate(request.createdAt)}',
                        style: AppTextStyles.bodySmall(context.clrInk4),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s5),
                  Row(
                    children: [
                      Expanded(
                        child: GamButton(
                          'Decline',
                          variant: GamButtonStyle.destructive,
                          fullWidth: true,
                          onPressed: () => _rejectUser(request.userId, request.id),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s3),
                      Expanded(
                        child: GamButton(
                          'Accept',
                          variant: GamButtonStyle.success,
                          fullWidth: true,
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
      return const Center(
        child: CircularProgressIndicator(color: AppColors.saffron700),
      );
    }

    if (provider.approvalHistory.isEmpty) {
      return _buildEmptyState(
        Icons.auto_stories_rounded,
        'Clean slate',
        'Past decisions will be logged and archived here.',
      );
    }

    final hPad = Responsive.horizontalPadding(context);
    return RefreshIndicator(
      color: AppColors.saffron700,
      backgroundColor: context.clrPaper,
      onRefresh: () => provider.loadApprovalHistory(),
      child: ListView.builder(
        padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 40),
        physics: const BouncingScrollPhysics(),
        itemCount: provider.approvalHistory.length,
        itemBuilder: (context, index) {
          final record = provider.approvalHistory[index];
          final isApproved = record.status == ApprovalStatus.approved;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: GamCard(
              surface: GamSurface.paper,
              elevation: 1,
              padding: const EdgeInsets.all(AppSpacing.s4),
              onTap: isApproved
                  ? () async {
                      final client = SupabaseConfig.client;
                      try {
                        final data = await client
                            .from('family_members')
                            .select()
                            .eq('id', record.userId)
                            .maybeSingle();
                        if (data != null && context.mounted) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AdminMemberDetailScreen(member: data),
                            ),
                          ).then((_) {
                            provider.loadApprovalHistory();
                          });
                        } else if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Member profile details not set up yet.',
                                  style: AppTextStyles.bodyMedium(Colors.white)),
                              backgroundColor: AppColors.error,
                            ),
                          );
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Error loading member: $e',
                                  style: AppTextStyles.bodyMedium(Colors.white)),
                              backgroundColor: AppColors.error,
                            ),
                          );
                        }
                      }
                    }
                  : null,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      GamAvatar(
                        name: record.userName ?? 'User',
                        imageUrl: record.userAvatar,
                        size: 40,
                        hue: 30,
                      ),
                      const SizedBox(width: AppSpacing.s3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              record.userName ?? 'User',
                              style: AppTextStyles.title(context.clrInk),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              record.userEmail ?? '',
                              style: AppTextStyles.bodySmall(context.clrInk3),
                            ),
                          ],
                        ),
                      ),
                      GamChip(
                        isApproved ? 'APPROVED' : 'DECLINED',
                        tone: isApproved ? GamChipTone.mehndi : GamChipTone.sindoor,
                        compact: true,
                      ),
                    ],
                  ),
                  if (record.reviewNotes != null && record.reviewNotes!.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.s4),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.s3),
                      decoration: BoxDecoration(
                        color: context.clrParchment,
                        borderRadius: BorderRadius.circular(AppRadii.r3),
                        border: Border.all(color: context.clrBorder),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.notes_rounded, size: 13, color: context.clrInk4),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              record.reviewNotes!,
                              style: AppTextStyles.bodySmall(context.clrInk3).copyWith(
                                fontStyle: FontStyle.italic,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.s4),
                  Row(
                    children: [
                      Icon(Icons.verified_user_outlined, size: 11, color: context.clrInk4),
                      const SizedBox(width: 5),
                      Text(
                        'Action by ${record.reviewerName ?? 'Admin'}',
                        style: AppTextStyles.bodySmall(context.clrInk3),
                      ),
                      const Spacer(),
                      Text(
                        _formatDate(record.reviewedAt ?? record.createdAt),
                        style: AppTextStyles.bodySmall(context.clrInk4),
                      ),
                    ],
                  ),
                ],
              ),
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
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AppColors.saffron100,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 44, color: AppColors.saffron700),
            ),
            const SizedBox(height: AppSpacing.s6),
            Text(title, style: AppTextStyles.headline(context.clrInk)),
            const SizedBox(height: AppSpacing.s2),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium(context.clrInk3).copyWith(height: 1.5),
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
