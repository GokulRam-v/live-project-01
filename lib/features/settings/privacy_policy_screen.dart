import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../widgets/ev_components.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  static const sections = [
    (
      'About this policy',
      'This policy describes how EV Charger handles information when you browse charging stations, plan trips or sign in.',
    ),
    (
      'Information used',
      'Phone sign-in uses your mobile number and verification information through Firebase Authentication. Your name and profile photo are saved in the app’s local database on your device.',
    ),
    (
      'Location and search',
      'If you grant location permission, the app uses your position to show nearby stations and help plan routes. Station searches send geographic areas to Open Charge Map. Trip planning sends route coordinates to the routing service. Address lookup uses your device’s geocoding service. Map tiles are requested from OpenStreetMap.',
    ),
    (
      'Diagnostics and notifications',
      'Firebase services may process app usage events, crash diagnostics, device identifiers and notification registration tokens to support analytics, reliability, security and notifications.',
    ),
    (
      'Sharing and security',
      'Information is sent to the service providers needed for these features. Network requests use HTTPS. Avoid putting sensitive personal information in search fields.',
    ),
    (
      'Your choices and deletion',
      'You can change location and notification permissions in device settings. Delete Account in Settings requests account deletion. Clearing app data removes locally stored profile information.',
    ),
    (
      'Policy updates',
      'This policy may change as the app’s features change. Review this page for the current version.',
    ),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: EvColors.surface,
    body: EvMobileFrame(
      child: Column(
        children: [
          EvHeader(
            title: 'Privacy Policy',
            onBack: () => Navigator.of(context).pop(),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final section in sections)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: EvCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(section.$1, style: EvTextStyles.titleMd),
                          const SizedBox(height: 6),
                          Text(section.$2, style: EvTextStyles.bodyMd),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
