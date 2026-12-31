import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../widgets/ev_components.dart';

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  int _openFaqIndex = 0;

  static const _faqs = [
    (
      q: 'How do I find nearby stations?',
      a: 'Open Home to see stations near your location, or browse the Stations tab.',
    ),
    (
      q: 'How do I get directions?',
      a: 'Open a station and tap Directions to continue in Google Maps.',
    ),
    (
      q: 'Where can I check connector information?',
      a: 'Open a station to see the connector and tariff information reported by Open Charge Map.',
    ),
  ];

  void _showTicketDialog(BuildContext context, String title, String detail) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title, style: EvTextStyles.headlineSm),
        content: Text(detail, style: EvTextStyles.bodyMd),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'OK',
              style: EvTextStyles.labelLg.copyWith(color: EvColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EvColors.surface,
      body: EvMobileFrame(
        child: Column(
          children: [
            EvHeader(
              title: 'Help & Support',
              onBack: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Contact Quick Cards
                  Row(
                    children: [
                      Expanded(
                        child: EvCard(
                          onTap: () => _showTicketDialog(
                            context,
                            'Live EV Support Chat',
                            'Connected with an EV specialist. Average wait time is under 30 seconds.',
                          ),
                          child: Column(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: const BoxDecoration(
                                  color: EvColors.primaryContainer,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.chat_bubble_outline,
                                  size: 20,
                                  color: EvColors.primary,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text('Live Chat', style: EvTextStyles.titleMd),
                              const SizedBox(height: 2),
                              Text(
                                'Instant response',
                                style: EvTextStyles.bodySm,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: EvCard(
                          onTap: () => _showTicketDialog(
                            context,
                            '24/7 Helpline',
                            'Toll-free roadside & charger assistance: 1800-103-4820',
                          ),
                          child: Column(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: const BoxDecoration(
                                  color: EvColors.primaryContainer,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.phone_in_talk_outlined,
                                  size: 20,
                                  color: EvColors.primary,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                '24/7 Helpline',
                                style: EvTextStyles.titleMd,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '1800-103-4820',
                                style: EvTextStyles.bodySm.copyWith(
                                  color: EvColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  Text(
                    'Report an Issue',
                    style: EvTextStyles.labelMd.copyWith(
                      color: EvColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  EvCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        _IssueRow(
                          icon: Icons.power_off_outlined,
                          title: 'Charger Not Responding',
                          onTap: () => _showTicketDialog(
                            context,
                            'Issue Logged',
                            'Station hardware diagnostics triggered for your selected bay.',
                          ),
                        ),
                        const Divider(
                          height: 1,
                          color: EvColors.outlineVariant,
                        ),
                        _IssueRow(
                          icon: Icons.receipt_long_outlined,
                          title: 'Payment or Refund Query',
                          onTap: () => _showTicketDialog(
                            context,
                            'Billing Support',
                            'Our billing desk reviews duplicate or failed charges within 2 hours.',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  Text(
                    'Common Questions',
                    style: EvTextStyles.labelMd.copyWith(
                      color: EvColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...List.generate(_faqs.length, (i) {
                    final item = _faqs[i];
                    final isOpen = _openFaqIndex == i;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: EvCard(
                        padding: const EdgeInsets.all(14),
                        onTap: () => setState(() {
                          _openFaqIndex = isOpen ? -1 : i;
                        }),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item.q,
                                    style: EvTextStyles.titleMd,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Icon(
                                  isOpen
                                      ? Icons.keyboard_arrow_up
                                      : Icons.keyboard_arrow_down,
                                  size: 20,
                                  color: EvColors.secondaryText,
                                ),
                              ],
                            ),
                            if (isOpen) ...[
                              const SizedBox(height: 8),
                              Text(
                                item.a,
                                style: EvTextStyles.bodySm.copyWith(
                                  color: EvColors.onSurfaceVariant,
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
          ],
        ),
      ),
    );
  }
}

class _IssueRow extends StatelessWidget {
  const _IssueRow({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, size: 20, color: EvColors.primary),
            const SizedBox(width: 12),
            Expanded(child: Text(title, style: EvTextStyles.titleMd)),
            const Icon(
              Icons.chevron_right,
              size: 20,
              color: EvColors.secondaryText,
            ),
          ],
        ),
      ),
    );
  }
}
