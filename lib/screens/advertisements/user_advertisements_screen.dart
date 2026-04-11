import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/advertisement_provider.dart';
import '../../config/app_colors.dart';
import '../../config/supabase_config.dart';
import '../../widgets/custom/app_loading.dart';
import '../../widgets/advertisement_card.dart';
import 'create_advertisement_screen.dart';

class UserAdvertisementsScreen extends StatefulWidget {
  const UserAdvertisementsScreen({super.key});

  @override
  State<UserAdvertisementsScreen> createState() => _UserAdvertisementsScreenState();
}

class _UserAdvertisementsScreenState extends State<UserAdvertisementsScreen> {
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
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'My Advertisements',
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
      ),
      body: Consumer<AdvertisementProvider>(
        builder: (context, adProvider, child) {
          if (adProvider.isLoading) {
            return Center(child: AppLoading.circular());
          }

          if (adProvider.userAdvertisements.isEmpty) {
            return _buildEmptyState();
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 12),
            itemCount: adProvider.userAdvertisements.length,
            itemBuilder: (context, index) {
              final ad = adProvider.userAdvertisements[index];
              return AdvertisementCard(
                ad: ad,
                index: index,
                showActions: true,
                onEdit: () {
                  // Navigate to create screen in edit mode
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CreateAdvertisementScreen(advertisement: ad),
                    ),
                  ).then((_) => _loadUserAds());
                },
                onDelete: () => _confirmDelete(ad.id),
              );
            },
          );
        },
      ),
    );
  }

  void _confirmDelete(String adId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Advertisement', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        content: Text('Are you sure you want to delete this advertisement? This action cannot be undone.', 
          style: GoogleFonts.plusJakartaSans()),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: GoogleFonts.plusJakartaSans(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await context.read<AdvertisementProvider>().deleteAdvertisement(adId);
              if (success && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Advertisement deleted successfully')),
                );
              }
            },
            child: Text('Delete', style: GoogleFonts.plusJakartaSans(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.post_add_rounded, size: 64, color: Colors.grey.shade200),
            const SizedBox(height: 24),
            Text(
              'No Advertisements Yet',
              style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 12),
            Text(
              "You haven't posted any advertisements yet. Your posts will appear here.",
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(color: AppColors.textSecondary, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
