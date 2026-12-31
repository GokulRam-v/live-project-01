import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../widgets/ev_components.dart';
import '../models/charging_station.dart';

class MapSearchBar extends StatelessWidget {
  const MapSearchBar({
    super.key,
    required this.label,
    required this.hasSelection,
    required this.onSearch,
    required this.onClear,
  });

  final String label;
  final bool hasSelection;
  final VoidCallback onSearch;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => Material(
    color: EvColors.surfaceContainer,
    borderRadius: BorderRadius.circular(EvRadii.full),
    elevation: 3,
    shadowColor: Colors.black.withValues(alpha: 0.10),
    child: InkWell(
      onTap: onSearch,
      borderRadius: BorderRadius.circular(EvRadii.full),
      child: AnimatedContainer(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        constraints: const BoxConstraints(minHeight: 54),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(EvRadii.full),
          border: Border.all(color: EvColors.outlineVariant),
        ),
        child: Row(
          children: [
            const Icon(Icons.search, color: EvColors.onSurfaceVariant),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: EvTextStyles.bodyMd.copyWith(
                  color: hasSelection
                      ? EvColors.onSurface
                      : EvColors.secondaryText,
                ),
              ),
            ),
            if (hasSelection)
              IconButton(
                tooltip: 'Clear search',
                visualDensity: VisualDensity.compact,
                onPressed: onClear,
                icon: const Icon(Icons.close, size: 19),
              )
            else
              Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  color: EvColors.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_forward,
                  color: EvColors.primary,
                  size: 19,
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class MapFilterBar extends StatelessWidget {
  const MapFilterBar({
    super.key,
    required this.selected,
    required this.onToggle,
  });

  final Set<String> selected;
  final ValueChanged<String> onToggle;

  static const filters = <(String, IconData)>[
    ('Available', Icons.check_circle_outline),
    ('Fast Charging', Icons.bolt),
    ('CCS2', Icons.electrical_services),
    ('Recently Verified', Icons.verified_outlined),
    ('Saved', Icons.bookmark_border),
  ];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: [
        for (final (label, icon) in filters) ...[
          FilterChip(
            selected: selected.contains(label),
            showCheckmark: false,
            avatar: Icon(
              icon,
              size: 16,
              color: selected.contains(label)
                  ? EvColors.onPrimary
                  : EvColors.primary,
            ),
            label: Text(label),
            labelStyle: EvTextStyles.labelMd.copyWith(
              color: selected.contains(label)
                  ? EvColors.onPrimary
                  : EvColors.onSurface,
            ),
            backgroundColor: EvColors.surfaceContainer,
            selectedColor: EvColors.primary,
            side: BorderSide(
              color: selected.contains(label)
                  ? EvColors.primary
                  : EvColors.outlineVariant,
            ),
            onSelected: (_) => onToggle(label),
          ),
          const SizedBox(width: 8),
        ],
      ],
    ),
  );
}

class MapFloatingControls extends StatelessWidget {
  const MapFloatingControls({
    super.key,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onLocate,
    required this.onLayers,
  });

  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onLocate;
  final VoidCallback onLayers;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Material(
        color: EvColors.surfaceContainer,
        borderRadius: BorderRadius.circular(EvRadii.lg),
        elevation: 3,
        shadowColor: Colors.black.withValues(alpha: 0.12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _FloatingButton(
              icon: Icons.add,
              tooltip: 'Zoom in',
              onTap: onZoomIn,
            ),
            const Divider(height: 1, indent: 10, endIndent: 10),
            _FloatingButton(
              icon: Icons.remove,
              tooltip: 'Zoom out',
              onTap: onZoomOut,
            ),
          ],
        ),
      ),
      const SizedBox(height: 8),
      _FloatingButton(
        icon: Icons.my_location,
        tooltip: 'Current location',
        onTap: onLocate,
      ),
      const SizedBox(height: 8),
      _FloatingButton(
        icon: Icons.layers_outlined,
        tooltip: 'Map layers',
        onTap: onLayers,
      ),
    ],
  );
}

class _FloatingButton extends StatelessWidget {
  const _FloatingButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: EvColors.surfaceContainer,
    shape: const CircleBorder(),
    elevation: 3,
    shadowColor: Colors.black.withValues(alpha: 0.12),
    child: IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      icon: Icon(icon, color: EvColors.onSurfaceVariant, size: 21),
      constraints: const BoxConstraints.tightFor(width: 46, height: 46),
    ),
  );
}

class StationDraggableSheet extends StatelessWidget {
  const StationDraggableSheet({
    super.key,
    required this.station,
    required this.vehicleLabel,
    required this.vehicleIcon,
    required this.onVehicleTap,
    required this.onViewDetails,
    required this.onDirections,
    required this.onExtentChanged,
  });

