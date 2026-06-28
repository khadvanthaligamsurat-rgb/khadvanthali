import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../config/app_colors.dart';
import '../config/app_text_styles.dart';

class LocationBadge extends StatefulWidget {
  final Color? textColor;
  final Color iconColor;

  const LocationBadge({
    super.key,
    this.textColor,
    this.iconColor = AppColors.primary,
  });

  @override
  State<LocationBadge> createState() => _LocationBadgeState();
}

class _LocationBadgeState extends State<LocationBadge> {
  String _location = 'Locating...';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchLocation();
  }

  Future<void> _fetchLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever ||
          permission == LocationPermission.denied) {
        if (mounted) setState(() { _location = 'Location off'; _loading = false; });
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.low),
      );

      final placemarks = await placemarkFromCoordinates(pos.latitude, pos.longitude);
      if (placemarks.isNotEmpty && mounted) {
        final p = placemarks.first;
        final city = p.locality ?? p.subAdministrativeArea ?? '';
        final state = p.administrativeArea ?? '';
        setState(() {
          _location = [city, state].where((s) => s.isNotEmpty).join(', ');
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() { _location = 'Location unavailable'; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final resolvedTextColor = widget.textColor ?? context.clrInk3;
    return GestureDetector(
      onTap: () {
        setState(() { _loading = true; _location = 'Locating...'; });
        _fetchLocation();
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.location_on_rounded, size: 14, color: widget.iconColor),
          const SizedBox(width: 4),
          _loading
              ? SizedBox(
                  width: 12,
                  height: 12,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.5,
                    color: widget.iconColor,
                  ),
                )
              : Text(
                  _location,
                  style: AppTextStyles.bodySmall(resolvedTextColor),
                ),
        ],
      ),
    );
  }
}
