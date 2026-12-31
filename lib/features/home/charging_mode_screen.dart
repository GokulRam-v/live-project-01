// Converted from Payment pages/17_charging_mode_selection.html
import 'package:material_ui/material_ui.dart';

import '../../models/ev_models.dart';
import '../../routes.dart';
import '../../state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/ev_components.dart';

class ChargingModeScreen extends StatelessWidget {
  const ChargingModeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = EvAppScope.of(context);
    final conn = appState.selectedConnector;
    final activeMode = appState.chargingMode;

    return Scaffold(
      backgroundColor: EvColors.surface,
      body: EvMobileFrame(
        child: Column(
          children: [
            EvHeader(
              title: 'Charging Mode',
              subtitle:
                  '${conn.label.split(' – ').first} · ${conn.maxPowerKw} kW ${conn.currentType}',
              onBack: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    'Choose how you want to control this charging session.',
                    style: EvTextStyles.bodyMd.copyWith(
                      color: EvColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...ChargingMode.values.map((mode) {
                    final selected = mode == activeMode;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: EvCard(
                        selected: selected,
                        onTap: () => appState.setChargingMode(mode),
                        child: Row(
                          children: [
                            // Mode icon box
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: selected
                                    ? EvColors.primaryContainer
                                    : EvColors.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(EvRadii.md),
                              ),
                              child: Icon(
                                mode.icon,
                                size: 24,
                                color: EvColors.primary,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(mode.title, style: EvTextStyles.titleMd),
                                  const SizedBox(height: 2),
                                  Text(
                                    mode.subtitle,
                                    style: EvTextStyles.bodySm,
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              selected
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_unchecked,
                              color: selected
                                  ? EvColors.primary
                                  : EvColors.outline,
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
            EvStickyFooter(
              child: EvPrimaryButton(
                label: 'Set Charging Target',
                onPressed: () => context.push(EvRoutes.chargingTarget),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
