import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../widgets/ev_components.dart';
import '../view_models/nearby_view_model.dart';
import '../../../widgets/loading_skeleton.dart';
import 'station_details_route.dart';

class NearbyStationList extends StatefulWidget {
  const NearbyStationList({
    super.key,
    required this.model,
    required this.onBack,
  });
  final NearbyViewModel model;
  final VoidCallback onBack;

  @override
  State<NearbyStationList> createState() => _NearbyStationListState();
}

class _NearbyStationListState extends State<NearbyStationList> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: Column(
      children: [
        EvHeader(
          title: 'Charging Stations',
          subtitle: 'Live results and community listings',
          onBack: widget.onBack,
          trailing: IconButton(
            tooltip: 'Refresh stations',
            onPressed: widget.model.loading ? null : widget.model.refresh,
            icon: const Icon(Icons.refresh),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value.trim()),
            decoration: InputDecoration(
              hintText: 'Search stations, operators, or areas',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                      icon: const Icon(Icons.close),
                    ),
            ),
          ),
        ),
        Expanded(
          child: AnimatedBuilder(
            animation: widget.model,
            builder: (context, _) {
              final query = _query.toLowerCase();
              final origin = widget.model.position;
              final stations =
                  [...widget.model.stations, ...widget.model.indiaStations]
                      .map((station) {
                        if (station.provider ==
                                'India charging station dataset' &&
                            origin != null) {
                          return station.withDistanceFrom(
                            origin.latitude,
                            origin.longitude,
                          );
                        }
                        return station;
                      })
                      .where((station) {
                        if (query.isEmpty) return true;
                        return '${station.name} ${station.address} ${station.operatorName}'
                            .toLowerCase()
                            .contains(query);
                      })
                      .toList()
                    ..sort((a, b) {
                      // The bundled India dataset has placeholder zero
                      // distances until a device location is available.
                      final aDistance =
                          origin == null &&
                              a.provider == 'India charging station dataset'
                          ? double.infinity
                          : a.distanceKm;
                      final bDistance =
                          origin == null &&
                              b.provider == 'India charging station dataset'
                          ? double.infinity
                          : b.distanceKm;
                      final byDistance = aDistance.compareTo(bDistance);
                      return byDistance != 0
                          ? byDistance
                          : a.name.toLowerCase().compareTo(
                              b.name.toLowerCase(),
                            );
                    });
              if (stations.isEmpty &&
                  (widget.model.loading || widget.model.loadingIndiaStations)) {
                return const LoadingSkeleton();
              }
              if (widget.model.error != null && stations.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(widget.model.error!, textAlign: TextAlign.center),
                        TextButton(
                          onPressed: widget.model.refresh,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                );
              }
              if (stations.isEmpty) {
                return const Center(
                  child: Text('No stations match this search.'),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 110),
                itemCount: stations.length,
                itemBuilder: (context, index) {
                  final station = stations[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: EvCard(
                      padding: const EdgeInsets.all(16),
                      onTap: () =>
                          Navigator.of(context)
                              .push(stationDetailsRoute(station, widget.model)),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: EvColors.primaryContainer,
                              borderRadius: BorderRadius.circular(EvRadii.md),
                            ),
                            child: const Icon(
                              Icons.ev_station,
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
                                    Expanded(
                                      child: Text(
                                        station.name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: EvTextStyles.titleMd,
                                      ),
                                    ),
                                    const Icon(
                                      Icons.chevron_right,
                                      size: 20,
                                      color: EvColors.secondaryText,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _shortAddress(station.address),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: EvTextStyles.bodySm,
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: [
                                    if (station.provider ==
                                        'India charging station dataset')
                                      const _StationTag(
                                        icon: Icons.storage_outlined,
                                        text: 'Community',
                                      ),
                                    if (origin != null)
                                      _StationTag(
                                        icon: Icons.near_me_outlined,
                                        text:
                                            '${station.distanceKm.toStringAsFixed(1)} km',
                                      ),
                                    _StationTag(
                                      icon: Icons.bolt,
                                      text: station.maxPowerKw == null
                                          ? 'Power unknown'
                                          : '${station.maxPowerKw!.round()} kW',
                                    ),
                                    if (station.connectionCount != null)
                                      _StationTag(
                                        icon: Icons.electrical_services,
                                        text:
                                            '${station.connectionCount} ports',
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    ),
  );
}

/// Return a short display address (up to 3 unique non-empty parts).
String _shortAddress(String address) {
  final seen = <String>{};
  final parts = address
      .split(',')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty && seen.add(s.toLowerCase()))
      .take(3)
      .join(', ');
  return parts.isEmpty ? address : parts;
}

class _StationTag extends StatelessWidget {
  const _StationTag({required this.icon, required this.text});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
    decoration: BoxDecoration(
      color: EvColors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(EvRadii.full),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: EvColors.primary),
        const SizedBox(width: 4),
        Text(text, style: EvTextStyles.labelSm),
      ],
    ),
  );
}
