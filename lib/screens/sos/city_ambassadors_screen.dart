import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../../widgets/sos/city_ambassador_card.dart';
import '../../services/sos_service.dart';
import '../../providers/auth_provider.dart';
import 'package:provider/provider.dart';
import 'package:gam/l10n/app_localizations.dart';

class CityAmbassadorsScreen extends StatefulWidget {
  const CityAmbassadorsScreen({super.key});

  @override
  State<CityAmbassadorsScreen> createState() => _CityAmbassadorsScreenState();
}

class _CityAmbassadorsScreenState extends State<CityAmbassadorsScreen> {
  final SosService _sosService = SosService();
  bool _loading = true;
  String _currentCity = 'Locating...';
  List<Map<String, dynamic>> _ambassadors = [];
  Position? _currentPosition;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      // 1. Get Location
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever ||
          permission == LocationPermission.denied) {
        if (mounted) {
          final l10n = AppLocalizations.of(context);
          setState(() { _currentCity = l10n?.locationDisabled ?? 'Location disabled'; _loading = false; });
        }
        return;
      }

      _currentPosition = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.low),
      );

      final placemarks = await placemarkFromCoordinates(_currentPosition!.latitude, _currentPosition!.longitude);
      String city = mounted ? (AppLocalizations.of(context)?.unknownLocation ?? 'Unknown Location') : 'Unknown Location';
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        city = p.locality ?? p.subAdministrativeArea ?? (mounted ? (AppLocalizations.of(context)?.unknownCity ?? 'Unknown City') : 'Unknown City');
      }

      // Update location to DB
      if (mounted) {
        final userId = context.read<AuthProvider>().currentUser?.id;
        if (userId != null) {
          await _sosService.updateUserLocation(
            userId: userId,
            lat: _currentPosition!.latitude,
            lng: _currentPosition!.longitude,
            city: city,
          );
        }
      }

      // 2. Fetch Ambassadors
      final fetchedAmbassadors = await _sosService.getCityAmbassadors(city);
      
      // Calculate distance and filter out self
      final currentUserId = context.read<AuthProvider>().currentUser?.id;
      final List<Map<String, dynamic>> processedAmbassadors = [];

      for (var amb in fetchedAmbassadors) {
        final userData = amb['users'] as Map<String, dynamic>?;
        if (userData == null) continue;
        if (userData['id'] == currentUserId) continue; // Skip self

        double distance = 0.0;
        if (amb['lat'] != null && amb['lng'] != null && _currentPosition != null) {
          distance = Geolocator.distanceBetween(
            _currentPosition!.latitude,
            _currentPosition!.longitude,
            amb['lat'] as double,
            amb['lng'] as double,
          ) / 1000.0; // Convert to km
        }

        processedAmbassadors.add({
          'name': userData['full_name'] ?? (mounted ? (AppLocalizations.of(context)?.unknownMember ?? 'Unknown Member') : 'Unknown Member'),
          'email': userData['email'],
          'profileImageUrl': userData['profile_image_url'],
          'distanceKm': distance,
          // 'phone': userData['phone'], // Assuming phone isn't in users table currently
        });
      }

      // Sort by distance
      processedAmbassadors.sort((a, b) => (a['distanceKm'] as double).compareTo(b['distanceKm'] as double));

      if (mounted) {
        setState(() {
          _currentCity = city;
          _ambassadors = processedAmbassadors;
          _loading = false;
        });
      }

    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        setState(() {
          _currentCity = l10n?.errorFetchingLocation ?? 'Error fetching location data';
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.localAmbassadors ?? 'Local Ambassadors', style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withValues(alpha: 0.05),
              border: Border(
                bottom: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.location_city, color: Theme.of(context).primaryColor, size: 32),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _loading ? (l10n?.searching ?? 'Searching...') : '${l10n?.youAreIn ?? "You are in "}$_currentCity',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _loading ? (l10n?.searching ?? 'Searching...') : '${_ambassadors.length}${l10n?.membersNearby ?? " Gam members nearby"}',
                        style: TextStyle(
                          color: Colors.grey[700],
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _ambassadors.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.people_outline, size: 64, color: Colors.grey[400]),
                            const SizedBox(height: 16),
                            Text(
                              '${l10n?.noAmbassadorsFound ?? "No local ambassadors found in "}\n$_currentCity',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey[600], fontSize: 16),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: _ambassadors.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final data = _ambassadors[index];
                          return CityAmbassadorCard(
                            name: data['name'] as String,
                            profileImageUrl: data['profileImageUrl'] as String?,
                            phone: data['phone'] as String?,
                            email: data['email'] as String?,
                            distanceKm: data['distanceKm'] as double,
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
