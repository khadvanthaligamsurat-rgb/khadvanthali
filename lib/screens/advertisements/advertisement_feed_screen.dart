import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/advertisement_provider.dart';
import '../../config/app_colors.dart';
import '../../widgets/custom/app_loading.dart';
import '../../widgets/advertisement_card.dart';
import 'create_advertisement_screen.dart';
import 'user_advertisements_screen.dart';

class AdvertisementFeedScreen extends StatefulWidget {
  const AdvertisementFeedScreen({super.key});

  @override
  State<AdvertisementFeedScreen> createState() => _AdvertisementFeedScreenState();
}

class _AdvertisementFeedScreenState extends State<AdvertisementFeedScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadAdvertisements();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadAdvertisements() async {
    final adProvider = context.read<AdvertisementProvider>();
    await adProvider.loadAdvertisements();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      final adProvider = context.read<AdvertisementProvider>();
      if (!adProvider.isLoadingMore) {
        adProvider.loadMoreAdvertisements();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Community Feed',
          style: GoogleFonts.outfit(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(20),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.person_outline_rounded, color: AppColors.primary, size: 20),
            ),
            tooltip: 'My Advertisements',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const UserAdvertisementsScreen()),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Consumer<AdvertisementProvider>(
        builder: (context, adProvider, child) {
          if (adProvider.isLoading && adProvider.advertisements.isEmpty) {
            return _buildShimmerLoading();
          }

          if (adProvider.advertisements.isEmpty) {
            return _buildEmptyState();
          }

          return RefreshIndicator(
            color: AppColors.primary,
            backgroundColor: Colors.white,
            onRefresh: _loadAdvertisements,
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(vertical: 12),
              itemCount: adProvider.advertisements.length + (adProvider.isLoadingMore ? 1 : 0),
              physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
              itemBuilder: (context, index) {
                if (index == adProvider.advertisements.length) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Center(child: AppLoading.circular()),
                  );
                }

                final ad = adProvider.advertisements[index];
                return AdvertisementCard(ad: ad, index: index);
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CreateAdvertisementScreen()),
          );
          _loadAdvertisements();
        },
        backgroundColor: AppColors.primary,
        elevation: 4,
        highlightElevation: 2,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: Text(
          'Post Ad',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ).animate().scale(delay: 400.ms, curve: Curves.elasticOut),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.campaign_outlined, 
                size: 64, 
                color: AppColors.primary.withAlpha(80),
              ),
            ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),
            const SizedBox(height: 32),
            Text(
              'No announcements yet',
              style: GoogleFonts.outfit(
                fontSize: 22, 
                fontWeight: FontWeight.bold, 
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Be the first to share something with the community!',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                color: AppColors.textSecondary, 
                fontSize: 15, 
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn();
  }

  Widget _buildShimmerLoading() {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: 3,
      itemBuilder: (context, index) => Container(
        margin: const EdgeInsets.only(bottom: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const AppLoading(width: 44, height: 44, borderRadius: 22),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    AppLoading(width: 140, height: 16, borderRadius: 4),
                    SizedBox(height: 8),
                    AppLoading(width: 80, height: 12, borderRadius: 4),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            const AppLoading(width: double.infinity, height: 240, borderRadius: 24),
            const SizedBox(height: 12),
            const AppLoading(width: 200, height: 16, borderRadius: 4),
          ],
        ),
      ).animate().fadeIn(delay: (index * 100).ms),
    );
  }
}
