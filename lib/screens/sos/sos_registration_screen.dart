import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';
import '../../config/app_spacing.dart';
import '../../providers/auth_provider.dart';
import '../../services/sos_service.dart';
import '../../widgets/aangan/aangan.dart';
import 'package:gam/l10n/app_localizations.dart';

class SosRegistrationScreen extends StatefulWidget {
  const SosRegistrationScreen({super.key, required this.onRegistrationComplete});
  final VoidCallback onRegistrationComplete;

  @override
  State<SosRegistrationScreen> createState() => _SosRegistrationScreenState();
}

class _SosRegistrationScreenState extends State<SosRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _sosService = SosService();
  bool _isLoading = false;

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final userId = context.read<AuthProvider>().currentUser?.id;
      if (userId == null) throw Exception('User not logged in');

      await _sosService.addEmergencyContact(
        userId: userId,
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
      );

      if (mounted) {
        widget.onRegistrationComplete();
      }
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${l10n?.registrationFailed ?? "Registration failed: "}$e'),
            backgroundColor: AppColors.sindoor,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: context.clrParchment,
      appBar: GamAppBar(
        englishTitle: l10n?.gamGuardian ?? 'Gam Guardian',
        gujaratiTitle: '',
        bottomDivider: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.health_and_safety_rounded, size: 64, color: Colors.red),
            ).animate().scale(duration: 500.ms, curve: Curves.easeOutBack),
            const SizedBox(height: 24),
            Text(
              l10n?.sosRegistration ?? 'SOS Registration',
              textAlign: TextAlign.center,
              style: AppTextStyles.displayMedium(context.clrInk).copyWith(fontSize: 24),
            ),
            const SizedBox(height: 8),
            Text(
              l10n?.sosRegistrationDesc ?? 'To use the Gam Guardian SOS features, please provide an emergency contact. This person may be notified if you trigger an SOS.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium(context.clrInk3),
            ),
            const SizedBox(height: 32),
            GamCard(
              surface: GamSurface.paper,
              elevation: 1,
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GamEyebrow(l10n?.emergencyContactName ?? 'Emergency Contact Name', color: AppColors.saffron600),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        hintText: l10n?.emergencyContactNameHint ?? 'e.g., John Doe',
                        border: OutlineInputBorder(borderRadius: AppRadii.input),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                      validator: (v) => v == null || v.trim().isEmpty ? (l10n?.requiredField ?? 'Required') : null,
                    ),
                    const SizedBox(height: 20),
                    GamEyebrow(l10n?.emergencyContactPhone ?? 'Emergency Contact Phone', color: AppColors.saffron600),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        hintText: l10n?.emergencyContactPhoneHint ?? 'e.g., +91 9876543210',
                        border: OutlineInputBorder(borderRadius: AppRadii.input),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                      validator: (v) => v == null || v.trim().isEmpty ? (l10n?.requiredField ?? 'Required') : null,
                    ),
                  ],
                ),
              ),
            ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1, end: 0),
            const SizedBox(height: 32),
            GamButton(
              l10n?.completeRegistration ?? 'Complete Registration',
              icon: Icons.check_circle_outline_rounded,
              size: GamButtonSize.large,
              isLoading: _isLoading,
              onPressed: _register,
            ).animate().fadeIn(delay: 400.ms),
          ],
        ),
      ),
    );
  }
}
