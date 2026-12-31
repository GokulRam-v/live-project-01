import 'package:material_ui/material_ui.dart';

import '../../routes.dart';
import '../../state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/ev_components.dart';

class SlotBookingScreen extends StatefulWidget {
  const SlotBookingScreen({super.key});

  @override
  State<SlotBookingScreen> createState() => _SlotBookingScreenState();
}

class _SlotBookingScreenState extends State<SlotBookingScreen> {
  int _selectedConnIdx = 0;
  int _selectedDateIdx = 0;
  String _selectedSlot = '11:00 AM';

  static const _dates = [
    (top: 'Today', date: '04 Dec'),
    (top: 'Sat', date: '05 Dec'),
    (top: 'Sun', date: '06 Dec'),
    (top: 'Mon', date: '07 Dec'),
  ];

  static const _slots = [
    (time: '10:30 AM', disabled: false),
    (time: '11:00 AM', disabled: false),
    (time: '11:30 AM', disabled: false),
    (time: '12:00 PM', disabled: true),
    (time: '12:30 PM', disabled: false),
    (time: '01:00 PM', disabled: false),
  ];

  void _confirmBooking() {
    final appState = EvAppScope.of(context);
    final station = appState.selectedStation;
    final connectors = station.connectors.where((c) => c.isAvailable).toList();
    final conn = connectors.isNotEmpty
        ? connectors[_selectedConnIdx.clamp(0, connectors.length - 1)]
        : station.connectors.first;

    appState.addBooking(
      stationName: station.name,
      dateLabel: _dates[_selectedDateIdx].top == 'Today'
          ? 'Today'
          : _dates[_selectedDateIdx].date,
      timeRange: '$_selectedSlot – 30m',
      connectorLabel: '${conn.label.split(' – ').first} (${conn.type})',
    );

    appState.setMainTab(2);
    context.go(EvRoutes.homeShell);
  }

  @override
  Widget build(BuildContext context) {
    final appState = EvAppScope.of(context);
    final station = appState.selectedStation;
    final connectors = station.connectors
        .where((c) => c.isAvailable)
        .take(2)
        .toList();
    final displayConns = connectors.isNotEmpty
        ? connectors
        : [station.connectors.first];

    return Scaffold(
      backgroundColor: EvColors.surface,
      body: EvMobileFrame(
        child: Column(
          children: [
            EvHeader(
              title: 'Book a Charging Slot',
              subtitle: '${station.name} · ${station.address.split(',').first}',
              onBack: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text('Select Connector', style: EvTextStyles.labelMd),
                  const SizedBox(height: 8),
                  Row(
                    children: List.generate(displayConns.length, (i) {
                      final conn = displayConns[i];
                      final selected = i == _selectedConnIdx;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: i < displayConns.length - 1 ? 10 : 0,
                          ),
                          child: InkWell(
                            onTap: () => setState(() => _selectedConnIdx = i),
                            borderRadius: BorderRadius.circular(EvRadii.md),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: selected
                                    ? EvColors.primaryContainer
                                    : EvColors.surfaceContainer,
                                borderRadius: BorderRadius.circular(EvRadii.md),
                                border: Border.all(
                                  color: selected
                                      ? EvColors.primary
                                      : EvColors.outlineVariant,
                                  width: selected ? 2 : 1,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    conn.label.split(' – ').first,
                                    style: EvTextStyles.labelMd.copyWith(
                                      color: selected
                                          ? EvColors.onPrimaryContainer
                                          : EvColors.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${conn.type} · ${conn.maxPowerKw} kW ${conn.currentType}',
                                    style: EvTextStyles.bodySm.copyWith(
                                      color: selected
                                          ? EvColors.onPrimaryContainer
                                          : EvColors.secondaryText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 20),
                  Text('Select Date', style: EvTextStyles.labelMd),
                  const SizedBox(height: 8),
                  Row(
                    children: List.generate(_dates.length, (i) {
                      final item = _dates[i];
                      final selected = i == _selectedDateIdx;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: i < _dates.length - 1 ? 8 : 0,
                          ),
                          child: InkWell(
                            onTap: () => setState(() => _selectedDateIdx = i),
                            borderRadius: BorderRadius.circular(EvRadii.md),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: selected
                                    ? EvColors.primary
                                    : EvColors.surfaceContainer,
                                borderRadius: BorderRadius.circular(EvRadii.md),
                                border: Border.all(
                                  color: selected
                                      ? EvColors.primary
                                      : EvColors.outlineVariant,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    item.top,
                                    style: EvTextStyles.labelSm.copyWith(
                                      color: selected
                                          ? EvColors.onPrimary
                                          : EvColors.secondaryText,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item.date,
                                    style: EvTextStyles.titleMd.copyWith(
                                      color: selected
                                          ? EvColors.onPrimary
                                          : EvColors.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 20),
                  Text('Available 30-Min Slots', style: EvTextStyles.labelMd),
                  const SizedBox(height: 8),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 3,
                    childAspectRatio: 2.35,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    children: _slots.map((slot) {
                      final selected = slot.time == _selectedSlot;
                      return InkWell(
                        onTap: slot.disabled
                            ? null
                            : () => setState(() => _selectedSlot = slot.time),
                        borderRadius: BorderRadius.circular(EvRadii.md),
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: slot.disabled
                                ? EvColors.surfaceContainerLow
                                : (selected
                                      ? EvColors.primaryContainer
                                      : EvColors.surfaceContainer),
                            borderRadius: BorderRadius.circular(EvRadii.md),
                            border: Border.all(
                              color: selected
                                  ? EvColors.primary
                                  : EvColors.outlineVariant,
                              width: selected ? 2 : 1,
                            ),
                          ),
                          child: Text(
                            slot.time,
                            style: EvTextStyles.labelMd.copyWith(
                              decoration: slot.disabled
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: slot.disabled
                                  ? EvColors.onSurfaceVariant
                                  : (selected
                                        ? EvColors.onPrimaryContainer
                                        : EvColors.onSurface),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  EvCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Reservation Fee (Adjusted in Bill)',
                                style: EvTextStyles.bodyMd.copyWith(
                                  color: EvColors.secondaryText,
                                ),
                              ),
                            ),
                            Text(
                              '₹50.00',
                              style: EvTextStyles.titleMd.copyWith(
                                color: EvColors.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Free cancellation up to 15 minutes before your slot.',
                          style: EvTextStyles.bodySm,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            EvStickyFooter(
              child: EvPrimaryButton(
                label: 'Confirm Booking · ₹50',
                icon: Icons.event_available,
                onPressed: _confirmBooking,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
