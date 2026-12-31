import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/theme/app_theme.dart';
import '../../models/ev_models.dart';

const mapCenter = LatLng(12.9716, 77.6412);
const mapInitialZoom = 13.5;

class StationMap extends StatelessWidget {
  const StationMap({
    super.key,
    required this.controller,
    required this.stations,
    required this.selectedId,
    required this.matches,
    required this.onSelect,
    required this.onReady,
  });

  final MapController controller;
  final List<ChargingStation> stations;
  final String selectedId;
  final bool Function(ChargingStation) matches;
  final ValueChanged<ChargingStation> onSelect;
  final VoidCallback onReady;

  // Existing demo stations have canvas positions, not surveyed coordinates.
  LatLng _position(ChargingStation station) => LatLng(
    mapCenter.latitude + (0.5 - station.mapY) * 0.055,
    mapCenter.longitude + (station.mapX - 0.5) * 0.065,
  );

  @override
  Widget build(BuildContext context) => FlutterMap(
    mapController: controller,
    options: MapOptions(
      initialCenter: mapCenter,
      initialZoom: mapInitialZoom,
      onMapReady: onReady,
    ),
    children: [
      TileLayer(
        urlTemplate: const String.fromEnvironment(
          'MAP_TILE_URL',
          defaultValue: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
        ),
        userAgentPackageName: 'nexoragen.com',
      ),
      MarkerLayer(
        markers: [
          for (final station in stations)
            Marker(
              point: _position(station),
              width: 90,
              height: 36,
              child: Opacity(
                opacity: matches(station) ? 1 : 0.45,
                child: GestureDetector(
                  onTap: () => onSelect(station),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: selectedId == station.id
                          ? EvColors.primary
                          : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: EvColors.primary),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.bolt,
                          size: 16,
                          color: selectedId == station.id
                              ? Colors.white
                              : EvColors.primary,
                        ),
                        Text(
                          station.status == StationStatus.busy
                              ? 'Busy'
                              : '${station.maxPowerKw} kW',
                          style: TextStyle(
                            color: selectedId == station.id
                                ? Colors.white
                                : EvColors.onSurface,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ],
  );
}
