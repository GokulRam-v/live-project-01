import 'package:material_ui/material_ui.dart';

import '../../models/ev_models.dart';
import '../../routes.dart';
import '../../state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/ev_components.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  BookingStatus _activeTab = BookingStatus.upcoming;

  @override
  Widget build(BuildContext context) {
    final appState = EvAppScope.of(context);
    final upcomingCount = appState.bookings
        .where((b) => b.status == BookingStatus.upcoming)
        .length;
    final filtered = appState.bookings
        .where((b) => b.status == _activeTab)
        .toList();

    return Scaffold(
      backgroundColor: EvColors.surface,
      body: EvMobileFrame(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              decoration: const BoxDecoration(
                color: EvColors.surfaceContainer,
                border: Border(
                  bottom: BorderSide(color: EvColors.outlineVariant),
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('My Bookings', style: EvTextStyles.headlineSm),
                        TextButton(
                          onPressed: () => context.push(EvRoutes.slotBooking),
                          child: Text(
                            '+ New Slot',
                            style: EvTextStyles.labelMd.copyWith(
                              color: EvColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: EvColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(EvRadii.md),
                      ),
                      child: Row(
                        children: [
                          _BookingTabButton(
                            label: 'Upcoming ($upcomingCount)',
                            selected: _activeTab == BookingStatus.upcoming,
                            onTap: () => setState(
                              () => _activeTab = BookingStatus.upcoming,
                            ),
                          ),
                          _BookingTabButton(
                            label: 'Completed',
                            selected: _activeTab == BookingStatus.completed,
                            onTap: () => setState(
                              () => _activeTab = BookingStatus.completed,
                            ),
                          ),
                          _BookingTabButton(
                            label: 'Cancelled',
                            selected: _activeTab == BookingStatus.cancelled,
                            onTap: () => setState(
                              () => _activeTab = BookingStatus.cancelled,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Text(
                        'No ${_activeTab.name} bookings',
                        style: EvTextStyles.bodyMd.copyWith(
                          color: EvColors.secondaryText,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final booking = filtered[index];
                        final isUpcoming =
                            booking.status == BookingStatus.upcoming;

                        return EvCard(
                          selected: isUpcoming,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          booking.refCode,
                                          style: EvTextStyles.monoMd.copyWith(
                                            color: isUpcoming
                                                ? EvColors.primary
                                                : EvColors.secondaryText,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          booking.stationName,
                                          style: EvTextStyles.titleMd,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${booking.dateLabel} · ${booking.timeRange} · ${booking.amountLabel ?? booking.connectorLabel}',
                                          style: EvTextStyles.bodySm,
                                        ),
                                      ],
                                    ),
                                  ),
                                  _BookingStatusBadge(status: booking.status),
                                ],
                              ),
                              if (isUpcoming) ...[
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.only(top: 10),
                                  decoration: const BoxDecoration(
                                    border: Border(
                                      top: BorderSide(
                                        color: EvColors.outlineVariant,
                                      ),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: _MiniAction(
                                          label: 'Modify',
                                          backgroundColor:
                                              EvColors.surfaceContainerLow,
                                          foregroundColor: EvColors.onSurface,
                                          onTap: () => context.push(
                                            EvRoutes.slotBooking,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: _MiniAction(
                                          label: 'Cancel',
                                          backgroundColor:
                                              EvColors.errorContainer,
                                          foregroundColor:
                                              EvColors.onErrorContainer,
                                          onTap: () {
                                            appState.cancelBooking(
                                              booking.refCode,
                                            );
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                                  const SnackBar(
                                                    content: Text(
                                                      'Booking cancelled · ₹50 refunded to wallet',
                                                    ),
                                                  ),
                                                );
                                          },
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: _MiniAction(
                                          label: 'Navigate',
                                          backgroundColor: EvColors.primary,
                                          foregroundColor: EvColors.onPrimary,
                                          onTap: () => appState.setMainTab(0),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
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

class _BookingTabButton extends StatelessWidget {
  const _BookingTabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 7),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? EvColors.surfaceContainer : Colors.transparent,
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
          child: Text(
            label,
            style: EvTextStyles.labelMd.copyWith(
              color: selected ? EvColors.primary : EvColors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _BookingStatusBadge extends StatelessWidget {
  const _BookingStatusBadge({required this.status});
  final BookingStatus status;

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case BookingStatus.upcoming:
        return const EvStatusBadge(
          label: 'Confirmed',
          backgroundColor: EvColors.successContainer,
          foregroundColor: EvColors.onSuccessContainer,
        );
      case BookingStatus.completed:
        return const EvStatusBadge(
          label: 'Completed',
          backgroundColor: EvColors.surfaceContainerLow,
          foregroundColor: EvColors.onSurfaceVariant,
        );
      case BookingStatus.cancelled:
        return const EvStatusBadge(
          label: 'Cancelled',
          backgroundColor: EvColors.errorContainer,
          foregroundColor: EvColors.onErrorContainer,
        );
    }
  }
}

class _MiniAction extends StatelessWidget {
  const _MiniAction({
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.onTap,
  });

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(EvRadii.md),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(EvRadii.md),
        ),
        child: Text(
          label,
          style: EvTextStyles.labelMd.copyWith(color: foregroundColor),
        ),
      ),
    );
  }
}
