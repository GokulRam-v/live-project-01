import 'package:material_ui/material_ui.dart';

import '../../routes.dart';
import '../../state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/ev_components.dart';

/// Converted from `Payment pages/20_payment_pre_auth.html`.
class PaymentPreAuthScreen extends StatefulWidget {
  const PaymentPreAuthScreen({super.key});

  @override
  State<PaymentPreAuthScreen> createState() => _PaymentPreAuthScreenState();
}

class _PaymentPreAuthScreenState extends State<PaymentPreAuthScreen> {
  final TextEditingController _upiController = TextEditingController();
  bool _verified = false;

  bool _initialised = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialised) {
      final appState = EvAppScope.of(context);
      _upiController.text = appState.upiId;
      _verified = appState.upiVerified;
      _initialised = true;
    }
  }

  @override
  void dispose() {
    _upiController.dispose();
    super.dispose();
  }

  void _verifyUpi() {
    var value = _upiController.text.trim();
    if (value.isEmpty) {
      value = 'arjun.ev@okicici';
      _upiController.text = value;
    }
    EvAppScope.of(context).setUpiId(value);
    setState(() => _verified = true);
  }

  void _pay() {
    _showApproved();
  }

  void _showApproved() {
    final appState = EvAppScope.of(context);
    final hold = appState.estimatedPayable.toStringAsFixed(2);
    final station = appState.selectedStation;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: EvColors.surfaceContainer,
            borderRadius: BorderRadius.circular(EvRadii.xl),
            border: Border.all(color: EvColors.outlineVariant),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  color: EvColors.successContainer,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle,
                  size: 32,
                  color: EvColors.success,
                ),
              ),
              const SizedBox(height: 12),
              Text('Pre-Auth Approved', style: EvTextStyles.headlineSm),
              const SizedBox(height: 6),
              Text(
                '₹$hold UPI hold confirmed. Starting ${station.name} · Bay 02…',
                textAlign: TextAlign.center,
                style: EvTextStyles.bodyMd.copyWith(
                  color: EvColors.secondaryText,
                ),
              ),
              const SizedBox(height: 16),
              EvPrimaryButton(
                label: 'Start Live Charging',
                icon: Icons.bolt,
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  EvAppScope.of(context).startSession();
                  context.pushReplacement(EvRoutes.liveCharging);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Pre-Auth Summary',
                              style: EvTextStyles.titleMd,
                            ),
                            const EvStatusBadge(
                              label: 'Instant Hold',
                              backgroundColor: EvColors.primaryContainer,
                              foregroundColor: EvColors.onPrimaryContainer,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _SummaryRow(
                          label: 'Connector',
                          value:
                              '${conn.label} · ${conn.maxPowerKw} kW ${conn.currentType} · ₹${conn.tariffPerKwh.toInt()}/kWh',
                        ),
                        const SizedBox(height: 10),
                        _SummaryRow(
                          label: 'Target',
                          value:
                              '${appState.targetLabel} (~${appState.estimatedEnergyKwh.toStringAsFixed(1)} kWh · ~${appState.estimatedMinutes} mins)',
                        ),
                        const Divider(
                          height: 26,
                          color: EvColors.outlineVariant,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                'Hold Amount',
                                style: EvTextStyles.titleMd,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: EvColors.primaryContainer,
                                borderRadius: BorderRadius.circular(EvRadii.sm),
                              ),
                              child: Text(
                                '₹${payable.toStringAsFixed(2)}',
                                style: EvTextStyles.headlineSm.copyWith(
                                  color: EvColors.onPrimaryContainer,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: EvColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(EvRadii.md),
                            border: Border.all(color: EvColors.outlineVariant),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.verified_user,
                                size: 18,
                                color: EvColors.primary,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Unused amount is auto-refunded to your UPI bank account after charging ends. Final GST invoice appears on the receipt after CDR.',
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
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Payment Method', style: EvTextStyles.titleMd),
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
                  const SizedBox(height: 12),
                  EvCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Or pay using UPI ID',
                          style: EvTextStyles.labelMd.copyWith(
                            color: EvColors.secondaryText,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _upiController,
                                keyboardType: TextInputType.emailAddress,
                                style: EvTextStyles.bodyMd,
                                decoration: const InputDecoration(
                                  hintText: 'Enter UPI ID (e.g., name@okicici)',
                                  isDense: true,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            InkWell(
                              onTap: _verifyUpi,
                              borderRadius: BorderRadius.circular(EvRadii.full),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: _verified
                                      ? EvColors.successContainer
                                      : EvColors.primaryContainer,
                                  borderRadius: BorderRadius.circular(
                                    EvRadii.full,
                                  ),
                                ),
                                child: Text(
                                  _verified ? 'Verified' : 'Verify',
                                  style: EvTextStyles.labelSm.copyWith(
                                    color: _verified
                                        ? EvColors.onSuccessContainer
                                        : EvColors.onPrimaryContainer,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (_verified) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(
                                Icons.check_circle,
                                size: 14,
                                color: EvColors.success,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'UPI ID verified · Arjun Kumar',
                                style: EvTextStyles.bodySm.copyWith(
                                  color: EvColors.success,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            EvStickyFooter(
              child: Column(
                children: [
                  EvPrimaryButton(
                    label: 'Pay ₹${payable.toInt()} via UPI',
                    icon: Icons.lock,
                    onPressed: _pay,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Secured by UPI · Instant Pre-Auth',
                    textAlign: TextAlign.center,
                    style: EvTextStyles.bodySm,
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

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Flexible(
          child: Text(
            label,
            style: EvTextStyles.bodyMd.copyWith(color: EvColors.secondaryText),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: EvTextStyles.labelLg,
          ),
        ),
      ],
    );
  }
}

/// Selectable UPI app tile shared by the pre-auth and pre-auth failed screens.
class PaymentUpiTile extends StatelessWidget {
  const PaymentUpiTile({
    super.key,
    required this.app,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String app;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return EvCard(
      selected: selected,
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: selected
                  ? EvColors.primaryContainer
                  : EvColors.surfaceContainerLow,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: EvColors.primary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              app,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: EvTextStyles.titleMd,
            ),
          ),
          Icon(
            selected
                ? Icons.radio_button_checked
                : Icons.radio_button_unchecked,
            size: 18,
            color: selected ? EvColors.primary : EvColors.outline,
          ),
        ],
      ),
    );
  }
}
