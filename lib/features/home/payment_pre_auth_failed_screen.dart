import 'package:material_ui/material_ui.dart';

import '../../routes.dart';
import '../../state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/ev_components.dart';
import 'payment_pre_auth_screen.dart';

/// Converted from `Payment pages/21_payment_pre_auth_failed.html`.
class PaymentPreAuthFailedScreen extends StatelessWidget {
  const PaymentPreAuthFailedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = EvAppScope.of(context);
    final station = appState.selectedStation;
    final conn = appState.selectedConnector;
    final payable = appState.estimatedPayable;

    return Scaffold(
      backgroundColor: EvColors.surface,
      body: EvMobileFrame(
        child: Column(
          children: [
            EvHeader(
              title: 'Payment & Pre-Auth',
              subtitle: '${station.name} · Bay 02',
              onBack: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  EvCard(
                    backgroundColor: EvColors.errorContainer,
                    borderColor: EvColors.error,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.error,
                          size: 24,
                          color: EvColors.error,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Payment Failed',
                                style: EvTextStyles.titleMd.copyWith(
                                  color: EvColors.onErrorContainer,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'UPI request declined or timed out',
                                style: EvTextStyles.labelMd.copyWith(
                                  color: EvColors.onErrorContainer,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '₹${payable.toStringAsFixed(2)} hold was not completed. No charging session started. Any pending bank debit auto-reverses.',
                                style: EvTextStyles.bodySm.copyWith(
                                  color: EvColors.onErrorContainer,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  EvCard(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        _FailedSummaryRow(
                          label: 'Connector',
                          value:
                              '${conn.label} · ${conn.maxPowerKw} kW ${conn.currentType} · ₹${conn.tariffPerKwh.toInt()}/kWh',
                        ),
                        const SizedBox(height: 8),
                        _FailedSummaryRow(
                          label: 'Target',
                          value: appState.targetLabel,
                        ),
                        const SizedBox(height: 8),
                        _FailedSummaryRow(
                          label: 'Hold Amount',
                          value: '₹${payable.toStringAsFixed(2)}',
                          emphasize: true,
                        ),
                        const Divider(
                          height: 20,
                          color: EvColors.outlineVariant,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Ref ID',
                              style: EvTextStyles.bodySm.copyWith(
                                color: EvColors.secondaryText,
                              ),
                            ),
                            Text(
                              'TXN-FAIL-90412',
                              style: EvTextStyles.monoMd.copyWith(
                                color: EvColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Try Another UPI App', style: EvTextStyles.titleMd),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: EvColors.surfaceContainer,
                          borderRadius: BorderRadius.circular(EvRadii.full),
                          border: Border.all(color: EvColors.outlineVariant),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.account_balance,
                              size: 14,
                              color: EvColors.primary,
                            ),
                            SizedBox(width: 4),
                            Text('UPI Only', style: EvTextStyles.labelSm),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    childAspectRatio: 2.4,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    children: [
                      PaymentUpiTile(
                        app: 'GPay',
                        icon: Icons.qr_code_scanner,
                        selected: appState.selectedUpiApp == 'GPay',
                        onTap: () => appState.selectUpiApp('GPay'),
                      ),
                      PaymentUpiTile(
                        app: 'PhonePe',
                        icon: Icons.smartphone,
                        selected: appState.selectedUpiApp == 'PhonePe',
                        onTap: () => appState.selectUpiApp('PhonePe'),
                      ),
                      PaymentUpiTile(
                        app: 'Paytm',
                        icon: Icons.payments,
                        selected: appState.selectedUpiApp == 'Paytm',
                        onTap: () => appState.selectUpiApp('Paytm'),
                      ),
                      PaymentUpiTile(
                        app: 'BHIM UPI',
                        icon: Icons.account_balance,
                        selected: appState.selectedUpiApp == 'BHIM UPI',
                        onTap: () => appState.selectUpiApp('BHIM UPI'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: TextButton.icon(
                      onPressed: () => context.push(EvRoutes.helpSupport),
                      icon: const Icon(
                        Icons.support_agent,
                        size: 16,
                        color: EvColors.primary,
                      ),
                      label: Text(
                        'Need help? Contact Support',
                        style: EvTextStyles.labelMd.copyWith(
                          color: EvColors.primary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            EvStickyFooter(
              child: Column(
                children: [
                  EvPrimaryButton(
                    label: 'Retry ₹${payable.toInt()} via UPI',
                    icon: Icons.refresh,
                    onPressed: () =>
                        context.pushReplacement(EvRoutes.paymentPreAuth),
                  ),
                  const SizedBox(height: 10),
                  EvSecondaryButton(
                    label: 'Back to Review',
                    backgroundColor: EvColors.surfaceContainer,
                    foregroundColor: EvColors.onSurface,
                    onPressed: () =>
                        context.pushReplacement(EvRoutes.reviewStart),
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

class _FailedSummaryRow extends StatelessWidget {
  const _FailedSummaryRow({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Flexible(
          child: Text(
            label,
            style: EvTextStyles.bodySm.copyWith(color: EvColors.secondaryText),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: emphasize
                ? EvTextStyles.titleMd
                : EvTextStyles.labelMd.copyWith(color: EvColors.onSurface),
          ),
        ),
      ],
    );
  }
}
