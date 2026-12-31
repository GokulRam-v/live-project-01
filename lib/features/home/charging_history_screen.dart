import 'package:material_ui/material_ui.dart';

import '../../routes.dart';
import '../../state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/ev_components.dart';

class ChargingHistoryScreen extends StatelessWidget {
  const ChargingHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = EvAppScope.of(context);
    final history = appState.history;
    final totalKwh = history.fold<double>(0, (sum, h) => sum + h.energyKwh);

    return Scaffold(
      backgroundColor: EvColors.surface,
      body: EvMobileFrame(
        child: Column(
          children: [
            EvHeader(
              title: 'Charging History',
              subtitle:
                  '${history.length + 11} sessions · ${(totalKwh + 249.0).toStringAsFixed(1)} kWh total',
              onBack: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: history.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final item = history[index];
                  return EvCard(
                    child: Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.stationName,
                                    style: EvTextStyles.titleMd,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item.dateLabel,
                                    style: EvTextStyles.bodySm,
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '₹${item.amountPaid.toStringAsFixed(2)}',
                              style: EvTextStyles.titleMd.copyWith(
                                color: EvColors.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.only(top: 10),
                          decoration: const BoxDecoration(
                            border: Border(
                              top: BorderSide(color: EvColors.outlineVariant),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${item.energyKwh} kWh delivered',
                                    style: EvTextStyles.labelMd,
                                  ),
                                  Text(
                                    item.txnId,
                                    style: EvTextStyles.monoMd.copyWith(
                                      color: EvColors.secondaryText,
                                    ),
                                  ),
                                ],
                              ),
                              InkWell(
                                onTap: () {
                                  appState.openReceipt(item);
                                  context.push(EvRoutes.chargingCompleted);
                                },
                                borderRadius: BorderRadius.circular(EvRadii.md),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: EvColors.primaryContainer,
                                    borderRadius: BorderRadius.circular(
                                      EvRadii.md,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.receipt_long,
                                        size: 16,
                                        color: EvColors.onPrimaryContainer,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Receipt',
                                        style: EvTextStyles.labelMd.copyWith(
                                          color: EvColors.onPrimaryContainer,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
