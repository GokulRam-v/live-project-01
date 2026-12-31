import 'package:material_ui/material_ui.dart';

import '../../routes.dart';
import '../../models/ev_models.dart';
import '../../state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/ev_components.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final Set<String> _expandedIds = {};
  String _selectedFilter = 'All';

  static const _filters = ['All', 'Charging'];

  bool _matchesFilter(AppNotification n) {
    switch (_selectedFilter) {
      case 'Charging':
        return n.category == NotificationCategory.charging;
      default:
        return true;
    }
  }

  IconData _categoryIcon(NotificationCategory category) {
    switch (category) {
      case NotificationCategory.charging:
        return Icons.bolt;
      case NotificationCategory.bookings:
        return Icons.event_available;
      case NotificationCategory.offers:
        return Icons.workspace_premium;
    }
  }

  void _openAction(BuildContext context, AppNotification n) {
    switch (n.actionTarget) {
      case 'receipt':
        context.push(EvRoutes.chargingCompleted);
      case 'station':
        context.push(EvRoutes.stationDetails);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = EvAppScope.of(context);
    final unread = appState.unreadNotificationCount;

    final visible = appState.notifications.where(_matchesFilter).toList();

    final todayItems = visible.where((n) => n.isToday).toList();
    final earlierItems = visible.where((n) => !n.isToday).toList();

    return Scaffold(
      backgroundColor: EvColors.surface,
      body: EvMobileFrame(
        child: Column(
          children: [
            EvHeader(
              title: 'Notifications',
              onBack: () => Navigator.of(context).pop(),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (unread > 0) ...[
                    EvStatusBadge(
                      label: '$unread unread',
                      backgroundColor: EvColors.primaryContainer,
                      foregroundColor: EvColors.onPrimaryContainer,
                    ),
                    const SizedBox(width: 6),
                  ],
                  TextButton(
                    onPressed: unread > 0
                        ? appState.markAllNotificationsRead
                        : null,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      'Mark all read',
                      style: EvTextStyles.labelMd.copyWith(
                        color: unread > 0
                            ? EvColors.primary
                            : EvColors.secondaryText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(
                children: [
                  for (final filter in _filters) ...[
                    if (filter != _filters.first) const SizedBox(width: 8),
                    ChoiceChip(
                      label: Text(filter),
                      selected: _selectedFilter == filter,
                      onSelected: (_) =>
                          setState(() => _selectedFilter = filter),
                    ),
                  ],
                ],
              ),
            ),
            Expanded(
              child: visible.isEmpty
                  ? Center(
                      child: Text(
                        'No notifications yet',
                        style: EvTextStyles.bodyMd.copyWith(
                          color: EvColors.secondaryText,
                        ),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        if (todayItems.isNotEmpty) ...[
                          Text(
                            'Today',
                            style: EvTextStyles.labelMd.copyWith(
                              color: EvColors.secondaryText,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ...todayItems.map((n) => _buildCard(appState, n)),
                        ],
                        if (earlierItems.isNotEmpty) ...[
                          if (todayItems.isNotEmpty) const SizedBox(height: 8),
                          Text(
                            'Earlier',
                            style: EvTextStyles.labelMd.copyWith(
                              color: EvColors.secondaryText,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ...earlierItems.map((n) => _buildCard(appState, n)),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(EvAppState appState, AppNotification n) {
    final isExpanded = _expandedIds.contains(n.id);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: EvCard(
        padding: const EdgeInsets.all(14),
        backgroundColor: n.unread
            ? EvColors.surfaceContainer
            : EvColors.surfaceContainerLow,
        borderColor: n.unread
            ? EvColors.primary.withValues(alpha: 0.35)
            : EvColors.outlineVariant,
        onTap: () {
          appState.markNotificationRead(n.id);

          setState(() {
            if (isExpanded) {
              _expandedIds.remove(n.id);
            } else {
              _expandedIds.add(n.id);
            }
          });
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: n.unread
                        ? EvColors.primaryContainer
                        : EvColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(EvRadii.md),
                  ),
                  child: Icon(
                    _categoryIcon(n.category),
                    size: 19,
                    color: EvColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (n.unread) ...[
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: EvColors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                          ],
                          Expanded(
                            child: Text(
                              n.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: EvTextStyles.titleMd,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(n.timeAgo, style: EvTextStyles.bodySm),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        n.summary,
                        style: EvTextStyles.bodyMd.copyWith(
                          color: EvColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (isExpanded) ...[
              const Divider(height: 20, color: EvColors.outlineVariant),
              Text(
                n.detail,
                style: EvTextStyles.bodySm.copyWith(
                  color: EvColors.onSurfaceVariant,
                ),
              ),

              if (n.actionTarget == 'receipt' || n.actionTarget == 'station')
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () => _openAction(context, n),
                    icon: const Icon(Icons.arrow_forward, size: 16),
                    label: Text(
                      n.actionTarget == 'receipt'
                          ? 'View receipt'
                          : 'View station',
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