  final ChargingStation station;
  final String vehicleLabel;
  final IconData vehicleIcon;
  final VoidCallback onVehicleTap;
  final VoidCallback onViewDetails;
  final VoidCallback onDirections;
  final ValueChanged<double> onExtentChanged;

  static String availabilityLabel(ChargingStation station) {
    final status = station.status?.toLowerCase() ?? '';
    if (status.contains('busy') || status.contains('occupied')) return 'Busy';
    if (station.operational == true) return 'Available';
    if (station.operational == false) return 'Offline';
    return 'Status unknown';
  }

  static Color availabilityColor(ChargingStation station) {
    switch (availabilityLabel(station)) {
      case 'Available':
        return EvColors.success;
      case 'Busy':
        return EvColors.warning;
      case 'Offline':
        return EvColors.error;
      default:
        return EvColors.secondaryText;
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) => NotificationListener<DraggableScrollableNotification>(
    onNotification: (notification) {
      onExtentChanged(notification.extent);
      return false;
    },
    child: DraggableScrollableSheet(
      initialChildSize: 0.34,
      minChildSize: 0.15,
      maxChildSize: 0.64,
      snap: true,
      snapSizes: const [0.15, 0.34, 0.64],
      builder: (context, scrollController) => Material(
        color: EvColors.surfaceContainer,
        elevation: 12,
        shadowColor: Colors.black.withValues(alpha: 0.18),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(EvRadii.xl),
        ),
        clipBehavior: Clip.antiAlias,
        child: ListView(
          controller: scrollController,
          padding: EdgeInsets.fromLTRB(
            16,
            8,
            16,
            MediaQuery.paddingOf(context).bottom + 14,
          ),
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: EvColors.outline,
                  borderRadius: BorderRadius.circular(EvRadii.full),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: ActionChip(
                avatar: Icon(vehicleIcon, size: 16, color: EvColors.primary),
                label: Text(vehicleLabel, style: EvTextStyles.labelSm),
                onPressed: onVehicleTap,
                backgroundColor: EvColors.primaryContainer,
                side: BorderSide.none,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Hero(
                  tag: 'station-photo-${station.id}',
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(EvRadii.md),
                    child: SizedBox(
                      width: 68,
                      height: 68,
                      child: station.imageUrl == null
                          ? _stationPlaceholder()
                          : Image.network(
                              station.imageUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => _stationPlaceholder(),
                            ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        station.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: EvTextStyles.titleMd,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${station.distanceKm.toStringAsFixed(1)} km · ${station.operatorName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: EvTextStyles.bodySm,
                      ),
                      const SizedBox(height: 7),
                      _AvailabilityBadge(
                        label: availabilityLabel(station),
                        color: availabilityColor(station),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _StationFact(
                  icon: Icons.bolt,
                  label: station.maxPowerKw == null
                      ? 'Power unknown'
                      : '${station.maxPowerKw!.round()} kW',
                ),
                _StationFact(
                  icon: Icons.electrical_services,
                  label: station.connectionCount == null
                      ? 'Ports unknown'
                      : '${station.connectionCount} ports',
                ),
                _StationFact(
                  icon: Icons.payments_outlined,
                  label: station.rupeesPerKwh == null
                      ? 'Price not reported'
                      : '₹${station.rupeesPerKwh!.toStringAsFixed(0)}/kWh',
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: EvSecondaryButton(
                    label: 'Directions',
                    icon: Icons.directions_outlined,
                    onPressed: onDirections,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: EvPrimaryButton(
                    label: 'View Details',
                    icon: Icons.arrow_forward,
                    onPressed: onViewDetails,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              station.address,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: EvTextStyles.bodySm,
            ),
            if (station.connectorTypes.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                station.connectorTypes.join(' · '),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: EvTextStyles.labelSm.copyWith(
                  color: EvColors.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );

  Widget _stationPlaceholder() => ColoredBox(
    color: EvColors.primaryContainer,
    child: const Icon(Icons.ev_station, color: EvColors.primary, size: 28),
  );
}

class _AvailabilityBadge extends StatelessWidget {
  const _AvailabilityBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(EvRadii.full),
    ),
    child: Text(label, style: EvTextStyles.labelSm.copyWith(color: color)),
  );
}

class _StationFact extends StatelessWidget {
  const _StationFact({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
    decoration: BoxDecoration(
      color: EvColors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(EvRadii.full),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: EvColors.primary),
        const SizedBox(width: 5),
        Text(label, style: EvTextStyles.labelSm),
      ],
    ),
  );
}
