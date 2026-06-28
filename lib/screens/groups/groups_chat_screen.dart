import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';
import '../../config/app_spacing.dart';
import '../../models/group_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/group_provider.dart';
import '../../services/group_service.dart';
import '../../utils/responsive.dart';
import '../../utils/role_helper.dart';
import '../../widgets/aangan/aangan.dart';
import 'group_chat_screen.dart';
import 'create_group_screen.dart';

class GroupsChatScreen extends StatefulWidget {
  const GroupsChatScreen({super.key, this.embedded = false});
  final bool embedded;

  @override
  State<GroupsChatScreen> createState() => _GroupsChatScreenState();
}

class _GroupsChatScreenState extends State<GroupsChatScreen> {
  final GroupService _groupService = GroupService();
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    _searchCtrl.addListener(() => setState(() => _query = _searchCtrl.text));
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;
    final groupProvider = context.read<GroupProvider>();
    try {
      final groups = await _groupService.getUserAccessibleGroups(user.id);
      if (mounted) groupProvider.setUserGroups(groups);
    } catch (_) {}
  }

  void _openChat(GroupModel group) {
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(
          builder: (_) => GroupChatScreen(groupId: group.id, groupName: group.name)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GroupProvider>();
    final user = context.watch<AuthProvider>().currentUser!;
    final isAdmin = RoleHelper.canApproveUsers(user);

    final filtered = _query.isEmpty
        ? provider.userGroups
        : provider.userGroups
            .where((g) =>
                g.name.toLowerCase().contains(_query.toLowerCase()) ||
                (g.description ?? '').toLowerCase().contains(_query.toLowerCase()))
            .toList();

    final body = Column(
      children: [
        _SearchBar(controller: _searchCtrl),
        Expanded(
          child: provider.isLoading && provider.userGroups.isEmpty
              ? _buildShimmer()
              : filtered.isEmpty
                  ? _buildEmpty(_query.isNotEmpty)
                  : RefreshIndicator(
                      onRefresh: _load,
                      color: AppColors.saffron500,
                      child: _buildList(filtered),
                    ),
        ),
      ],
    );

    return Scaffold(
      backgroundColor: context.clrParchment,
      appBar: GamAppBar(
        englishTitle: 'Groups & Chat',
        gujaratiTitle: 'જૂથ',
        automaticallyImplyLeading: !widget.embedded,
        bottomDivider: false,
        actions: isAdmin
            ? [
                IconButton(
                  tooltip: 'Create Group',
                  icon: const Icon(Icons.add_rounded, color: AppColors.saffron600),
                  onPressed: () => Navigator.of(context, rootNavigator: true).push(
                    MaterialPageRoute(builder: (_) => const CreateGroupScreen()),
                  ).then((_) => _load()),
                ),
              ]
            : [],
      ),
      body: body,
      floatingActionButton: (widget.embedded && isAdmin)
          ? FloatingActionButton(
              onPressed: () => Navigator.of(context, rootNavigator: true).push(
                MaterialPageRoute(builder: (_) => const CreateGroupScreen()),
              ).then((_) => _load()),
              backgroundColor: AppColors.saffron500,
              child: const Icon(Icons.add_rounded, color: Colors.white),
            )
          : null,
    );
  }

  Widget _buildList(List<GroupModel> groups) {
    final isWide = Responsive.isTabletOrDesktop(context);
    if (isWide) {
      final cols = Responsive.gridColumns(context, mobile: 1, tablet: 2, desktop: 3);
      final hPad = Responsive.horizontalPadding(context);
      return GridView.builder(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(hPad, 12, hPad, 80),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 2.7,
        ),
        itemCount: groups.length,
        itemBuilder: (_, i) => _GroupTile(group: groups[i], inGrid: true, onTap: () => _openChat(groups[i]))
            .animate()
            .fadeIn(delay: Duration(milliseconds: i * 35), duration: 300.ms)
            .slideY(begin: 0.05, end: 0, curve: Curves.easeOutQuad),
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(0, 10, 0, 80),
      itemCount: groups.length,
      itemBuilder: (_, i) => _GroupTile(group: groups[i], onTap: () => _openChat(groups[i]))
          .animate()
          .fadeIn(delay: Duration(milliseconds: i * 30), duration: 280.ms)
          .slideY(begin: 0.05, end: 0, curve: Curves.easeOutQuad),
    );
  }

  Widget _buildEmpty(bool isSearch) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: AppColors.saffron100,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isSearch ? Icons.search_off_rounded : Icons.group_outlined,
              size: 48,
              color: AppColors.saffron600,
            ),
          ),
          const SizedBox(height: 20),
          Text(isSearch ? 'No groups found' : 'No groups yet',
              style: AppTextStyles.headline(context.clrInk)),
          const SizedBox(height: 8),
          Text(
            isSearch ? 'Try a different search term' : 'Groups you join will appear here',
            style: AppTextStyles.bodyMedium(context.clrInk3),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmer() {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 10),
      itemCount: 5,
      itemBuilder: (_, i) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        child: GamCard(
          surface: GamSurface.paper,
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  color: context.clrSand100,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 14,
                      width: 120,
                      decoration: BoxDecoration(
                        color: context.clrSand100,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      margin: const EdgeInsets.only(bottom: 6),
                    ),
                    Container(
                      height: 11,
                      width: 180,
                      decoration: BoxDecoration(
                        color: context.clrSand100,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ).animate(onPlay: (controller) => controller.repeat())
       .shimmer(duration: 1200.ms, color: context.clrPaper.withValues(alpha: 0.5)),
    );
  }
}

