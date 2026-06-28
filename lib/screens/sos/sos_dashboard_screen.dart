import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:uuid/uuid.dart';
import 'package:provider/provider.dart';
import '../../widgets/sos/slide_to_activate_widget.dart';
import '../../services/sos_service.dart';
import '../../models/help_request_model.dart';
import '../../providers/auth_provider.dart';
import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';
import '../../config/app_spacing.dart';
import '../../widgets/aangan/aangan.dart';
import 'sos_registration_screen.dart';
import 'package:gam/l10n/app_localizations.dart';

class SosDashboardScreen extends StatefulWidget {
  const SosDashboardScreen({super.key});

  @override
  State<SosDashboardScreen> createState() => _SosDashboardScreenState();
}

class _SosDashboardScreenState extends State<SosDashboardScreen> {
  bool _isSosActive = false;
  final SosService _sosService = SosService();
  bool _isLoading = true;
  bool _isRegistered = false;

  @override
  void initState() {
    super.initState();
    _checkRegistration();
  }

  Future<void> _checkRegistration() async {
    setState(() => _isLoading = true);
    final userId = context.read<AuthProvider>().currentUser?.id;
    if (userId != null) {
      final isReg = await _sosService.hasEmergencyContact(userId);
      if (mounted) {
        setState(() {
          _isRegistered = isReg;
          _isLoading = false;
        });
      }
    } else {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _triggerSos() async {
    if (_isSosActive) return;

    setState(() {
      _isSosActive = true;
    });

    try {
      final userId = context.read<AuthProvider>().currentUser?.id;
      if (userId == null) throw Exception('User not logged in');

      Position? position;
      String city = 'Unknown';

      try {
        LocationPermission permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }
        if (permission == LocationPermission.always || permission == LocationPermission.whileInUse) {
          position = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(accuracy: LocationAccuracy.low),
          );
          final placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);
          if (placemarks.isNotEmpty) {
            city = placemarks.first.locality ?? placemarks.first.subAdministrativeArea ?? 'Unknown';
          }
        }
      } catch (e) {
        debugPrint('Location error: $e');
      }

      final request = HelpRequestModel(
        id: const Uuid().v4(),
        requesterId: userId,
        type: 'sos',
        status: 'active',
        locationLat: position?.latitude,
        locationLng: position?.longitude,
        city: city,
        description: 'EMERGENCY SOS TRIGGERED',
        createdAt: DateTime.now(),
      );

      await _sosService.createHelpRequest(request);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('SOS Alert Sent! Nearby members and emergency contacts have been notified.'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSosActive = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to send SOS: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    if (_isLoading) {
      return Scaffold(
        backgroundColor: context.clrParchment,
        body: const Center(child: CircularProgressIndicator(color: Colors.red)),
      );
    }

    if (!_isRegistered) {
      return SosRegistrationScreen(
        onRegistrationComplete: _checkRegistration,
      );
    }

    return Scaffold(
      backgroundColor: context.clrParchment,
      appBar: GamAppBar(
        englishTitle: l10n?.gamGuardian ?? 'Gam Guardian',
        gujaratiTitle: '',
        bottomDivider: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // SOS Status Banner
              if (_isSosActive)
                Container(
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.only(bottom: 24),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: AppRadii.card,
                    boxShadow: AppShadows.level2,
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_rounded, color: Colors.white, size: 28),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l10n?.sosActive ?? 'SOS ACTIVE', style: AppTextStyles.labelLarge(Colors.white)),
                            const SizedBox(height: 4),
                            Text(l10n?.sosActiveDesc ?? 'Help is being notified. Stay calm.', style: AppTextStyles.bodySmall(Colors.white)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn().slideY(begin: -0.2),

              // Main SOS Button Area
              GamCard(
                surface: GamSurface.paper,
                elevation: 1,
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Text(
                      l10n?.emergencyAssistance ?? 'Emergency Assistance',
                      style: AppTextStyles.title(context.clrInk),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n?.emergencyAssistanceDesc ?? 'Slide below if you are in immediate danger.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodySmall(context.clrInk3),
                    ),
                    const SizedBox(height: 48),
                    Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.red.withValues(alpha: 0.05),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          ...List.generate(3, (index) {
                            return Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.red.withValues(alpha: 0.2),
                                  width: 2,
                                ),
                              ),
                            )
                            .animate(onPlay: (controller) => controller.repeat())
                            .scale(
                              begin: const Offset(0.5, 0.5),
                              end: const Offset(1.5, 1.5),
                              duration: 2.seconds,
                              delay: (index * 600).ms,
                            )
                            .fadeOut(duration: 2.seconds);
                          }),
                          Container(
                            width: 140,
                            height: 140,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [Color(0xFFFF5252), Color(0xFFD32F2F)],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.red.withValues(alpha: 0.4),
                                  blurRadius: 24,
                                  spreadRadius: 8,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: const Center(
                              child: Icon(Icons.shield_rounded, color: Colors.white, size: 64),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 48),
                    SlideToActivateWidget(
                      text: _isSosActive ? (l10n?.sosSent ?? 'SOS SENT') : (l10n?.slideTotriggerSos ?? 'Slide to trigger SOS'),
                      onActivate: _triggerSos,
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1),

              const SizedBox(height: 32),
              GamEyebrow(l10n?.otherAssistance ?? 'Other Assistance', color: AppColors.saffron600),
              const SizedBox(height: 16),
              
              GamCard(
                surface: GamSurface.paper,
                elevation: 1,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: Colors.blue.withValues(alpha: 0.1),
                      borderRadius: AppRadii.card,
                    ),
                    child: const Icon(Icons.people_alt_rounded, size: 18, color: Colors.blue),
                  ),
                  title: Text(l10n?.localAmbassadors ?? 'Local Ambassadors', style: AppTextStyles.labelLarge(context.clrInk)),
                  subtitle: Text(l10n?.localAmbassadorsDesc ?? 'Find community members in your current city', style: AppTextStyles.bodySmall(context.clrInk3)),
                  trailing: Icon(Icons.chevron_right_rounded, color: context.clrInk4),
                  onTap: () => context.push('/sos/ambassadors'),
                ),
              ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),
              
              const SizedBox(height: 12),
              
              GamCard(
                surface: GamSurface.paper,
                elevation: 1,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.1),
                      borderRadius: AppRadii.card,
                    ),
                    child: const Icon(Icons.health_and_safety_rounded, size: 18, color: Colors.orange),
                  ),
                  title: Text(l10n?.requestHelp ?? 'Request Help', style: AppTextStyles.labelLarge(context.clrInk)),
                  subtitle: Text(l10n?.requestHelpDesc ?? 'Non-emergency requests (e.g. advice)', style: AppTextStyles.bodySmall(context.clrInk3)),
                  trailing: Icon(Icons.chevron_right_rounded, color: context.clrInk4),
                  onTap: () => context.push('/sos/request'),
                ),
              ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1),
              
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
