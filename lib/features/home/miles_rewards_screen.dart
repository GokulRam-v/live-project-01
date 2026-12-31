import 'package:material_ui/material_ui.dart';

import '../../state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/ev_components.dart';

class MilesRewardsScreen extends StatelessWidget {
  const MilesRewardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = EvAppScope.of(context);

    return Scaffold(
      backgroundColor: EvColors.surface,
      body: EvMobileFrame(
        child: Column(
          children: [
            EvHeader(
              title: 'Miles & Rewards',
              onBack: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Hero Card
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: EvColors.darkGreen,
                      borderRadius: BorderRadius.circular(EvRadii.xl),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x1E0F172A),
                          blurRadius: 14,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Available Miles Balance',
                              style: EvTextStyles.labelMd.copyWith(
                                color: EvColors.lightGreen,
                              ),
                            ),
                            const Icon(
                              Icons.loyalty,
                              size: 24,
                              color: EvColors.accentGreen,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              _formatNumber(appState.milesBalance),
                              style: EvTextStyles.displayLg.copyWith(
                                color: EvColors.onPrimary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Miles',
                              style: EvTextStyles.titleMd.copyWith(
                                color: EvColors.lightGreen,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton(
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Select an offer below to redeem Miles',
                                      ),
                                    ),
                                  );
                                },
                                style: FilledButton.styleFrom(
                                  backgroundColor: EvColors.surfaceContainer,
                                  foregroundColor: EvColors.darkGreen,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 11,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      EvRadii.md,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  'Redeem Rewards',
                                  style: EvTextStyles.labelMd.copyWith(
                                    color: EvColors.darkGreen,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: FilledButton(
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Earn 1 Mile per ₹10 spent on EV charging!',
                                      ),
                                    ),
                                  );
                                },
                                style: FilledButton.styleFrom(
                                  backgroundColor: EvColors.primary,
                                  foregroundColor: EvColors.onPrimary,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 11,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      EvRadii.md,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  'Earn Miles',
                                  style: EvTextStyles.labelMd.copyWith(
                                    color: EvColors.onPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  Text('Achievement Badges', style: EvTextStyles.titleMd),
                  const SizedBox(height: 10),
                  const Row(
                    children: [
                      Expanded(
                        child: _BadgeCard(
                          icon: Icons.eco,
                          label: 'Eco Pioneer',
                          unlocked: true,
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: _BadgeCard(
                          icon: Icons.bolt,
                          label: '10+ Charges',
                          unlocked: true,
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: _BadgeCard(
                          icon: Icons.route,
                          label: 'Highway Pro',
                          unlocked: false,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  Text('Redeemable Offers', style: EvTextStyles.titleMd),
                  const SizedBox(height: 10),
                  ...appState.offers.map((offer) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: EvCard(
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    offer.title,
                                    style: EvTextStyles.titleMd,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    offer.subtitle,
                                    style: EvTextStyles.bodySm,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            FilledButton(
                              onPressed: offer.redeemed
                                  ? null
                                  : () {
                                      final ok = appState.redeemOffer(offer.id);
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                ok
                                                    ? '${offer.title} redeemed!'
                                                    : 'Not enough Miles',
                                              ),
                                            ),
                                          );
                                    },
                              style: FilledButton.styleFrom(
                                backgroundColor: EvColors.primary,
                                foregroundColor: EvColors.onPrimary,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    EvRadii.md,
                                  ),
                                ),
                              ),
                              child: Text(
                                offer.redeemed
                                    ? 'Redeemed'
                                    : '${_formatNumber(offer.costMiles)} Miles',
                                style: EvTextStyles.labelMd.copyWith(
                                  color: offer.redeemed
                                      ? EvColors.onSurfaceVariant
                                      : EvColors.onPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 10),

                  EvCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Recent Miles History',
                          style: EvTextStyles.titleMd,
                        ),
                        const SizedBox(height: 10),
                        ...appState.rewardTransactions.map((tx) {
                          final positive = tx.milesDelta >= 0;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    tx.title,
                                    style: EvTextStyles.bodyMd,
                                  ),
                                ),
                                Text(
                                  '${positive ? '+' : ''}${tx.milesDelta} Miles',
                                  style: EvTextStyles.labelMd.copyWith(
                                    color: positive
                                        ? EvColors.primary
                                        : EvColors.error,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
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

  String _formatNumber(int n) {
    final s = n.toString();
    if (s.length <= 3) return s;
    return '${s.substring(0, s.length - 3)},${s.substring(s.length - 3)}';
  }
}

class _BadgeCard extends StatelessWidget {
  const _BadgeCard({
    required this.icon,
    required this.label,
    required this.unlocked,
  });

  final IconData icon;
  final String label;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    return EvCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: unlocked
                  ? EvColors.lightGreen
                  : EvColors.surfaceContainerLow,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 22,
              color: unlocked ? EvColors.primary : EvColors.secondaryText,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: EvTextStyles.labelSm.copyWith(
              color: unlocked ? EvColors.onSurface : EvColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}
