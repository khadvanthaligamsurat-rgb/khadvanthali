import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../config/app_colors.dart';
import '../../config/app_spacing.dart';
import '../../config/app_text_styles.dart';
import '../../utils/responsive.dart';
import '../../models/village_request_model.dart';
import '../../models/village_model.dart';
import '../../providers/village_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/aangan/aangan.dart';

class AdminVillageRequestsScreen extends StatefulWidget {
  const AdminVillageRequestsScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<AdminVillageRequestsScreen> createState() =>
      _AdminVillageRequestsScreenState();
}

class _AdminVillageRequestsScreenState
    extends State<AdminVillageRequestsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _villagesSearchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _villagesSearchController.addListener(_onSearchChanged);
    _load();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _villagesSearchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _load() async {
    final p = context.read<VillageProvider>();
    await Future.wait([
      p.loadPendingRequests(),
      p.loadAllRequests(),
      p.loadVillages(),
    ]);
  }

  Future<void> _approve(VillageRequestModel req) async {
    final reviewerId = context.read<AuthProvider>().currentUser!.id;
    final success =
        await context.read<VillageProvider>().approveRequest(req.id, reviewerId);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
          success ? 'Village approved and added' : 'Failed to approve',
          style: AppTextStyles.bodyMedium(Colors.white),
        ),
        backgroundColor: success ? AppColors.mehndi : AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));
    }
  }

  Future<void> _reject(VillageRequestModel req) async {
    final noteCtrl = TextEditingController();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: context.clrPaper,
        surfaceTintColor: context.clrPaper,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Reject Request',
          style: AppTextStyles.headline(AppColors.sindoor),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Provide a reason (optional):',
              style: AppTextStyles.bodyMedium(context.clrInk3),
            ),
            const SizedBox(height: AppSpacing.s3),
            TextField(
              controller: noteCtrl,
              decoration: InputDecoration(
                labelText: 'Reason',
                hintText: 'e.g. Village already exists...',
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadii.r3)),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.r3),
                  borderSide:
                      const BorderSide(color: AppColors.sindoor, width: 1.5),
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
                    'Reject',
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

    if (confirm != true || !mounted) return;
    final reviewerId = context.read<AuthProvider>().currentUser!.id;
    final success = await context.read<VillageProvider>().rejectRequest(
          req.id,
          reviewerId,
          noteCtrl.text.trim().isEmpty ? null : noteCtrl.text.trim(),
        );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
          success ? 'Request rejected' : 'Failed to reject',
          style: AppTextStyles.bodyMedium(Colors.white),
        ),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));
    }
  }

  Future<void> _showAddVillageDialog() async {
    final enCtrl = TextEditingController();
    final guCtrl = TextEditingController();
    final distCtrl = TextEditingController();
    String? enError;

    await showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: context.clrPaper,
              surfaceTintColor: context.clrPaper,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ગામ ઉમેરો',
                    style: AppTextStyles.gujarati(AppColors.saffron600, size: 10).copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    'Add Village Manually',
                    style: AppTextStyles.headline(context.clrInk).copyWith(fontSize: 18),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GamInput(
                      label: 'Village Name in English',
                      gujaratiLabel: 'અંગ્રેજીમાં ગામનું નામ',
                      controller: enCtrl,
                      hint: 'e.g. Khadvanthali',
                      error: enError,
                      onChanged: (val) {
                        if (enError != null) {
                          setState(() => enError = null);
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    GamInput(
                      label: 'Village Name in Gujarati (Optional)',
                      gujaratiLabel: 'ગુજરાતીમાં ગામનું નામ (વૈકલ્પિક)',
                      controller: guCtrl,
                      hint: 'દા.ત. ખાડવંથલી',
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    GamInput(
                      label: 'District (Optional)',
                      gujaratiLabel: 'જિલ્લો (વૈકલ્પિક)',
                      controller: distCtrl,
                      hint: 'e.g. Rajkot',
                    ),
                  ],
                ),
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
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s3),
                      Expanded(
                        child: GamButton(
                          'Save',
                          variant: GamButtonStyle.primary,
                          fullWidth: true,
                          onPressed: () async {
                            final en = enCtrl.text.trim();
                            final gu = guCtrl.text.trim();
                            final dist = distCtrl.text.trim();
                            if (en.isEmpty) {
                              setState(() {
                                enError = 'English name is required';
                              });
                              return;
                            }
                            
                            Navigator.pop(ctx);
                            
                            final adminId = context.read<AuthProvider>().currentUser!.id;
                            final success = await context.read<VillageProvider>().addVillageDirectly(
                              nameEn: en,
                              nameGu: gu.isEmpty ? null : gu,
                              district: dist.isEmpty ? null : dist,
                              adminId: adminId,
                            );
                            
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                content: Text(
                                  success ? 'Village added successfully' : 'Failed to add village',
                                  style: AppTextStyles.bodyMedium(Colors.white),
                                ),
                                backgroundColor: success ? AppColors.mehndi : AppColors.error,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ));
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }
        );
      },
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
            Text('ગામ', style: AppTextStyles.gujarati(AppColors.saffron600, size: 9).copyWith(fontWeight: FontWeight.w700)),
            Text('Village Requests', style: AppTextStyles.title(context.clrInk).copyWith(fontWeight: FontWeight.w700, fontSize: 17)),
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
          tabs: const [Tab(text: 'Pending'), Tab(text: 'History'), Tab(text: 'Villages List')],
        ),
      
        actions: [const GamThemeToggle()],),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddVillageDialog,
        backgroundColor: AppColors.saffron500,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text(
          'Add Village',
          style: AppTextStyles.labelLarge(Colors.white).copyWith(fontWeight: FontWeight.bold),
        ),
      ),
      body: Consumer<VillageProvider>(
        builder: (_, p, _) => TabBarView(
          controller: _tabController,
          children: [
            _buildList(p.pendingRequests, p.isLoading, pending: true),
            _buildList(
                p.allRequests.where((r) => !r.isPending).toList(), p.isLoading,
                pending: false),
            _buildVillagesListTab(p),
          ],
        ),
      ),
    );
  }

  Widget _buildList(
    List<VillageRequestModel> items,
    bool loading, {
    required bool pending,
  }) {
    if (loading && items.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.saffron700),
      );
    }

    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: AppColors.saffron100,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.inbox_rounded, size: 40, color: AppColors.saffron700),
            ),
            const SizedBox(height: AppSpacing.s4),
            Text(
              pending ? 'No pending requests' : 'No history yet',
              style: AppTextStyles.headline(context.clrInk),
            ),
            const SizedBox(height: AppSpacing.s2),
            Text(
              pending
                  ? 'New village requests will appear here'
                  : 'Reviewed requests will be archived here',
              style: AppTextStyles.bodyMedium(context.clrInk3),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.saffron700,
      onRefresh: _load,
      child: ListView.builder(
        padding: EdgeInsets.fromLTRB(
          Responsive.horizontalPadding(context),
          16,
          Responsive.horizontalPadding(context),
          40,
        ),
        physics: const BouncingScrollPhysics(),
        itemCount: items.length,
        itemBuilder: (_, i) => _buildCard(items[i], i, pending: pending),
      ),
    );
  }

  Widget _buildCard(
    VillageRequestModel req,
    int index, {
    required bool pending,
  }) {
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
                GamChip('NEW VILLAGE', tone: GamChipTone.saffron, compact: true),
                const Spacer(),
                if (!pending) _statusChip(req.status),
              ],
            ),
            const GamDottedDivider(padding: EdgeInsets.symmetric(vertical: 14)),
            _infoRow('Name (EN)', req.proposedNameEn),
            if (req.proposedNameGu != null)
              _infoRow('Name (GU)', req.proposedNameGu!),
            if (req.district != null) _infoRow('District', req.district!),
            _infoRow('Submitted', DateFormat('dd MMM yyyy').format(req.createdAt)),
            if (req.adminNote != null) _infoRow('Admin note', req.adminNote!),
            if (pending) ...[
              const SizedBox(height: AppSpacing.s4),
              Row(
                children: [
                  Expanded(
                    child: GamButton(
                      'Reject',
                      variant: GamButtonStyle.destructive,
                      fullWidth: true,
                      onPressed: () => _reject(req),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s3),
                  Expanded(
                    child: GamButton(
                      'Approve',
                      variant: GamButtonStyle.success,
                      fullWidth: true,
                      onPressed: () => _approve(req),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    ).animate().fadeIn(delay: (index * 60).ms).slideY(begin: 0.05, end: 0);
  }

  Widget _infoRow(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 100,
              child: GamEyebrow(label, color: context.clrInk4, fontSize: 9),
            ),
            Expanded(
              child: Text(value, style: AppTextStyles.bodyMedium(context.clrInk)),
            ),
          ],
        ),
      );

  Widget _statusChip(String status) {
    final tone = status == 'approved' ? GamChipTone.mehndi : GamChipTone.sindoor;
    return GamChip(status.toUpperCase(), tone: tone, compact: true);
  }

  Widget _buildVillagesListTab(VillageProvider p) {
    if (p.isLoading && p.villages.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.saffron700),
      );
    }

    final query = _villagesSearchController.text.toLowerCase();
    final filtered = p.villages.where((v) {
      return v.nameEn.toLowerCase().contains(query) ||
          (v.nameGu ?? '').toLowerCase().contains(query) ||
          (v.district ?? '').toLowerCase().contains(query);
    }).toList();

    final hPad = Responsive.horizontalPadding(context);

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 8),
          child: TextField(
            controller: _villagesSearchController,
            decoration: InputDecoration(
              hintText: 'Search active villages...',
              hintStyle: AppTextStyles.bodyMedium(context.clrInk4),
              prefixIcon: Icon(
                Icons.search_rounded,
                size: 20,
                color: context.clrInk4,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadii.r3),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadii.r3),
                borderSide: const BorderSide(color: AppColors.saffron700, width: 1.5),
              ),
              filled: true,
              fillColor: context.clrPaper,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
            style: AppTextStyles.bodyMedium(context.clrInk),
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: const BoxDecoration(
                          color: AppColors.saffron100,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.search_off_rounded, size: 40, color: AppColors.saffron700),
                      ),
                      const SizedBox(height: AppSpacing.s4),
                      Text('No villages found', style: AppTextStyles.headline(context.clrInk)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: EdgeInsets.fromLTRB(hPad, 8, hPad, 80),
                  physics: const BouncingScrollPhysics(),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final item = filtered[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: GamCard(
                        surface: GamSurface.paper,
                        elevation: 1,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.saffron50,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.location_city_rounded, color: AppColors.saffron600, size: 18),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.nameEn, style: AppTextStyles.title(context.clrInk)),
                                  Row(
                                    children: [
                                      if (item.nameGu != null && item.nameGu!.isNotEmpty) ...[
                                        Text(item.nameGu!, style: AppTextStyles.gujarati(context.clrInk3, size: 12)),
                                        const SizedBox(width: 8),
                                      ],
                                      if (item.district != null && item.district!.isNotEmpty)
                                        GamChip(item.district!, tone: GamChipTone.saffron, compact: true),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit_rounded, color: AppColors.saffron600, size: 18),
                              onPressed: () => _showEditVillageDialog(item),
                              tooltip: 'Edit Village',
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline_rounded, color: AppColors.sindoor, size: 18),
                              onPressed: () => _showDeleteVillageDialog(item),
                              tooltip: 'Delete Village',
                            ),
                          ],
                        ),
                      ),
                    ).animate().fadeIn(delay: (index * 40).ms).slideY(begin: 0.05, end: 0);
                  },
                ),
        ),
      ],
    );
  }

  Future<void> _showEditVillageDialog(VillageModel village) async {
    final enCtrl = TextEditingController(text: village.nameEn);
    final guCtrl = TextEditingController(text: village.nameGu);
    final distCtrl = TextEditingController(text: village.district);
    String? enError;

    await showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: context.clrPaper,
              surfaceTintColor: context.clrPaper,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ગામ સુધારો',
                    style: AppTextStyles.gujarati(AppColors.saffron600, size: 10).copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    'Edit Village',
                    style: AppTextStyles.headline(context.clrInk).copyWith(fontSize: 18),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GamInput(
                      label: 'Village Name in English',
                      gujaratiLabel: 'અંગ્રેજીમાં ગામનું નામ',
                      controller: enCtrl,
                      hint: 'e.g. Khadvanthali',
                      error: enError,
                      onChanged: (val) {
                        if (enError != null) {
                          setState(() => enError = null);
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    GamInput(
                      label: 'Village Name in Gujarati (Optional)',
                      gujaratiLabel: 'ગુજરાતીમાં ગામનું નામ (વૈકલ્પિક)',
                      controller: guCtrl,
                      hint: 'દા.ત. ખાડવંથલી',
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    GamInput(
                      label: 'District (Optional)',
                      gujaratiLabel: 'જિલ્લો (વૈકલ્પિક)',
                      controller: distCtrl,
                      hint: 'e.g. Rajkot',
                    ),
                  ],
                ),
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
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s3),
                      Expanded(
                        child: GamButton(
                          'Save',
                          variant: GamButtonStyle.primary,
                          fullWidth: true,
                          onPressed: () async {
                            final en = enCtrl.text.trim();
                            final gu = guCtrl.text.trim();
                            final dist = distCtrl.text.trim();
                            if (en.isEmpty) {
                              setState(() {
                                enError = 'English name is required';
                              });
                              return;
                            }
                            
                            Navigator.pop(ctx);
                            
                            final success = await context.read<VillageProvider>().updateVillageDirectly(
                              id: village.id,
                              nameEn: en,
                              nameGu: gu.isEmpty ? null : gu,
                              district: dist.isEmpty ? null : dist,
                            );
                            
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                content: Text(
                                  success ? 'Village updated successfully' : 'Failed to update village',
                                  style: AppTextStyles.bodyMedium(Colors.white),
                                ),
                                backgroundColor: success ? AppColors.mehndi : AppColors.error,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ));
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }
        );
      },
    );
  }

  Future<void> _showDeleteVillageDialog(VillageModel village) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.clrPaper,
        surfaceTintColor: context.clrPaper,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Delete Village', style: AppTextStyles.headline(AppColors.sindoor)),
        content: Text(
          'Are you sure you want to delete or deactivate "${village.nameEn}"? If users are linked to it, it will be deactivated instead.',
          style: AppTextStyles.bodyMedium(context.clrInk3),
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
                    onPressed: () => Navigator.pop(ctx, false),
                  ),
                ),
                const SizedBox(width: AppSpacing.s3),
                Expanded(
                  child: GamButton(
                    'Delete',
                    variant: GamButtonStyle.destructive,
                    fullWidth: true,
                    onPressed: () => Navigator.pop(ctx, true),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final success = await context.read<VillageProvider>().deleteVillageDirectly(village.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
            success ? 'Village deleted/deactivated' : 'Failed to delete village',
            style: AppTextStyles.bodyMedium(Colors.white),
          ),
          backgroundColor: success ? AppColors.mehndi : AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ));
      }
    }
  }
}
