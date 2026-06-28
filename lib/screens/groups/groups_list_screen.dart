import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../providers/auth_provider.dart';
import '../../providers/group_provider.dart';
import '../../services/group_service.dart';
import '../../config/app_colors.dart';
import '../../config/app_spacing.dart';
import '../../config/app_text_styles.dart';
import '../../widgets/aangan/aangan.dart';
import 'group_chat_screen.dart';
import 'create_group_screen.dart';

class GroupsListScreen extends StatefulWidget {
  const GroupsListScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<GroupsListScreen> createState() => _GroupsListScreenState();
}

class _GroupsListScreenState extends State<GroupsListScreen> {
  final _groupService = GroupService();
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() => _query = _searchController.text.toLowerCase());
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadGroups();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadGroups() async {
    final authProvider = context.read<AuthProvider>();
    final groupProvider = context.read<GroupProvider>();
    try {
      final groups = await _groupService.getUserAccessibleGroups(
        authProvider.currentUser!.id,
      );
      groupProvider.setUserGroups(groups);
    } catch (e) {
      debugPrint('Error loading groups: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser!;

    return Scaffold(
      backgroundColor: context.clrParchment,
      appBar: widget.embedded
          ? null
          : AppBar(
              backgroundColor: context.clrParchment,
              foregroundColor: context.clrInk,
              elevation: 0,
              scrolledUnderElevation: 0,
              centerTitle: false,
              automaticallyImplyLeading: false,
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('જૂથ', style: AppTextStyles.gujarati(AppColors.saffron600, size: 9).copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.3)),
                  Text('Groups', style: AppTextStyles.title(context.clrInk).copyWith(fontWeight: FontWeight.w700, fontSize: 17)),
                ],
              ),
              bottom: PreferredSize(
                preferredSize: Size.fromHeight(1),
                child: Divider(height: 1, color: context.clrBorder),
              ),
              actions: [
              const GamThemeToggle(),
                if (user.isAdminOrHigher)
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.s4),
                    child: GamButton(
                      'New Group',
                      variant: GamButtonStyle.primary,
                      size: GamButtonSize.small,
                      icon: Icons.add_rounded,
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const CreateGroupScreen()),
                        );
                        _loadGroups();
                      },
                    ),
                  ),
              ],
            ),
      body: Column(
        children: [
          if (widget.embedded)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s4, AppSpacing.s4, AppSpacing.s4, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Community Groups',
                      style: AppTextStyles.headline(context.clrInk)),
                  if (user.isAdminOrHigher)
                    GamButton(
                      'New',
                      variant: GamButtonStyle.primary,
                      size: GamButtonSize.small,
                      icon: Icons.add_rounded,
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const CreateGroupScreen()),
                        );
                        _loadGroups();
                      },
                    ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.s4, AppSpacing.s3, AppSpacing.s4, AppSpacing.s3),
            child: TextField(
              controller: _searchController,
              style: AppTextStyles.bodyLarge(context.clrInk),
              decoration: InputDecoration(
                hintText: 'Search groups…',
                hintStyle: AppTextStyles.bodyMedium(context.clrInk4),
                prefixIcon: Icon(Icons.search_rounded,
                    size: 18, color: context.clrInk4),
                filled: true,
                fillColor: context.clrPaper,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s4, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: AppRadii.input,
                  borderSide:
                      BorderSide(color: context.clrBorder, width: 1),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: AppRadii.input,
                  borderSide:
                      BorderSide(color: context.clrBorder, width: 1),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: AppRadii.input,
                  borderSide: const BorderSide(
                      color: AppColors.saffron500, width: 1.5),
                ),
              ),
            ),
          ),
          Expanded(
            child: Consumer<GroupProvider>(
              builder: (context, groupProvider, _) {
                if (groupProvider.isLoading &&
                    groupProvider.userGroups.isEmpty) {
                  return _buildShimmer();
                }

                final groups = groupProvider.userGroups
                    .where((g) =>
                        _query.isEmpty ||
                        g.name.toLowerCase().contains(_query) ||
                        (g.description ?? '').toLowerCase().contains(_query))
                    .toList();

                if (groups.isEmpty) return _buildEmpty();

                return RefreshIndicator(
                  color: AppColors.primary,
                  backgroundColor: context.clrPaper,
                  onRefresh: _loadGroups,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.s4, 0,
                        AppSpacing.s4, AppSpacing.s8),
                    physics: const BouncingScrollPhysics(),
                    itemCount: groups.length,
                    itemBuilder: (context, index) =>
                        _buildGroupCard(groups[index], index),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupCard(dynamic group, int index) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s3),
      child: GamCard(
        surface: GamSurface.cream,
        elevation: 1,
        padding: const EdgeInsets.all(AppSpacing.s4),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => GroupChatScreen(
              groupId: group.id,
              groupName: group.name,
            ),
          ),
        ),
        child: Row(
          children: [
            Hero(
              tag: 'group_avatar_${group.id}',
              child: GamAvatar(
                name: group.name,
                imageUrl: group.imageUrl as String?,
                size: 52,
                hue: 30,
              ),
            ),
            const SizedBox(width: AppSpacing.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          group.name,
                          style: AppTextStyles.title(context.clrInk),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (group.isDefault) ...[
                        const SizedBox(width: AppSpacing.s2),
                        const GamChip('DEFAULT',
                            tone: GamChipTone.saffron, compact: true),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    group.description ?? 'Tap to join conversation',
                    style: AppTextStyles.bodySmall(context.clrInk4),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.s2),
            Icon(Icons.chevron_right_rounded,
                size: 18, color: context.clrInk4),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(delay: (index * 60).ms)
        .slideX(begin: 0.08, end: 0, curve: Curves.easeOutQuart);
  }

  Widget _buildEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              'assets/svg/empty_rangoli.svg',
              width: 96,
              height: 96,
              colorFilter: const ColorFilter.mode(
                  AppColors.saffron200, BlendMode.srcIn),
            ).animate().scale(
                duration: 600.ms, curve: Curves.elasticOut),
            const SizedBox(height: AppSpacing.s6),
            Text(
              'No communities yet',
              style: AppTextStyles.headline(context.clrInk),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s3),
            Text(
              'Communities you are part of will appear here.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium(context.clrInk3),
            ),
          ],
        ),
      ),
    ).animate().fadeIn();
  }

  Widget _buildShimmer() {
    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.s4),
      itemCount: 5,
      itemBuilder: (context, index) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.s3),
        child: GamCard(
          surface: GamSurface.cream,
          elevation: 1,
          padding: const EdgeInsets.all(AppSpacing.s4),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: context.clrSand100,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                        width: 140,
                        height: 14,
                        color: context.clrSand100),
                    const SizedBox(height: 8),
                    Container(
                        width: 100,
                        height: 10,
                        color: context.clrSand100),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
