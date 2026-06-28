import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../config/app_colors.dart';
import '../../config/app_spacing.dart';
import '../../config/app_text_styles.dart';
import '../../config/supabase_config.dart';
import '../../utils/responsive.dart';
import '../../widgets/aangan/aangan.dart';
import '../family/add_family_member_screen.dart';

class AdminMemberDetailScreen extends StatefulWidget {
  final Map<String, dynamic> member;

  const AdminMemberDetailScreen({super.key, required this.member});

  @override
  State<AdminMemberDetailScreen> createState() => _AdminMemberDetailScreenState();
}

class _AdminMemberDetailScreenState extends State<AdminMemberDetailScreen> {
  final _client = SupabaseConfig.client;

  late Map<String, dynamic> _memberDetails;
  List<Map<String, dynamic>> _familyMembers = [];
  Map<String, dynamic>? _partner;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _memberDetails = Map<String, dynamic>.from(widget.member);
    _loadRelatedData();
  }

  Future<void> _refetchMemberDetails() async {
    try {
      final memberId = _memberDetails['id'] as String;
      final updated = await _client
          .from('family_members')
          .select()
          .eq('id', memberId)
          .single();
      if (mounted) {
        setState(() {
          _memberDetails = updated;
        });
      }
    } catch (e) {
      debugPrint('Error refetching member: $e');
    }
  }

  Future<void> _navigateToEdit() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddFamilyMemberScreen(
          familyHeadId: _memberDetails['family_head_id'] ?? _memberDetails['id'] ?? '',
          memberToEdit: _memberDetails,
        ),
      ),
    );
    if (result == true) {
      await _refetchMemberDetails();
      await _loadRelatedData();
    }
  }

  Future<void> _loadRelatedData() async {
    setState(() => _isLoading = true);
    try {
      final familyHeadId = _memberDetails['family_head_id'] as String?;
      final coupleId = _memberDetails['couple_id'] as String?;
      final memberId = _memberDetails['id'] as String;

      final futures = <Future>[];

      if (familyHeadId != null) {
        futures.add(_client
            .from('family_members')
            .select()
            .eq('family_head_id', familyHeadId)
            .neq('id', memberId)
            .order('first_name')
            .then((d) => _familyMembers = List<Map<String, dynamic>>.from(d as List)));
      }

      if (coupleId != null) {
        futures.add(_client
            .from('family_members')
            .select()
            .eq('couple_id', coupleId)
            .neq('id', memberId)
            .maybeSingle()
            .then((d) => _partner = d));
      }

      await Future.wait(futures);
    } catch (_) {}
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final m = _memberDetails;
    final surname = m['surname_text'] ?? m['surname'] ?? '';
    final name = '${m['first_name'] ?? ''} $surname'.trim();
    final imageUrl = m['profile_image_url'] as String?;

    return Scaffold(
      backgroundColor: context.clrParchment,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: AppColors.saffron700,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [AppColors.saffron700, AppColors.saffron900],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 24,
                    left: 0,
                    right: 0,
                    child: Column(
                      children: [
                        GamAvatar(
                          name: name.isEmpty ? '?' : name,
                          imageUrl: imageUrl,
                          size: 88,
                          hue: 240,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          name,
                          style: AppTextStyles.headline(Colors.white),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          m['relationship'] ?? '',
                          style: AppTextStyles.bodyMedium(Colors.white).copyWith(
                            color: Colors.white.withValues(alpha: 0.72),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_rounded, color: Colors.white, size: 20),
                tooltip: 'Edit Member',
                onPressed: _navigateToEdit,
              ),
              const GamThemeToggle(),
            ],
          ),

          SliverToBoxAdapter(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: kMaxContentWidth),
                child: _isLoading
                    ? const Padding(
                        padding: EdgeInsets.all(40),
                        child: Center(
                          child: CircularProgressIndicator(color: AppColors.saffron700),
                        ),
                      )
                    : Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: Responsive.horizontalPadding(context),
                          vertical: 20,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _section('Personal Info', [
                              _row(Icons.email_outlined, 'Email', m['email'] ?? '—'),
                              _row(Icons.phone_outlined, 'Mobile', m['mobile_number'] ?? '—'),
                              _row(Icons.wc_rounded, 'Gender', m['gender'] ?? '—'),
                              _row(Icons.cake_outlined, 'Date of Birth', _formatDate(m['date_of_birth'])),
                              _row(Icons.bloodtype_outlined, 'Blood Group', m['blood_group'] ?? '—'),
                              _row(Icons.favorite_border_rounded, 'Marital Status',
                                  _capitalize(m['marital_status'] ?? '—')),
                            ]),

                            if (_partner != null) ...[
                              const SizedBox(height: AppSpacing.s5),
                              _sectionEyebrow('Spouse'),
                              const SizedBox(height: AppSpacing.s3),
                              _memberMiniCard(_partner!),
                            ],

                            const SizedBox(height: AppSpacing.s5),
                            _section('Family Info', [
                              _row(Icons.location_city_outlined, 'Native Village', m['village_text'] ?? m['native_village'] ?? '—'),
                              _row(Icons.badge_outlined, 'Family Head ID', _short(m['family_head_id'])),
                            ]),

                            if (_familyMembers.isNotEmpty) ...[
                              const SizedBox(height: AppSpacing.s5),
                              _sectionEyebrow('Other Family Members (${_familyMembers.length})'),
                              const SizedBox(height: AppSpacing.s3),
                              ..._familyMembers.asMap().entries.map(
                                    (e) => _memberMiniCard(e.value, delay: e.key * 60),
                                  ),
                            ],

                            const SizedBox(height: 40),
                          ],
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(String title, List<Widget> rows) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionEyebrow(title),
        const SizedBox(height: AppSpacing.s3),
        GamCard(
          surface: GamSurface.paper,
          elevation: 1,
          padding: EdgeInsets.zero,
          child: Column(
            children: rows.asMap().entries.map((e) {
              final isLast = e.key == rows.length - 1;
              return Column(
                children: [
                  e.value,
                  if (!isLast)
                    Divider(height: 1, indent: 50, endIndent: 16, color: context.clrBorder),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.05, end: 0);
  }

  Widget _sectionEyebrow(String title) => GamEyebrow(
        title,
        color: AppColors.saffron700,
        fontSize: 10,
      );

  Widget _row(IconData icon, String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 17, color: AppColors.saffron700),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GamEyebrow(label, color: context.clrInk4, fontSize: 9),
                  const SizedBox(height: 3),
                  Text(value, style: AppTextStyles.bodyMedium(context.clrInk)),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _memberMiniCard(Map<String, dynamic> m, {int delay = 0}) {
    final surname = m['surname_text'] ?? m['surname'] ?? '';
    final name = '${m['first_name'] ?? ''} $surname'.trim();

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GamCard(
        surface: GamSurface.cream,
        elevation: 0,
        padding: const EdgeInsets.all(AppSpacing.s4),
        child: Row(
          children: [
            GamAvatar(
              name: name.isEmpty ? '?' : name,
              imageUrl: m['profile_image_url'] as String?,
              size: 44,
              hue: 240,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: AppTextStyles.title(context.clrInk)),
                  Text(
                    m['relationship'] ?? '',
                    style: AppTextStyles.bodySmall(context.clrInk3),
                  ),
                ],
              ),
            ),
            if (m['blood_group'] != null)
              GamChip(
                m['blood_group'] as String,
                tone: GamChipTone.sindoor,
                compact: true,
              ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: delay.ms).slideX(begin: 0.05, end: 0);
  }

  String _formatDate(dynamic value) {
    if (value == null) return '—';
    try {
      return DateFormat('dd MMM yyyy').format(DateTime.parse(value as String));
    } catch (_) {
      return value.toString();
    }
  }

  String _capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  String _short(dynamic id) {
    if (id == null) return '—';
    final s = id.toString();
    return s.length > 12 ? '${s.substring(0, 8)}...' : s;
  }
}
