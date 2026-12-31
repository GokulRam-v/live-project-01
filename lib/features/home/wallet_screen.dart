import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../state/app_state.dart';
import '../../widgets/ev_components.dart';

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  void _showPaymentNotice(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(
          Icons.account_balance_wallet_outlined,
          color: EvColors.primary,
        ),
        title: const Text('Payments not connected'),
        content: const Text(
          'Wallet top-ups and charging payments are not connected yet. No money will be added or charged.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final balance = EvAppScope.of(context).walletBalance;
    return Scaffold(
      backgroundColor: EvColors.surface,
      body: EvMobileFrame(
        child: Column(
          children: [
            const EvHeader(title: 'Wallet', subtitle: 'Your EV Charger balance'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                children: [
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [EvColors.darkGreen, EvColors.primary],
                      ),
                      borderRadius: BorderRadius.circular(EvRadii.xl),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x260D3928),
                          blurRadius: 22,
                          offset: Offset(0, 9),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(EvRadii.md),
                              ),
                              child: const Icon(
                                Icons.account_balance_wallet_outlined,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Available balance',
                                style: EvTextStyles.labelLg.copyWith(
                                  color: Colors.white.withValues(alpha: 0.88),
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.bolt_rounded,
                              color: EvColors.accentGreen,
                              size: 25,
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),
                        Text(
                          '₹${balance.toStringAsFixed(2)}',
                          style: EvTextStyles.displayLg.copyWith(
                            color: Colors.white,
                            fontSize: 34,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Wallet balance',
                          style: EvTextStyles.bodySm.copyWith(
                            color: Colors.white.withValues(alpha: 0.78),
                          ),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () => _showPaymentNotice(context),
                            icon: const Icon(Icons.add),
                            label: const Text('Add money'),
                            style: FilledButton.styleFrom(
                              foregroundColor: EvColors.darkGreen,
                              backgroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(EvRadii.md),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text('Recent activity', style: EvTextStyles.titleMd),
                  const SizedBox(height: 10),
                  EvCard(
                    child: Column(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: const BoxDecoration(
                            color: EvColors.surfaceContainerLow,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.receipt_long_outlined,
                            color: EvColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No wallet activity yet',
                          style: EvTextStyles.titleMd,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Your wallet activity will appear here when payments are available.',
                          textAlign: TextAlign.center,
                          style: EvTextStyles.bodySm.copyWith(
                            color: EvColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Wallet payments are not connected. The displayed balance is app state and does not represent real funds.',
                    textAlign: TextAlign.center,
                    style: EvTextStyles.bodySm.copyWith(
                      color: EvColors.secondaryText,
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
