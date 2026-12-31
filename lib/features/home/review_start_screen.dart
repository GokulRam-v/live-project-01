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
              subtitle: 'Confirm session details',
              onBack: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Vehicle & Connection Ready Banner
                  EvCard(
                    backgroundColor: EvColors.primaryContainer,
                    borderColor: EvColors.primary.withValues(alpha: 0.25),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: EvColors.surfaceContainer,
                                borderRadius: BorderRadius.circular(
                                  EvRadii.full,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.lock_outline,
                                    size: 13,
                                    color: EvColors.primary,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    'Connector Locked · Ready to Charge',
                                    style: EvTextStyles.labelSm.copyWith(
                                      color: EvColors.onPrimaryContainer,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: EvColors.surfaceContainer,
                                borderRadius: BorderRadius.circular(EvRadii.md),
                              ),
                              child: Icon(
                                vehicle.category.icon,
                                size: 24,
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
                                  const SizedBox(height: 2),
                                  Text(
                                    '${vehicle.category.label} · ${vehicle.rangeKm} km · ${vehicle.currentSoc}% SoC',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: EvTextStyles.bodySm.copyWith(
                                      color: EvColors.darkGreen,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Station & Connector Summary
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
                                  const SizedBox(height: 2),
                                  Text(
                                    station.address,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: EvTextStyles.bodySm,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            const EvStatusBadge(
                              label: 'Bay 02',
                              backgroundColor: EvColors.surfaceContainerLow,
                              foregroundColor: EvColors.onSurface,
                            ),
                          ],
                        ),
                        const Divider(
                          height: 22,
                          color: EvColors.outlineVariant,
                        ),
                        Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: EvColors.primaryContainer,
                                borderRadius: BorderRadius.circular(EvRadii.md),
                              ),
                              child: const Icon(
                                Icons.ev_station,
                                size: 20,
                                color: EvColors.primary,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    conn.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: EvTextStyles.titleMd,
                                  ),
                                  Text(
                                    'Up to ${conn.maxPowerKw} kW ${conn.currentType}',
                                    style: EvTextStyles.bodySm,
                                  ),
                                ],
                              ),
                            ),
                            EvStatusBadge(
                              label: '₹${conn.tariffPerKwh.toInt()}/kWh',
                              backgroundColor: EvColors.primaryContainer,
                              foregroundColor: EvColors.onPrimaryContainer,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Session Summary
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

                  // Safety Note
                  EvCard(
                    backgroundColor: EvColors.surfaceContainerLow,
                    child: Row(
                      children: [
                        const Icon(
                          Icons.verified_user,
                          size: 22,
                          color: EvColors.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Auto-cut safety enabled. Charging stops automatically once your target is reached.',
                            style: EvTextStyles.bodySm.copyWith(
                              color: EvColors.onSurfaceVariant,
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
                onPressed: () => context.push(EvRoutes.liveCharging),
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
