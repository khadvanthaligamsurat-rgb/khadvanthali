import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import '../../providers/advertisement_provider.dart';
import '../../config/app_colors.dart';
import '../../config/app_spacing.dart';
import '../../config/app_text_styles.dart';
import '../../config/supabase_config.dart';
import '../../utils/responsive.dart';
import '../../widgets/custom/app_loading.dart';
import '../../widgets/advertisement_card.dart';
import '../../widgets/aangan/aangan.dart';
import 'create_advertisement_screen.dart';

class UserAdvertisementsScreen extends StatefulWidget {
  const UserAdvertisementsScreen({super.key});

  @override
  State<UserAdvertisementsScreen> createState() =>
      _UserAdvertisementsScreenState();
}

class _UserAdvertisementsScreenState
    extends State<UserAdvertisementsScreen> {
  @override
  void initState() {
    super.initState();
    _loadUserAds();
  }

  void _loadUserAds() {
    final userId = SupabaseConfig.client.auth.currentUser?.id;
    if (userId != null) {
      context.read<AdvertisementProvider>().loadUserAdvertisements(userId);
    }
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
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20,
            color: AppColors.saffron600,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('મારી પોસ્ટ', style: AppTextStyles.gujarati(AppColors.saffron600, size: 9).copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.3)),
            Text('My Posts', style: AppTextStyles.title(context.clrInk).copyWith(fontWeight: FontWeight.w700, fontSize: 17)),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: context.clrBorder),
        ),
        actions: [
              const GamThemeToggle(),
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.s3),
            child: GamButton(
              'New Post',
              variant: GamButtonStyle.primary,
              size: GamButtonSize.small,
              icon: Icons.add_rounded,
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CreateAdvertisementScreen(),
                  ),
                );
                _loadUserAds();
              },
            ),
          ),
        ],
      ),
      body: Consumer<AdvertisementProvider>(
        builder: (context, adProvider, child) {
          if (adProvider.isLoading) {
            return Center(child: AppLoading.circular());
          }

          if (adProvider.userAdvertisements.isEmpty) {
            return _buildEmptyState(context);
          }

          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: ListView.builder(
                padding: EdgeInsets.symmetric(
                  horizontal: Responsive.horizontalPadding(context),
                  vertical: AppSpacing.s3,
                ),
                itemCount: adProvider.userAdvertisements.length,
                itemBuilder: (context, index) {
                  final ad = adProvider.userAdvertisements[index];
                  return AdvertisementCard(
                    ad: ad,
                    index: index,
                    showActions: true,
                    onEdit: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              CreateAdvertisementScreen(advertisement: ad),
                        ),
                      ).then((_) => _loadUserAds());
                    },
                    onDelete: () => _confirmDelete(ad.id),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  void _confirmDelete(String adId) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: context.clrPaper,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.r4),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Delete Post',
                style: AppTextStyles.title(context.clrInk),
              ),
              const SizedBox(height: AppSpacing.s3),
              const GamDottedDivider(
                  padding: EdgeInsets.zero),
              const SizedBox(height: AppSpacing.s3),
              Text(
                'Are you sure you want to delete this post? This action cannot be undone.',
                style: AppTextStyles.bodyMedium(context.clrInk3),
              ),
              const SizedBox(height: AppSpacing.s5),
              Row(
                children: [
                  Expanded(
                    child: GamButton(
                      'Cancel',
                      variant: GamButtonStyle.secondary,
                      size: GamButtonSize.medium,
                      fullWidth: true,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s3),
                  Expanded(
                    child: GamButton(
                      'Delete',
                      variant: GamButtonStyle.destructive,
                      size: GamButtonSize.medium,
                      icon: Icons.delete_outline_rounded,
                      fullWidth: true,
                      onPressed: () async {
                        final adProvider =
                            context.read<AdvertisementProvider>();
                        final messenger = ScaffoldMessenger.of(context);
                        Navigator.pop(context);
                        final success =
                            await adProvider.deleteAdvertisement(adId);
                        if (success) {
                          messenger.showSnackBar(
                            const SnackBar(
                              content: Text(
                                  'Post deleted successfully'),
                            ),
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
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
                AppColors.saffron200,
                BlendMode.srcIn,
              ),
            ),
            const SizedBox(height: AppSpacing.s6),
            Text(
              'No Posts Yet',
              style: AppTextStyles.headline(context.clrInk),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.s3),
            Text(
              "You haven't posted anything yet.\nYour posts will appear here.",
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium(context.clrInk3),
            ),
            const SizedBox(height: AppSpacing.s6),
            GamButton(
              'Create Your First Post',
              variant: GamButtonStyle.primary,
              size: GamButtonSize.large,
              icon: Icons.add_rounded,
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CreateAdvertisementScreen(),
                  ),
                );
                _loadUserAds();
              },
            ),
          ],
        ),
      ),
    );
  }
}
