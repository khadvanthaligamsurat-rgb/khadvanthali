import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/advertisement_provider.dart';
import 'create_advertisement_screen.dart';

/// Instagram-style advertisement feed
class AdvertisementFeedScreen extends StatefulWidget {
  const AdvertisementFeedScreen({super.key});

  @override
  State<AdvertisementFeedScreen> createState() =>
      _AdvertisementFeedScreenState();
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
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      // Load more when near bottom
      final adProvider = context.read<AdvertisementProvider>();
      if (!adProvider.isLoadingMore) {
        adProvider.loadMoreAdvertisements();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Advertisements'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_photo_alternate),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CreateAdvertisementScreen(),
                ),
              );
              _loadAdvertisements();
            },
          ),
        ],
      ),
      body: Consumer<AdvertisementProvider>(
        builder: (context, adProvider, child) {
          if (adProvider.isLoading && adProvider.advertisements.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (adProvider.advertisements.isEmpty) {
            return const Center(child: Text('No advertisements yet'));
          }

          return RefreshIndicator(
            onRefresh: () => adProvider.refreshFeed(),
            child: ListView.builder(
              controller: _scrollController,
              itemCount:
                  adProvider.advertisements.length +
                  (adProvider.isLoadingMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == adProvider.advertisements.length) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                final ad = adProvider.advertisements[index];

                return Card(
                  margin: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header with user info
                      ListTile(
                        leading: const CircleAvatar(child: Icon(Icons.person)),
                        title: Text(ad.userEmail ?? 'Unknown'),
                        subtitle: Text(_formatDate(ad.createdAt)),
                      ),

                      // Image
                      Image.network(
                        ad.imageUrl,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            height: 300,
                            color: Colors.grey.shade200,
                            child: const Center(
                              child: CircularProgressIndicator(),
                            ),
                          );
                        },
                      ),

                      // Caption
                      if (ad.caption != null)
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(ad.caption!),
                        ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  String _formatDate(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''} ago';
    } else {
      return 'Just now';
    }
  }
}
