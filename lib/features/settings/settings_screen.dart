import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'account_actions.dart';
import '../../routes.dart';
import '../../state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/ev_components.dart';
import '../home/vehicle_setup_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appState = EvAppScope.of(context);

    return Scaffold(
      backgroundColor: EvColors.surface,
      body: EvMobileFrame(
        child: Column(
          children: [
            EvHeader(
              title: 'Settings',
              onBack: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    'Vehicle',
                    style: EvTextStyles.labelMd.copyWith(
                      color: EvColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  EvCard(
                    padding: EdgeInsets.zero,
                    child: ListTile(
                      leading: const Icon(
                        Icons.electric_car_outlined,
                        color: EvColors.primary,
                      ),
                      title: Text(appState.selectedVehicle.displayName),
                      subtitle: Text(
                        appState.hasVehicle
                            ? '${appState.selectedVehicle.batteryKwh} kWh · ${appState.selectedVehicle.rangeKm} km'
                            : 'Choose a vehicle to personalize trip planning',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push<void>(
                        MaterialPageRoute(
                          builder: (_) =>
                              const VehicleSetupScreen(returnToCaller: true),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  Text(
                    'Charging & Map',
                    style: EvTextStyles.labelMd.copyWith(
                      color: EvColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Charging and map settings
                  EvCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        _SettingSwitchRow(
                          icon: Icons.ev_station_outlined,
                          title: 'Auto-Select CCS2',
                          subtitle:
                              'Prioritize fast DC connectors when available',
                          value: appState.autoSelectCcs2,
                          onChanged: (v) =>
                              appState.toggleSetting('autoSelectCcs2', v),
                        ),
                        const Divider(
                          height: 1,
                          color: EvColors.outlineVariant,
                        ),
                        _SettingSwitchRow(
                          icon: Icons.map_outlined,
                          title: 'Available Chargers Only',
                          subtitle: 'Hide occupied stations on map by default',
                          value: appState.availableChargersOnly,
                          onChanged: (v) => appState.toggleSetting(
                            'availableChargersOnly',
                            v,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Security and privacy
                  Text(
                    'Security & Privacy',
                    style: EvTextStyles.labelMd.copyWith(
                      color: EvColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Privacy and legal information.
                  EvCard(
                    padding: EdgeInsets.zero,
                    child: ListTile(
                      leading: const Icon(
                        Icons.privacy_tip_outlined,
                        color: EvColors.primary,
                      ),
                      title: const Text('Privacy Policy'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push(EvRoutes.privacyPolicy),
                    ),
                  ),

                  const SizedBox(height: 22),

                  // Account actions
                  EvSecondaryButton(
                    label: 'Sign Out',
                    icon: Icons.logout,
                    onPressed: () {
                      signOutAccount(context, ref);
                    },
                  ),

                  const SizedBox(height: 8),

                  Center(
                    child: TextButton(
                      onPressed: () => deleteAccount(context, ref),
                      child: Text(
                        'Delete Account',
                        style: EvTextStyles.labelMd.copyWith(
                          color: EvColors.error,
                        ),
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
}

class _SettingSwitchRow extends StatelessWidget {
  const _SettingSwitchRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Icon(icon, size: 20, color: EvColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: EvTextStyles.titleMd),
                Text(subtitle, style: EvTextStyles.bodySm),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            activeTrackColor: EvColors.primary,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