// ─── Search Bar ───────────────────────────────────────────────────────────────

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.controller});
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: context.clrPaper,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: TextField(
        controller: controller,
        style: AppTextStyles.bodyMedium(context.clrInk),
        decoration: InputDecoration(
          hintText: 'Search groups…',
          hintStyle: AppTextStyles.bodyMedium(context.clrInk4),
          prefixIcon: Icon(Icons.search_rounded, color: context.clrInk4, size: 20),
          suffixIcon: controller.text.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.close_rounded, color: context.clrInk4, size: 18),
                  onPressed: controller.clear,
                )
              : null,
          filled: true,
          fillColor: context.clrSand50,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          border: OutlineInputBorder(
            borderRadius: AppRadii.input,
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}

// ─── Group Tile ───────────────────────────────────────────────────────────────

class _GroupTile extends StatelessWidget {
  const _GroupTile({required this.group, required this.onTap, this.inGrid = false});
  final GroupModel group;
  final VoidCallback onTap;
  final bool inGrid;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: inGrid
          ? EdgeInsets.zero
          : const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: GamCard(
        surface: GamSurface.paper,
        elevation: 1,
        padding: const EdgeInsets.all(12),
        onTap: onTap,
        child: Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                GamAvatar(name: group.name, imageUrl: group.imageUrl, size: 48, hue: 30),
                if (group.isDefault)
                  Positioned(
                    right: -2, bottom: -2,
                    child: Container(
                      width: 15, height: 15,
                      decoration: BoxDecoration(
                        color: AppColors.saffron500,
                        shape: BoxShape.circle,
                        border: Border.all(color: context.clrPaper, width: 1.5),
                      ),
                      child: const Icon(Icons.star_rounded, size: 8, color: Colors.white),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(group.name,
                            style: AppTextStyles.title(context.clrInk).copyWith(fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                      ),
                      if (group.isPrivate)
                        Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: const GamChip('PRIVATE',
                              tone: GamChipTone.neutral, compact: true),
                        ),
                      if (group.isDefault)
                        Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: const GamChip('DEFAULT',
                              tone: GamChipTone.saffron, compact: true),
                        ),
                    ],
                  ),
                  if (group.description != null && group.description!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(group.description!,
                          style: AppTextStyles.bodySmall(context.clrInk3),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right_rounded, size: 20, color: context.clrInk4),
          ],
        ),
      ),
    );
  }
}
