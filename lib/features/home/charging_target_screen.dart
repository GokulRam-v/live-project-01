// Converted from Payment pages/18_charging_target_cost_estimation.html
import 'package:material_ui/material_ui.dart';

import '../../models/ev_models.dart';
import '../../routes.dart';
import '../../state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/ev_components.dart';

class ChargingTargetScreen extends StatelessWidget {
  const ChargingTargetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = EvAppScope.of(context);
    final conn = appState.selectedConnector;
    final mode = appState.chargingMode;

    const tabs = [
      (mode: ChargingMode.amount, label: '₹ Amount'),
      (mode: ChargingMode.units, label: 'kWh'),
      (mode: ChargingMode.time, label: 'Time'),
      (mode: ChargingMode.soc, label: 'SOC %'),
    ];

    return Scaffold(
      backgroundColor: EvColors.surface,
      body: EvMobileFrame(
        child: Column(
          children: [
            EvHeader(
              title: 'Target & Cost Estimate',
              subtitle:
                  '${conn.label.split(' – ').first} · CCS2 · ₹${conn.tariffPerKwh.toInt()}/kWh',
              onBack: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // ── Mode Switcher Tabs ──────────────────────────────────
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: EvColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(EvRadii.md),
                    ),
                    child: Row(
                      children: tabs.map((t) {
                        final selected = t.mode == mode;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => appState.setChargingMode(t.mode),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: selected
                                    ? EvColors.surfaceContainer
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(EvRadii.sm),
                                boxShadow: selected
                                    ? const [
                                        BoxShadow(
                                          color: Color(0x0D0F172A),
                                          blurRadius: 4,
                                          offset: Offset(0, 1),
                                        ),
                                      ]
                                    : null,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                t.label,
                                style: EvTextStyles.labelSm.copyWith(
                                  color: selected
                                      ? EvColors.primary
                                      : EvColors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ── Preset / Target Card ────────────────────────────────
                  EvCard(child: _buildModePanel(appState, mode)),
                  const SizedBox(height: 16),

                  // ── Estimated Session Summary ───────────────────────────
                  EvCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Estimated Session Summary',
                          style: EvTextStyles.titleMd,
                        ),
                        const SizedBox(height: 12),
                        _SummaryRow(
                          label: 'Estimated Energy',
                          value:
                              '${appState.estimatedEnergyKwh.toStringAsFixed(1)} kWh',
                        ),
                        const SizedBox(height: 10),
                        _SummaryRow(
                          label: 'Estimated Duration',
                          value: '~${appState.estimatedMinutes} mins',
                        ),
                        const SizedBox(height: 10),
                        _SummaryRow(
                          label: 'Tariff Rate',
                          value:
                              '₹${conn.tariffPerKwh.toStringAsFixed(2)} / kWh',
                        ),
                        const SizedBox(height: 10),
                        _SummaryRow(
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
                ],
              ),
            ),
            EvStickyFooter(
              child: EvPrimaryButton(
                label: 'Review & Start',
                onPressed: () => context.push(EvRoutes.reviewStart),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModePanel(EvAppState appState, ChargingMode mode) {
    switch (mode) {
      case ChargingMode.amount:
        const presets = [250.0, 500.0, 1000.0];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Select Amount (₹)', style: EvTextStyles.labelMd),
            const SizedBox(height: 12),
            Row(
              children: presets.map((amt) {
                final selected = appState.targetAmount == amt;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: amt != presets.last ? 10 : 0,
                    ),
                    child: _PresetTile(
                      label: amt == 1000 ? '₹1,000' : '₹${amt.toInt()}',
                      selected: selected,
                      onTap: () => appState.setTargetAmount(amt),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        );

      case ChargingMode.units:
        const presets = [10.0, 25.0, 40.0];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Select Energy (kWh)', style: EvTextStyles.labelMd),
            const SizedBox(height: 12),
            Row(
              children: presets.map((kwh) {
                final selected = appState.targetKwh == kwh;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: kwh != presets.last ? 10 : 0,
                    ),
                    child: _PresetTile(
                      label: '${kwh.toInt()} kWh',
                      selected: selected,
                      onTap: () => appState.setTargetKwh(kwh),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        );

      case ChargingMode.time:
        const presets = [15, 30, 45, 60];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Select Duration (Minutes)', style: EvTextStyles.labelMd),
            const SizedBox(height: 12),
            Row(
              children: presets.map((mins) {
                final selected = appState.targetMinutes == mins;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: mins != presets.last ? 8 : 0,
                    ),
                    child: _PresetTile(
                      label: '${mins}m',
                      selected: selected,
                      onTap: () => appState.setTargetMinutes(mins),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        );

      case ChargingMode.soc:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Current: ${appState.selectedVehicle.currentSoc}%',
                  style: EvTextStyles.labelMd,
                ),
                Text(
                  'Target: ${appState.targetSoc}%',
                  style: EvTextStyles.labelMd.copyWith(color: EvColors.primary),
                ),
              ],
            ),
            Slider(
              min: 30,
              max: 100,
              value: appState.targetSoc.toDouble(),
              onChanged: (v) => appState.setTargetSoc(v.round()),
            ),
          ],
        );
    }
  }
}

class _PresetTile extends StatelessWidget {
  const _PresetTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(EvRadii.md),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 11),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected
              ? EvColors.primaryContainer
              : EvColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(EvRadii.md),
          border: Border.all(
            color: selected ? EvColors.primary : EvColors.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: Text(
          label,
          style: EvTextStyles.titleMd.copyWith(
            color: selected ? EvColors.onPrimaryContainer : EvColors.onSurface,
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            style: EvTextStyles.bodyMd.copyWith(color: EvColors.secondaryText),
          ),
        ),
        const SizedBox(width: 8),
        Text(value, style: EvTextStyles.labelLg),
      ],
    );
  }
}
