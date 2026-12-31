// Converted from Payment pages/16_connector_selection.html
import 'package:material_ui/material_ui.dart';

import '../../routes.dart';
import '../../state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/ev_components.dart';

class ConnectorSelectionScreen extends StatelessWidget {
  const ConnectorSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = EvAppScope.of(context);
    final station = appState.selectedStation;
    final vehicle = appState.selectedVehicle;
    final selectedConn = appState.selectedConnector;

    return Scaffold(
      backgroundColor: EvColors.surface,
      body: EvMobileFrame(
        child: Column(
          children: [
            EvHeader(
              title: 'Select Connector',
              subtitle:
                  '${station.name} · ${station.connectors.length} Connectors Found',
              onBack: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Vehicle match banner
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: EvColors.primaryContainer,
                      borderRadius: BorderRadius.circular(EvRadii.md),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.verified,
                          size: 20,
                          color: EvColors.primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              style: EvTextStyles.bodySm.copyWith(
                                color: EvColors.onPrimaryContainer,
                              ),
                              children: [
                                const TextSpan(text: 'Matched for your '),
                                TextSpan(
                                  text: vehicle.displayName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const TextSpan(text: ' (CCS2 / Type 2)'),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...station.connectors.map((conn) {
                    final isSelected = selectedConn.id == conn.id;
                    final available = conn.isAvailable;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: EvCard(
                        selected: isSelected && available,
                        backgroundColor: available
                            ? EvColors.surfaceContainer
                            : EvColors.surfaceContainerLow,
                        onTap: available
                            ? () => appState.selectConnector(conn)
                            : null,
                        child: Column(
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Connector icon
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: available && isSelected
                                        ? EvColors.primaryContainer
                                        : (available
                                              ? EvColors.surfaceContainerLow
                                              : EvColors.surfaceContainer),
                                    borderRadius: BorderRadius.circular(
                                      EvRadii.md,
                                    ),
                                  ),
                                  child: Icon(
                                    conn.currentType == 'AC'
                                        ? Icons.power
                                        : Icons.ev_station,
                                    size: 24,
                                    color: available
                                        ? (isSelected
                                              ? EvColors.primary
                                              : EvColors.onSurface)
                                        : EvColors.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        conn.label,
                                        style: EvTextStyles.titleMd.copyWith(
                                          color: available
                                              ? EvColors.onSurface
                                              : EvColors.onSurfaceVariant,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Up to ${conn.maxPowerKw} kW ${conn.currentType} · ₹${conn.tariffPerKwh.toInt()}/kWh',
                                        style: EvTextStyles.bodySm,
                                      ),
                                    ],
                                  ),
                                ),
                                // Status badge
                                EvStatusBadge(
                                  label: available
                                      ? 'Available'
                                      : 'In Use · ${conn.busyEtaMinutes ?? 15}m',
                                  backgroundColor: available
                                      ? EvColors.successContainer
                                      : EvColors.warningContainer,
                                  foregroundColor: available
                                      ? EvColors.onSuccessContainer
                                      : EvColors.onWarningContainer,
                                ),
                              ],
                            ),
                            // "Compatible / Selected" row for available connectors
                            if (available) ...[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.only(top: 10),
                                decoration: const BoxDecoration(
                                  border: Border(
                                    top: BorderSide(
                                      color: EvColors.outlineVariant,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.check_circle,
                                            size: 16,
                                            color: EvColors.primary,
                                          ),
                                          const SizedBox(width: 4),
                                          Flexible(
                                            child: Text(
                                              'Compatible with ${vehicle.model}',
                                              style: EvTextStyles.labelMd
                                                  .copyWith(
                                                    color: EvColors.primary,
                                                  ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (isSelected) ...[
                                      const SizedBox(width: 8),
                                      Text(
                                        'Selected',
                                        style: EvTextStyles.labelSm.copyWith(
                                          color: EvColors.primary,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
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
                label: 'Continue with ${selectedConn.label.split(' – ').first}',
                onPressed: selectedConn.isAvailable
                    ? () => context.push(EvRoutes.chargingMode)
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
