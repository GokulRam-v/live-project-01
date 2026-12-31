// Converted from Payment pages/23_charging_completed_receipt.html
import 'package:material_ui/material_ui.dart';

import '../../routes.dart';
import '../../state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/ev_components.dart';

class ChargingCompletedScreen extends StatefulWidget {
  const ChargingCompletedScreen({super.key});

  @override
  State<ChargingCompletedScreen> createState() =>
      _ChargingCompletedScreenState();
}

class _ChargingCompletedScreenState extends State<ChargingCompletedScreen> {
  int _rating = 4;
  bool _invoiceSaved = false;

  @override
  Widget build(BuildContext context) {
    final appState = EvAppScope.of(context);
    final receipt = appState.lastReceipt;

    return Scaffold(
      backgroundColor: EvColors.surface,
      body: EvMobileFrame(
        child: Column(
          children: [
            Expanded(
              child: SafeArea(
                bottom: false,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    const SizedBox(height: 16),

                    // ── Success header ──────────────────────────────────
                    Center(
                      child: Container(
                        width: 64,
                        height: 64,
                        decoration: const BoxDecoration(
                          color: EvColors.lightGreen,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_circle,
                          size: 38,
                          color: EvColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Charging Completed',
                      textAlign: TextAlign.center,
                      style: EvTextStyles.headlineMd,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${receipt.stationName} · ${receipt.stationArea}',
                      textAlign: TextAlign.center,
                      style: EvTextStyles.bodyMd.copyWith(
                        color: EvColors.secondaryText,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ── Receipt card ────────────────────────────────────
                    EvCard(
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Receipt ID', style: EvTextStyles.bodySm),
                              Text(
                                receipt.receiptId,
                                style: EvTextStyles.monoMd,
                              ),
                            ],
                          ),
                          const Divider(
                            height: 24,
                            color: EvColors.outlineVariant,
                          ),
                          _ReceiptLine(
                            label: 'Total Energy',
                            value: '${receipt.energyKwh} kWh',
                          ),
                          const SizedBox(height: 12),
                          _ReceiptLine(
                            label: 'Charging Duration',
                            value: receipt.durationLabel,
                          ),
                          const SizedBox(height: 12),
                          _ReceiptLine(
                            label: 'Payment Method',
                            value: receipt.paymentMethod,
                          ),
                          const SizedBox(height: 12),
                          _ReceiptLine(
                            label: 'Miles Earned',
                            value: '+${receipt.milesEarned} Miles',
                            valueColor: EvColors.primary,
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
                                  'Final Amount Paid',
                                  style: EvTextStyles.titleMd,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '₹${receipt.amountPaid.toStringAsFixed(2)}',
                                style: EvTextStyles.headlineMd.copyWith(
                                  color: EvColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ── Rating card ─────────────────────────────────────
                    EvCard(
                      child: Column(
                        children: [
                          Text(
                            'Rate Your Experience',
                            style: EvTextStyles.titleMd,
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(5, (i) {
                              final filled = i < _rating;
                              return IconButton(
                                onPressed: () =>
                                    setState(() => _rating = i + 1),
                                icon: Icon(
                                  filled ? Icons.star : Icons.star_border,
                                  size: 30,
                                  color: filled
                                      ? EvColors.warning
                                      : EvColors.outline,
                                ),
                              );
                            }),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ── Download invoice button ─────────────────────────
                    EvSecondaryButton(
                      label: _invoiceSaved
                          ? 'Tax Invoice Downloaded (PDF)'
                          : 'Download Tax Invoice',
                      icon: Icons.receipt_long,
                      onPressed: () => setState(() => _invoiceSaved = true),
                    ),
                  ],
                ),
              ),
            ),

            // ── Back to Home ────────────────────────────────────────────
            EvStickyFooter(
              child: EvPrimaryButton(
                label: 'Back to Home Map',
                onPressed: () {
                  appState.setMainTab(0);
                  context.go(EvRoutes.homeShell);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReceiptLine extends StatelessWidget {
  const _ReceiptLine({
    required this.label,
    required this.value,
    this.valueColor = EvColors.onSurface,
  });

  final String label;
  final String value;
  final Color valueColor;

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
        Text(value, style: EvTextStyles.labelLg.copyWith(color: valueColor)),
      ],
    );
  }
}
