import 'package:flutter/material.dart';
import 'package:gam/core/theme/app_spacing.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';
import '../../models/group_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/group_provider.dart';
import '../../utils/responsive.dart';
import '../../utils/role_helper.dart';
import '../../widgets/aangan/aangan.dart';
import '../groups/group_chat_screen.dart';
import '../groups/create_group_screen.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key, this.embedded = false});
  final bool embedded;

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(() => setState(() => _query = _searchCtrl.text));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = context.read<AuthProvider>().currentUser?.id;
      if (userId != null) context.read<GroupProvider>().loadUserGroups(userId);
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final userId = context.read<AuthProvider>().currentUser?.id;
    if (userId != null) {
      await context.read<GroupProvider>().loadUserGroups(userId);
    }
  }

  void _openChat(GroupModel group) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            GroupChatScreen(groupId: group.id, groupName: group.name),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GroupProvider>();
    final user = context.watch<AuthProvider>().currentUser!;
    final isAdmin = RoleHelper.canApproveUsers(user);
    final isWide = Responsive.isTabletOrDesktop(context);

    final filtered = _query.isEmpty
        ? provider.userGroups
        : provider.userGroups
              .where(
                (g) =>
                    g.name.toLowerCase().contains(_query.toLowerCase()) ||
                    (g.description ?? '').toLowerCase().contains(
                      _query.toLowerCase(),
                    ),
              )
              .toList();

    Widget content;
    if (provider.isLoading && provider.userGroups.isEmpty) {
      content = _buildShimmer();
    } else if (filtered.isEmpty) {
      content = _buildEmpty(_query.isNotEmpty);
    } else {
      content = RefreshIndicator(
        onRefresh: _refresh,
        color: AppColors.saffron500,
        child: isWide ? _buildGrid(filtered) : _buildList(filtered),
      );
    }

    final body = Column(
      children: [
        _SearchBar(controller: _searchCtrl),
        Expanded(child: content),
      ],
    );

    if (widget.embedded) {
      return Scaffold(
        backgroundColor: context.clrParchment,
        body: body,
        floatingActionButton: isAdmin
            ? FloatingActionButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CreateGroupScreen()),
                ).then((_) => _refresh()),
                backgroundColor: AppColors.saffron500,
                child: const Icon(Icons.add_rounded, color: Colors.white),
              )
            : null,
      );
    }

    return Scaffold(
      backgroundColor: context.clrParchment,
      appBar: AppBar(
        backgroundColor: context.clrParchment,
        foregroundColor: context.clrInk,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'સંદેશ',
              style: AppTextStyles.gujarati(
                AppColors.saffron600,
                size: 9,
              ).copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.3),
            ),
            Text(
              'Chat',
              style: AppTextStyles.title(
                context.clrInk,
              ).copyWith(fontWeight: FontWeight.w700, fontSize: 17),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: context.clrBorder),
        ),
        actions: [
          const GamThemeToggle(),
          if (isAdmin)
            IconButton(
              icon: const Icon(Icons.add_rounded, color: AppColors.saffron600),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CreateGroupScreen()),
              ).then((_) => _refresh()),
            ),
        ],
      ),
      body: body,
    );
  }

  Widget _buildList(List<GroupModel> groups) {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(0, 10, 0, 80),
      itemCount: groups.length,
      itemBuilder: (_, i) =>
          _ChatTile(group: groups[i], onTap: () => _openChat(groups[i]))
              .animate()
              .fadeIn(
                delay: Duration(milliseconds: i * 30),
                duration: 280.ms,
              )
              .slideY(begin: 0.05, end: 0, curve: Curves.easeOutQuad),
    );
  }

  Widget _buildGrid(List<GroupModel> groups) {
    final cols = Responsive.gridColumns(
      context,
      mobile: 1,
      tablet: 2,
      desktop: 3,
    );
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
      itemBuilder: (_, i) =>
          _ChatTile(
                group: groups[i],
                inGrid: true,
                onTap: () => _openChat(groups[i]),
              )
              .animate()
              .fadeIn(
                delay: Duration(milliseconds: i * 35),
                duration: 300.ms,
              )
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
              isSearch
                  ? Icons.search_off_rounded
                  : Icons.chat_bubble_outline_rounded,
              size: 48,
              color: AppColors.saffron600,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            isSearch ? 'No chats found' : 'No chats yet',
            style: AppTextStyles.headline(context.clrInk),
          ),
          const SizedBox(height: 8),
          Text(
            isSearch
                ? 'Try a different search term'
                : 'You are not a member of any group yet.',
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
      itemBuilder: (_, i) =>
          Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 5,
                ),
                child: GamCard(
                  surface: GamSurface.paper,
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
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
              )
              .animate(onPlay: (controller) => controller.repeat())
              .shimmer(
                duration: 1200.ms,
                color: context.clrPaper.withValues(alpha: 0.5),
              ),
    );
  }
}

class _ChatTile extends StatelessWidget {
  const _ChatTile({
    required this.group,
    required this.onTap,
    this.inGrid = false,
  });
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
                GamAvatar(
                  name: group.name,
                  imageUrl: group.imageUrl,
                  size: 48,
                  hue: 30,
                ),
                if (group.isDefault)
                  Positioned(
                    right: -2,
                    bottom: -2,
                    child: Container(
                      width: 15,
                      height: 15,
                      decoration: BoxDecoration(
                        color: AppColors.saffron500,
                        shape: BoxShape.circle,
                        border: Border.all(color: context.clrPaper, width: 1.5),
                      ),
                      child: const Icon(
                        Icons.star_rounded,
                        size: 8,
                        color: Colors.white,
                      ),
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
                        child: Text(
                          group.name,
                          style: AppTextStyles.title(
                            context.clrInk,
                          ).copyWith(fontWeight: FontWeight.w600),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (group.isPrivate)
                        Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: const GamChip(
                            'PRIVATE',
                            tone: GamChipTone.neutral,
                            compact: true,
                          ),
                        ),
                      if (group.isDefault)
                        Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: const GamChip(
                            'DEFAULT',
                            tone: GamChipTone.saffron,
                            compact: true,
                          ),
                        ),
                    ],
                  ),
                  if (group.description != null &&
                      group.description!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        group.description!,
                        style: AppTextStyles.bodySmall(context.clrInk3),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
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
          hintText: 'Search chats…',
          hintStyle: AppTextStyles.bodyMedium(context.clrInk4),
          prefixIcon: Icon(
            Icons.search_rounded,
            color: context.clrInk4,
            size: 20,
          ),
          suffixIcon: controller.text.isNotEmpty
              ? IconButton(
                  icon: Icon(
                    Icons.close_rounded,
                    color: context.clrInk4,
                    size: 18,
                  ),
                  onPressed: controller.clear,
                )
              : null,
          filled: true,
          fillColor: context.clrSand50,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 10,
          ),
          border: OutlineInputBorder(
            borderRadius: AppRadii.input,
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}
