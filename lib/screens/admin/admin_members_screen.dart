import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/app_colors.dart';
import '../../config/app_sizes.dart';
import '../../config/app_spacing.dart';
import '../../config/app_text_styles.dart';
import '../../config/supabase_config.dart';
import '../../utils/responsive.dart';
import '../../widgets/aangan/aangan.dart';
import 'admin_member_detail_screen.dart';

class AdminMembersScreen extends StatefulWidget {
  const AdminMembersScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<AdminMembersScreen> createState() => _AdminMembersScreenState();
}

class _AdminMembersScreenState extends State<AdminMembersScreen> {
  final _client = SupabaseConfig.client;
  final _searchController = TextEditingController();

  List<Map<String, dynamic>> _allMembers = [];
  List<Map<String, dynamic>> _filtered = [];
  bool _isLoading = true;
  String? _error;

  // Filter values
  String? _filterGender;
  String? _filterBloodGroup;
  String? _filterRelationship;
  String? _filterMaritalStatus;

  static const _bloodGroups = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];
  static const _genders = ['Male', 'Female', 'Other'];
  static const _maritalStatuses = ['married', 'unmarried'];

  @override
  void initState() {
    super.initState();
    _loadMembers();
    _searchController.addListener(_applyFilters);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadMembers() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final data = await _client.from('family_members').select().order('first_name');
      setState(() {
        _allMembers = List<Map<String, dynamic>>.from(data as List);
        _filtered = _allMembers;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _applyFilters() {
    final q = _searchController.text.toLowerCase();
    setState(() {
      _filtered = _allMembers.where((m) {
        final surname = m['surname_text'] ?? m['surname'] ?? '';
        final name = '${m['first_name'] ?? ''} $surname'.toLowerCase();
        final email = (m['email'] ?? '').toLowerCase();
        final mobile = (m['mobile_number'] ?? '').toLowerCase();

        final matchesSearch = q.isEmpty || name.contains(q) || email.contains(q) || mobile.contains(q);
        final matchesGender = _filterGender == null || m['gender'] == _filterGender;
        final matchesBlood = _filterBloodGroup == null || m['blood_group'] == _filterBloodGroup;
        final matchesRelationship = _filterRelationship == null || m['relationship'] == _filterRelationship;
        final matchesMarital = _filterMaritalStatus == null || m['marital_status'] == _filterMaritalStatus;

        return matchesSearch && matchesGender && matchesBlood && matchesRelationship && matchesMarital;
      }).toList();
    });
  }

  void _clearFilters() {
    setState(() {
      _filterGender = null;
      _filterBloodGroup = null;
      _filterRelationship = null;
      _filterMaritalStatus = null;
    });
    _applyFilters();
  }

  bool get _hasActiveFilters =>
      _filterGender != null ||
      _filterBloodGroup != null ||
      _filterRelationship != null ||
      _filterMaritalStatus != null;

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.clrPaper,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: context.clrBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Filters', style: AppTextStyles.headline(context.clrInk)),
                  if (_hasActiveFilters)
                    GestureDetector(
                      onTap: () {
                        _clearFilters();
                        Navigator.pop(ctx);
                      },
                      child: Text(
                        'Clear all',
                        style: AppTextStyles.labelLarge(AppColors.sindoor),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.s5),
              _filterDropdown(ctx, setSheet, 'Gender', _filterGender, _genders, (v) {
                setState(() => _filterGender = v);
                setSheet(() {});
                _applyFilters();
              }),
              const SizedBox(height: AppSpacing.s4),
              _filterDropdown(ctx, setSheet, 'Blood Group', _filterBloodGroup, _bloodGroups, (v) {
                setState(() => _filterBloodGroup = v);
                setSheet(() {});
                _applyFilters();
              }),
              const SizedBox(height: AppSpacing.s4),
              _filterDropdown(ctx, setSheet, 'Marital Status', _filterMaritalStatus, _maritalStatuses, (v) {
                setState(() => _filterMaritalStatus = v);
                setSheet(() {});
                _applyFilters();
              }),
              const SizedBox(height: AppSpacing.s6),
              GamButton(
                'Apply',
                variant: GamButtonStyle.ink,
                fullWidth: true,
                onPressed: () => Navigator.pop(ctx),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _filterDropdown(
    BuildContext ctx,
    StateSetter setSheet,
    String label,
    String? value,
    List<String> items,
    ValueChanged<String?> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GamEyebrow(label, color: context.clrInk3, fontSize: 10),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: context.clrParchment,
            borderRadius: BorderRadius.circular(AppRadii.r3),
            border: Border.all(color: context.clrBorder),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              hint: Text('All', style: AppTextStyles.bodyMedium(context.clrInk4)),
              items: [
                DropdownMenuItem<String>(
                  value: null,
                  child: Text('All', style: AppTextStyles.bodyMedium(context.clrInk)),
                ),
                ...items.map(
                  (i) => DropdownMenuItem<String>(
                    value: i,
                    child: Text(i, style: AppTextStyles.bodyMedium(context.clrInk)),
                  ),
                ),
              ],
              onChanged: onChanged,
            ),
          ),
        ),
      ],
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
            Text('સભ્ય', style: AppTextStyles.gujarati(AppColors.saffron600, size: 9).copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.3)),
            Text('Members', style: AppTextStyles.title(context.clrInk).copyWith(fontWeight: FontWeight.w700, fontSize: 17)),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: context.clrBorder),
        ),
        actions: [
              const GamThemeToggle(),
          Stack(
            children: [
              IconButton(
                icon: Icon(
                  Icons.filter_list_rounded,
                  color: _hasActiveFilters ? AppColors.saffron700 : context.clrInk3,
                ),
                onPressed: _showFilterSheet,
                tooltip: 'Filters',
              ),
              if (_hasActiveFilters)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.saffron700,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: Builder(builder: (context) {
        final hPad = Responsive.horizontalPadding(context);
        final isWide = Responsive.isTabletOrDesktop(context);
        final cols = Responsive.gridColumns(context, mobile: 1, tablet: 2, desktop: 3);

        Widget listBody;
        if (_isLoading) {
          listBody = const Center(
            child: CircularProgressIndicator(color: AppColors.saffron700),
          );
        } else if (_error != null) {
          listBody = Center(
            child: Text(
              'Error: $_error',
              style: AppTextStyles.bodyMedium(AppColors.error),
            ),
          );
        } else if (_filtered.isEmpty) {
          listBody = Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    color: AppColors.saffron100,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.search_off_rounded,
                    size: 40,
                    color: AppColors.saffron700,
                  ),
                ),
                const SizedBox(height: AppSpacing.s4),
                Text('No members found', style: AppTextStyles.headline(context.clrInk)),
                const SizedBox(height: AppSpacing.s2),
                Text(
                  'Try adjusting your search or filters',
                  style: AppTextStyles.bodyMedium(context.clrInk3),
                ),
              ],
            ),
          );
        } else if (isWide) {
          listBody = RefreshIndicator(
            color: AppColors.saffron700,
            onRefresh: _loadMembers,
            child: GridView.builder(
              padding: EdgeInsets.fromLTRB(hPad, 8, hPad, 40),
              physics: const BouncingScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: cols,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 2.6,
              ),
              itemCount: _filtered.length,
              itemBuilder: (_, i) => _buildMemberCard(_filtered[i], i),
            ),
          );
        } else {
          listBody = RefreshIndicator(
            color: AppColors.saffron700,
            onRefresh: _loadMembers,
            child: ListView.builder(
              padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 40),
              physics: const BouncingScrollPhysics(),
              itemCount: _filtered.length,
              itemBuilder: (_, i) => _buildMemberCard(_filtered[i], i),
            ),
          );
        }

        return Column(
          children: [
            // Search bar
            Padding(
              padding: EdgeInsets.fromLTRB(hPad, 10, hPad, 0),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search by name, email or mobile...',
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

            // Count + clear filters
            Padding(
              padding: EdgeInsets.fromLTRB(hPad, 10, hPad, 0),
              child: Row(
                children: [
                  Text(
                    '${_filtered.length} member${_filtered.length == 1 ? '' : 's'}',
                    style: AppTextStyles.bodySmall(context.clrInk3),
                  ),
                  if (_hasActiveFilters) ...[
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: _clearFilters,
                      child: GamChip(
                        'Clear filters',
                        tone: GamChipTone.sindoor,
                        compact: true,
                        icon: Icons.close_rounded,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 8),
            Expanded(child: listBody),
          ],
        );
      }),
    );
  }

  Widget _buildMemberCard(Map<String, dynamic> member, int index) {
    final surname = member['surname_text'] ?? member['surname'] ?? '';
    final name = '${member['first_name'] ?? ''} $surname'.trim();
    final bloodGroup = member['blood_group'] as String?;
    final gender = member['gender'] as String?;
    final relationship = member['relationship'] as String?;
    final isMarried = member['couple_id'] != null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GamCard(
        surface: GamSurface.paper,
        elevation: 1,
        padding: const EdgeInsets.all(AppSpacing.s4),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => AdminMemberDetailScreen(member: member)),
        ).then((_) => _loadMembers()),
        child: Row(
          children: [
            GamAvatar(
              name: name.isEmpty ? '?' : name,
              imageUrl: member['profile_image_url'] as String?,
              size: AppSizes.avatarLg(context) * 2,
              hue: 30,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: AppTextStyles.title(context.clrInk),
                        ),
                      ),
                      if (isMarried)
                        const Icon(Icons.favorite_rounded, size: 13, color: AppColors.sindoor),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    member['email'] ?? '',
                    style: AppTextStyles.bodySmall(context.clrInk3),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      if (relationship != null)
                        GamChip(relationship, tone: GamChipTone.haldi, compact: true),
                      if (gender != null)
                        GamChip(gender, tone: GamChipTone.saffron, compact: true),
                      if (bloodGroup != null)
                        GamChip(bloodGroup, tone: GamChipTone.sindoor, compact: true),
                    ],
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: context.clrInk4, size: 20),
          ],
        ),
      ),
    ).animate().fadeIn(delay: (index * 40).ms).slideY(begin: 0.05, end: 0);
  }
}
