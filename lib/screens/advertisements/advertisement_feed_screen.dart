import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import '../../providers/advertisement_provider.dart';
import '../../config/app_colors.dart';
import '../../config/app_spacing.dart';
import '../../config/app_text_styles.dart';
import '../../utils/responsive.dart';
import '../../widgets/advertisement_card.dart';
import 'create_advertisement_screen.dart';
import 'user_advertisements_screen.dart';
import '../../widgets/aangan/aangan.dart';

class AdvertisementFeedScreen extends StatefulWidget {
  const AdvertisementFeedScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<AdvertisementFeedScreen> createState() =>
      _AdvertisementFeedScreenState();
}

class _AdvertisementFeedScreenState extends State<AdvertisementFeedScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadPosts();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadPosts() async {
    await context.read<AdvertisementProvider>().loadAdvertisements();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      final prov = context.read<AdvertisementProvider>();
      if (!prov.isLoadingMore) prov.loadMoreAdvertisements();
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: context.clrParchment,
      appBar: AppBar(
        backgroundColor: context.clrParchment,
        foregroundColor: context.clrInk,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        automaticallyImplyLeading: !widget.embedded,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'સમુદાય',
              style: AppTextStyles.gujarati(AppColors.saffron600, size: 9)
                  .copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.3),
            ),
            Text(
              'Community Posts',
              style: AppTextStyles.title(context.clrInk)
                  .copyWith(fontWeight: FontWeight.w700, fontSize: 17),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: context.clrBorder),
        ),
        actions: [
          const GamThemeToggle(),
          IconButton(
            tooltip: 'My Posts',
            icon: Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: dark ? AppColors.darkBorder : AppColors.saffron50,
                shape: BoxShape.circle,
                border: Border.all(
                  color:
                      dark ? AppColors.darkBorder : AppColors.saffron200,
                ),
              ),
              child: Icon(
                Icons.person_outline_rounded,
                color: dark ? AppColors.saffron400 : AppColors.saffron600,
                size: 18,
              ),
            ),
            onPressed: () => Navigator.of(context, rootNavigator: true).push(
              MaterialPageRoute(
                  builder: (_) => const UserAdvertisementsScreen()),
            ),
          ),
        ],
      ),
      body: Consumer<AdvertisementProvider>(
        builder: (context, prov, _) {
          if (prov.isLoading && prov.advertisements.isEmpty) {
            return _buildShimmer();
          }
          if (prov.advertisements.isEmpty) return _buildEmpty();

          final isWide = Responsive.isTabletOrDesktop(context);
          final hPad =
              isWide ? Responsive.horizontalPadding(context) : 0.0;

          return RefreshIndicator(
            color: AppColors.saffron500,
            backgroundColor: context.clrPaper,
            onRefresh: _loadPosts,
            child: ListView.builder(
              controller: _scrollController,
              padding: EdgeInsets.symmetric(
                  vertical: AppSpacing.s3, horizontal: hPad),
              physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics()),
              itemCount: prov.advertisements.length +
                  (prov.isLoadingMore ? 1 : 0),
              itemBuilder: (context, i) {
                if (i == prov.advertisements.length) {
                  return const Padding(
                    padding:
                        EdgeInsets.symmetric(vertical: AppSpacing.s8),
                    child: Center(
                      child: CircularProgressIndicator(
                          color: AppColors.saffron500, strokeWidth: 2),
                    ),
                  );
                }
                final ad = prov.advertisements[i];
                return isWide
                    ? ContentConstraint(
                        maxWidth: 680,
                        child: AdvertisementCard(ad: ad, index: i),
                      )
                    : AdvertisementCard(ad: ad, index: i);
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute(
                builder: (_) => const CreateAdvertisementScreen()),
          );
          _loadPosts();
        },
        backgroundColor: AppColors.saffron500,
        elevation: 3,
        highlightElevation: 1,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text('New Post', style: AppTextStyles.labelLarge(Colors.white)),
      ).animate().scale(delay: 400.ms, curve: Curves.elasticOut),
    );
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
              width: 120,
              colorFilter: const ColorFilter.mode(
                  AppColors.saffron200, BlendMode.srcIn),
            ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),
            const SizedBox(height: AppSpacing.s6),
            Text('No posts yet',
                style: AppTextStyles.headline(context.clrInk),
                textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.s3),
            Text(
              'Be the first to share something\nwith the community!',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium(context.clrInk3),
            ),
          ],
        ),
      ),
    ).animate().fadeIn();
  }

  // Instagram-style shimmer — 3 full card skeletons
  Widget _buildShimmer() {
    return ListView.builder(
      padding: EdgeInsets.zero,
      itemCount: 3,
      itemBuilder: (_, i) => AdvertisementCardShimmer()
          .animate()
          .fadeIn(delay: (i * 80).ms),
    );
  }
}
