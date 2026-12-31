// Converted from Payment pages/19_review_start_charging.html
import 'package:material_ui/material_ui.dart';

import '../../routes.dart';
import '../../state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/ev_components.dart';

class ReviewStartScreen extends StatelessWidget {
  const ReviewStartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = EvAppScope.of(context);
    final station = appState.selectedStation;
    final conn = appState.selectedConnector;
    final vehicle = appState.selectedVehicle;

    return Scaffold(
      backgroundColor: EvColors.surface,
      body: EvMobileFrame(
        child: Column(
          children: [
            EvHeader(
              title: 'Review & Start',
              subtitle: 'Confirm session details before starting',
              onBack: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // ── Vehicle & Connection Ready Banner ───────────────────
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: EvColors.primaryContainer,
                      borderRadius: BorderRadius.circular(EvRadii.lg),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: EvColors.surfaceContainer,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.ev_station,
                            size: 22,
                            color: EvColors.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                vehicle.displayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: EvTextStyles.titleMd.copyWith(
                                  color: EvColors.onPrimaryContainer,
                                ),
                              ),
                              Text(
                                'Connector Locked · Ready to Charge',
                                style: EvTextStyles.bodySm.copyWith(
                                  color: EvColors.onPrimaryContainer,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // ── Station & Connector Summary ─────────────────────────
                  EvCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    station.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: EvTextStyles.titleMd,
                                  ),
                                  Text(
                                    '${conn.label.split(' – ').first} · ${conn.type} (${conn.maxPowerKw} kW ${conn.currentType})',
                                    style: EvTextStyles.bodySm,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            EvStatusBadge(
                              label: '₹${conn.tariffPerKwh.toInt()}/kWh',
                              backgroundColor: EvColors.surfaceContainerLow,
                              foregroundColor: EvColors.onSurface,
                            ),
                          ],
                        ),
                        const Divider(
                          height: 20,
                          color: EvColors.outlineVariant,
                        ),
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on,
                              size: 18,
                              color: EvColors.primary,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                '${station.address} · Bay 02',
                                style: EvTextStyles.bodySm,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // ── Session Summary ─────────────────────────────────────
                  EvCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Session Summary', style: EvTextStyles.titleMd),
                        const SizedBox(height: 12),
                        _ReviewRow(
                          label: 'Charging Target',
                          value: appState.targetLabel,
                          highlight: true,
                        ),
                        const SizedBox(height: 10),
                        _ReviewRow(
                          label: 'Estimated Energy',
                          value:
                              '${appState.estimatedEnergyKwh.toStringAsFixed(1)} kWh',
                        ),
                        const SizedBox(height: 10),
                        _ReviewRow(
                          label: 'Estimated Duration',
                          value: '~${appState.estimatedMinutes} mins',
                        ),
                        const SizedBox(height: 10),
                        _ReviewRow(
                          label: 'Platform & GST (5%)',
                          value: '₹${appState.estimatedTax.toStringAsFixed(2)}',
                        ),
                        const Divider(
                          height: 24,
                          color: EvColors.outlineVariant,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                'Total Estimated Cost',
                                style: EvTextStyles.titleMd,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '₹${appState.estimatedPayable.toStringAsFixed(2)}',
                              style: EvTextStyles.headlineSm.copyWith(
                                color: EvColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // ── Auto-cut Safety Note ────────────────────────────────
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: EvColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(EvRadii.lg),
                      border: Border.all(color: EvColors.outlineVariant),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.verified_user,
                          size: 20,
                          color: EvColors.primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Auto-stops when your target is reached. You can stop charging anytime.',
                            style: EvTextStyles.bodySm.copyWith(
                              color: EvColors.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            EvStickyFooter(
              child: EvPrimaryButton(
                label: 'Start Charging Session',
                icon: Icons.bolt,
                onPressed: () => context.push(EvRoutes.paymentPreAuth),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            style: EvTextStyles.bodyMd.copyWith(
              color: EvColors.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: EvTextStyles.labelMd.copyWith(
            color: highlight ? EvColors.primary : EvColors.onSurface,
          ),
        ),
      ],
    );
  }
}
