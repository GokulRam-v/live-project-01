import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:url_launcher/url_launcher.dart';

import 'station_map.dart';

import '../../routes.dart';
import '../../state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/ev_components.dart';

class HomeMapScreen extends StatefulWidget {
  const HomeMapScreen({super.key, this.onOpenStationList});

  final VoidCallback? onOpenStationList;

  @override
  State<HomeMapScreen> createState() => _HomeMapScreenState();
}

class _HomeMapScreenState extends State<HomeMapScreen> {
  final _mapController = MapController();
  bool _mapReady = false;

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _zoomBy(double delta, Size viewportSize) {
    if (!_mapReady) return;
    final camera = _mapController.camera;
    _mapController.move(
      camera.center,
      (camera.zoom + delta * 4).clamp(3.0, 19.0),
    );
  }

  void _resetMapView() {
    if (_mapReady) _mapController.move(mapCenter, mapInitialZoom);
  }

  @override
  Widget build(BuildContext context) {
    final appState = EvAppScope.of(context);
    final selectedStation = appState.selectedStation;
    final vehicle = appState.selectedVehicle;
    final stations = appState.allStations;
    final unreadCount = appState.unreadNotificationCount;

    return SizedBox.expand(
      child: ColoredBox(
        color: EvColors.mapCanvas,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final mapSize = Size(constraints.maxWidth, constraints.maxHeight);

            return Stack(
              children: [
                Positioned.fill(
                  child: StationMap(
                    controller: _mapController,
                    onReady: () => _mapReady = true,
                    stations: stations,
                    selectedId: selectedStation.id,
                    matches: appState.matchesQuickFilters,
                    onSelect: appState.selectStation,
                  ),
                ),
                Positioned(
                  left: 8,
                  bottom: 12,
                  child: Material(
                    color: Colors.white,
                    child: InkWell(
                      onTap: () => launchUrl(
                        Uri.parse('https://www.openstreetmap.org/copyright'),
                        mode: LaunchMode.externalApplication,
                      ),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 3,
                        ),
                        child: Text(
                          'Demo stations · © OpenStreetMap',
                          style: TextStyle(fontSize: 10),
                        ),
                      ),
                    ),
                  ),
                ),

                // Top Overlay: Search + Bell + Quick Filters
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: GestureDetector(
                                  onTap: () {
                                    if (widget.onOpenStationList != null) {
                                      widget.onOpenStationList!();
                                    } else {
                                      context.push(EvRoutes.stationList);
                                    }
                                  },
                                  child: Container(
                                    height: 44,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      color: EvColors.surfaceContainer,
                                      borderRadius: BorderRadius.circular(
                                        EvRadii.full,
                                      ),
                                      border: Border.all(
                                        color: EvColors.outlineVariant,
                                      ),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Color(0x140F172A),
                                          blurRadius: 10,
                                          offset: Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.search,
                                          size: 20,
                                          color: EvColors.onSurfaceVariant,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            'Search chargers, area...',
                                            overflow: TextOverflow.ellipsis,
                                            style: EvTextStyles.bodyMd.copyWith(
                                              color: EvColors.secondaryText,
                                            ),
                                          ),
                                        ),
                                        GestureDetector(
                                          onTap: () => context.push(
                                            EvRoutes.voiceAssistant,
                                          ),
                                          child: Container(
                                            width: 30,
                                            height: 30,
                                            decoration: const BoxDecoration(
                                              color: EvColors.primaryContainer,
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.mic,
                                              size: 16,
                                              color: EvColors.primary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () =>
                                    context.push(EvRoutes.notifications),
                                child: Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: EvColors.surfaceContainer,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: EvColors.outlineVariant,
                                    ),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(0x140F172A),
                                        blurRadius: 10,
                                        offset: Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      const Icon(
                                        Icons.notifications_none,
                                        size: 21,
                                        color: EvColors.onSurface,
                                      ),
                                      if (unreadCount > 0)
                                        Positioned(
                                          top: 9,
                                          right: 10,
                                          child: Container(
                                            width: 9,
                                            height: 9,
                                            decoration: BoxDecoration(
                                              color: EvColors.error,
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color:
                                                    EvColors.surfaceContainer,
                                                width: 1.5,
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                _QuickChip(
                                  icon: Icons.check_circle_outline,
                                  label: 'Available',
                                  selected: appState.quickFilters.contains(
                                    'Available',
                                  ),
                                  onTap: () =>
                                      appState.toggleQuickFilter('Available'),
                                ),
                                const SizedBox(width: 8),
                                _QuickChip(
                                  icon: Icons.bolt,
                                  label: 'Max Power',
                                  selected: appState.quickFilters.contains(
                                    'Max Power',
                                  ),
                                  onTap: () =>
                                      appState.toggleQuickFilter('Max Power'),
                                ),
                                const SizedBox(width: 8),
                                _QuickChip(
                                  icon: Icons.verified_outlined,
                                  label: 'Highly Reliable',
                                  selected: appState.quickFilters.contains(
                                    'Highly Reliable',
                                  ),
                                  onTap: () => appState.toggleQuickFilter(
                                    'Highly Reliable',
                                  ),
                                ),
                                const SizedBox(width: 8),
                                _QuickChip(
                                  icon: Icons.view_list_outlined,
                                  label: 'List View',
                                  selected: false,
                                  onTap: () {
                                    if (widget.onOpenStationList != null) {
                                      widget.onOpenStationList!();
                                    } else {
                                      context.push(EvRoutes.stationList);
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Right-Side Stacked Zoom & Re-Center Controls
                Positioned(
                  right: 16,
                  bottom: 212,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: EvColors.surfaceContainer,
                          borderRadius: BorderRadius.circular(EvRadii.lg),
                          border: Border.all(color: EvColors.outlineVariant),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x180F172A),
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _MapZoomButton(
                              icon: Icons.add,
                              semanticLabel: 'Zoom in map',
                              onTap: () => _zoomBy(0.25, mapSize),
                            ),
                            Container(
                              width: 24,
                              height: 1,
                              color: EvColors.outlineVariant,
                            ),
                            _MapZoomButton(
                              icon: Icons.remove,
                              semanticLabel: 'Zoom out map',
                              onTap: () => _zoomBy(-0.25, mapSize),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      EvCircleIconButton(
                        icon: Icons.center_focus_strong,
                        semanticLabel: 'Re-center map',
                        backgroundColor: EvColors.surfaceContainer,
                        borderColor: EvColors.outlineVariant,
                        onTap: _resetMapView,
                      ),
                    ],
                  ),
                ),

                // Selected Vehicle Pill & Station Bottom Card
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 96,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: () => context.push(EvRoutes.vehicleSetup),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: EvColors.surfaceContainer,
                            borderRadius: BorderRadius.circular(EvRadii.full),
                            border: Border.all(color: EvColors.outlineVariant),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x140F172A),
                                blurRadius: 8,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                vehicle.category.icon,
                                size: 15,
                                color: EvColors.primary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${vehicle.model} · ${vehicle.currentSoc}% SoC',
                                style: EvTextStyles.labelSm.copyWith(
                                  color: EvColors.onSurface,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.keyboard_arrow_down,
                                size: 15,
                                color: EvColors.secondaryText,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      EvCard(
                        padding: const EdgeInsets.all(14),
                        onTap: () => context.push(EvRoutes.stationDetails),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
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
                                        selectedStation.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: EvTextStyles.titleMd,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${selectedStation.distanceKm} km · ${selectedStation.availableConnectors}/${selectedStation.totalConnectors} free · ₹${selectedStation.tariffPerKwh}/kWh',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: EvTextStyles.bodySm,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                EvStatusBadge.station(selectedStation.status),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: EvSecondaryButton(
                                    label: 'Book a Slot',
                                    icon: Icons.calendar_today_outlined,
                                    onPressed: () => context.push(
                                      selectedStation.supportsSlotBooking
                                          ? EvRoutes.slotBooking
                                          : EvRoutes.slotBookingUnavailable,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: EvPrimaryButton(
                                    label: 'View Details',
                                    icon: Icons.bolt,
                                    onPressed: () =>
                                        context.push(EvRoutes.stationDetails),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _MapZoomButton extends StatelessWidget {
  const _MapZoomButton({
    required this.icon,
    required this.semanticLabel,
    required this.onTap,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(EvRadii.md),
        child: SizedBox(
          width: 36,
          height: 34,
          child: Icon(icon, size: 18, color: EvColors.onSurface),
        ),
      ),
    );
  }
}

class _QuickChip extends StatelessWidget {
  const _QuickChip({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? EvColors.primary : EvColors.surfaceContainer,
          borderRadius: BorderRadius.circular(EvRadii.full),
          border: Border.all(
            color: selected ? EvColors.primary : EvColors.outlineVariant,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0D0F172A),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: selected ? EvColors.onPrimary : EvColors.primary,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: EvTextStyles.labelMd.copyWith(
                color: selected ? EvColors.onPrimary : EvColors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
