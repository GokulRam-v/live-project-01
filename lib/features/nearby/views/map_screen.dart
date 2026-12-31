import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geocoding/geocoding.dart' as geocoding;
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_theme.dart';
import '../../../routes.dart';
import '../../../state/app_state.dart';
import '../../../widgets/ev_components.dart';
import '../models/charging_station.dart';
import '../services/directions_service.dart';
import '../view_models/nearby_view_model.dart';
import 'marker_builder.dart';
import 'map_home_widgets.dart';
import 'station_details_route.dart';
import 'station_search_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key, required this.model, required this.onOpenList});
  static const ocmKey = String.fromEnvironment(
    'OPEN_CHARGE_MAP_API_KEY',
    defaultValue: '63b19080-90b5-437f-8afd-5a2282ecdb88',
  );
  final NearbyViewModel model;
  final VoidCallback onOpenList;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final _controller = MapController();
  bool _mapReady = false;
  double _markerZoom = 13;
  Timer? _mapMoveDebounce;
  int? _selectedId;
  LatLng? _manualCenter;
  String _query = '';
  String _searchLabel = '';
  final _recentSearches = <String>[];
  final _filters = <String>{};
  bool _showStationLayer = true;
  bool _showIndiaDatasetLayer = true;
  bool _showLocationLayer = true;
  double _sheetExtent = 0.34;
  List<ChargingStation> _visibleIndiaStations = const [];

  LatLng? get _origin {
    final position = widget.model.position;
    if (position != null) return LatLng(position.latitude, position.longitude);
    return _manualCenter;
  }

  int _knownIndiaStationCount = -1;

  @override
  void initState() {
    super.initState();
    widget.model.addListener(_nearbyChanged);
    if (MapScreen.ocmKey.isNotEmpty) widget.model.refresh();
  }

  void _nearbyChanged() {
    final count = widget.model.indiaStations.length;
    if (count == _knownIndiaStationCount) return;
    _knownIndiaStationCount = count;
    if (_mapReady) _updateIndiaStations(_controller.camera);
  }

  void _updateIndiaStations(MapCamera camera) {
    if (widget.model.indiaStations.isEmpty) return;
    final bounds = camera.visibleBounds;
    final visible = widget.model.indiaStations.where((station) {
      final withinLongitude = bounds.west <= bounds.east
          ? station.longitude >= bounds.west && station.longitude <= bounds.east
          : station.longitude >= bounds.west ||
                station.longitude <= bounds.east;
      return station.latitude >= bounds.south &&
          station.latitude <= bounds.north &&
          withinLongitude;
    });
    final next = List<ChargingStation>.unmodifiable(visible);
    var changed = next.length != _visibleIndiaStations.length;
    if (!changed) {
      for (var index = 0; index < next.length; index++) {
        if (next[index].id != _visibleIndiaStations[index].id) {
          changed = true;
          break;
        }
      }
    }
    _visibleIndiaStations = next;
    if (changed && mounted) setState(() {});
  }

  Future<void> _refresh() async {
    await widget.model.refresh();
    if (!mounted) return;
    _recenter();
  }

  void _recenter() {
    final position = widget.model.position;
    if (_mapReady && position != null) {
      setState(() => _manualCenter = null);
      _controller.move(LatLng(position.latitude, position.longitude), 13);
    } else if (position == null) {
      unawaited(_refresh());
    }
  }

  void _loadVisibleStations(MapCamera camera) {
    _updateIndiaStations(camera);
    _mapMoveDebounce?.cancel();
    _mapMoveDebounce = Timer(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      final bounds = camera.visibleBounds;
      widget.model.loadBounds(
        north: math.min(90, bounds.north),
        south: math.max(-90, bounds.south),
        west: bounds.west,
        east: bounds.east,
        originLat: camera.center.latitude,
        originLng: camera.center.longitude,
      );
    });
  }

  void _zoom(double delta) {
    if (!_mapReady) return;
    final camera = _controller.camera;
    _controller.move(camera.center, (camera.zoom + delta).clamp(3.0, 19.0));
  }

  List<ChargingStation> _nearestIndiaStations(
    double latitude,
    double longitude,
  ) {
    const limit = 8;
    final longitudeScale = math.cos(latitude * math.pi / 180);
    final nearest = <(double, ChargingStation)>[];
    for (final station in widget.model.indiaStations) {
      final dLat = station.latitude - latitude;
      final dLng = (station.longitude - longitude) * longitudeScale;
      final score = dLat * dLat + dLng * dLng;
      var insertAt = 0;
      while (insertAt < nearest.length && nearest[insertAt].$1 <= score) {
        insertAt++;
      }
      if (insertAt >= limit) continue;
      nearest.insert(insertAt, (score, station));
      if (nearest.length > limit) nearest.removeLast();
    }
    return [
      for (final (_, station) in nearest)
        station.withDistanceFrom(latitude, longitude),
    ];
  }

  Future<void> _search() async {
    final selection = await Navigator.of(context).push<StationSearchSelection>(
      MaterialPageRoute(
        builder: (_) {
          final origin = _origin;
          final localStations = origin == null
              ? widget.model.indiaStations
              : _nearestIndiaStations(origin.latitude, origin.longitude);
          return StationSearchScreen(
            stations: [
              ...widget.model.stations,
              ...localStations,
              ...widget.model.indiaStations,
            ],
            initialQuery: _query.isEmpty ? _searchLabel : _query,
            recentSearches: _recentSearches,
          );
        },
      ),
    );
    if (!mounted || selection == null) return;

    final station = selection.station;
    if (station != null) {
      final origin = _origin;
      final selectedStation =
          station.provider == 'India charging station dataset' && origin != null
          ? station.withDistanceFrom(origin.latitude, origin.longitude)
          : station;
      _rememberSearch(selectedStation.name);
      setState(() {
        _query = '';
        _searchLabel = selectedStation.name;
        _selectedId = selectedStation.id;
      });
      if (_mapReady) {
        _controller.move(
          LatLng(selectedStation.latitude, selectedStation.longitude),
          15,
        );
      }
      _showDetails(selectedStation);
      return;
    }

    final location = selection.location;
    if (location == null) {
      setState(() {
        _query = '';
        _searchLabel = '';
        _filters.clear();
        _selectedId = null;
      });
      _recenter();
      return;
    }

    try {
      final places = await geocoding.Geocoding().locationFromAddress(location);
      if (!mounted) return;
      if (places.isEmpty) throw StateError('Place not found');
      _rememberSearch(location);
      setState(() {
        _query = '';
        _searchLabel = location;
        _filters.clear();
        _selectedId = null;
        _manualCenter = LatLng(places.first.latitude, places.first.longitude);
      });
      if (_mapReady) {
        _controller.move(_manualCenter!, 13);
        _loadVisibleStations(_controller.camera);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Location not found. Try a city or full address.'),
          ),
        );
      }
    }
  }

  void _rememberSearch(String value) {
    final term = value.trim();
    if (term.isEmpty) return;
    _recentSearches.removeWhere((entry) => entry == term);
    _recentSearches.insert(0, term);
    if (_recentSearches.length > 6) _recentSearches.removeLast();
  }

  bool _matches(ChargingStation station) {
    final q = _query.toLowerCase();
    if (_filters.contains('Saved') && !widget.model.isSaved(station.id)) {
      return false;
    }
    if (q.isNotEmpty &&
        !'${station.name} ${station.address} ${station.operatorName}'
            .toLowerCase()
            .contains(q)) {
      return false;
    }
    if (_filters.contains('Available') && station.operational != true) {
      return false;
    }
    if (_filters.contains('Fast Charging') && (station.maxPowerKw ?? 0) < 50) {
      return false;
    }
    if (_filters.contains('CCS2') &&
        !station.connectorTypes.any((type) {
          final normalized = type.toLowerCase().replaceAll(
            RegExp(r'[^a-z0-9]'),
            '',
          );
          return normalized.contains('ccs2') ||
              normalized.contains('ccscombo2') ||
              (normalized.contains('ccs') &&
                  (normalized.contains('combo2') ||
                      normalized.contains('type2')));
        })) {
      return false;
    }
    if (_filters.contains('Recently Verified') &&
        (station.lastVerified == null ||
            DateTime.now().difference(station.lastVerified!).inDays > 30)) {
      return false;
    }
    return true;
  }

  void _toggleFilter(String filter) {
    setState(() {
      if (!_filters.remove(filter)) _filters.add(filter);
    });
  }

  void _showDetails(ChargingStation station) {
    Navigator.of(context).push(stationDetailsRoute(station, widget.model));
  }

  Future<void> _directions(ChargingStation station) =>
      openGoogleDirections(context, station);

  void _showCluster(List<ChargingStation> stations) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: ListView.builder(
          itemCount: stations.length,
          itemBuilder: (_, index) {
            final station = stations[index];
            return ListTile(
              leading: const Icon(Icons.ev_station),
              title: Text(station.name),
              subtitle: Text(station.address),
              onTap: () {
                Navigator.of(sheetContext).pop();
                if (!mounted) return;
                setState(() => _selectedId = station.id);
                _controller.move(
                  LatLng(station.latitude, station.longitude),
                  _controller.camera.zoom,
                );
              },
            );
          },
        ),
      ),
    );
  }

  void _showLegend() {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Map pin colors', style: EvTextStyles.titleMd),
              for (final entry in const {
                'Reported operational': Color(0xff087746),
                'Reported busy': Color(0xffb66a09),
                'Reported non-operational': Color(0xffc13c35),
                'Status not provided': Color(0xff69747f),
                'Selected station': Color(0xff7044ce),
                'Your location': Colors.blue,
              }.entries)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.circle, color: entry.value),
                  title: Text(entry.key),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLayers() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Map layers', style: EvTextStyles.headlineSm),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('Community station records'),
                subtitle: Text(
                  widget.model.indiaStations.isEmpty
                      ? 'Loading station locations'
                      : '${widget.model.indiaStations.length} locations available',
                ),
                value: _showIndiaDatasetLayer,
                onChanged: (value) => setState(() {
                  _showIndiaDatasetLayer = value;
                  Navigator.of(sheetContext).pop();
                }),
              ),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('Charging stations'),
                subtitle: const Text('Show charging pins on the map'),
                value: _showStationLayer,
                onChanged: (value) => setState(() {
                  _showStationLayer = value;
                  Navigator.of(sheetContext).pop();
                }),
              ),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('My location'),
                subtitle: const Text('Show the blue location marker'),
                value: _showLocationLayer,
                onChanged: (value) => setState(() {
                  _showLocationLayer = value;
                  Navigator.of(sheetContext).pop();
                }),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.palette_outlined),
                title: const Text('Pin color guide'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _showLegend();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _mapMoveDebounce?.cancel();
    widget.model.removeListener(_nearbyChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = EvAppScope.of(context);
    final vehicle = app.selectedVehicle;
    // The shell reserves the bottom navigation bar outside this body. Anchor
    // the station sheet directly to the body edge so it meets the nav cleanly.
    const bottomNavClearance = 0.0;
    return AnimatedBuilder(
      animation: widget.model,
      builder: (context, _) {
        final position = widget.model.position;
        final combinedStations = <int, ChargingStation>{
          for (final station in widget.model.stations) station.id: station,
          if (_showIndiaDatasetLayer)
            for (final station in _visibleIndiaStations) station.id: station,
        }.values;
        final stations = combinedStations
            .where(_matches)
            .toList(growable: false);
        final selectedCandidate = !_showStationLayer
            ? null
            : stations.where((s) => s.id == _selectedId).firstOrNull ??
                  stations.firstOrNull;
        final selectedOrigin = _origin;
        final selected =
            selectedCandidate != null &&
                selectedCandidate.provider ==
                    'India charging station dataset' &&
                selectedOrigin != null
            ? selectedCandidate.withDistanceFrom(
                selectedOrigin.latitude,
                selectedOrigin.longitude,
              )
            : selectedCandidate;
        final center = position == null
            ? _manualCenter
            : LatLng(position.latitude, position.longitude);
        return ColoredBox(
          color: EvColors.mapCanvas,
          child: Stack(
            children: [
              if (center != null)
                Positioned.fill(
                  child: FlutterMap(
                    mapController: _controller,
                    options: MapOptions(
                      initialCenter: center,
                      initialZoom: 13,
                      minZoom: 3,
                      maxZoom: 19,
                      onMapReady: () {
                        _mapReady = true;
                        _loadVisibleStations(_controller.camera);
                        setState(() {});
                      },
                      onPositionChanged: (camera, _) {
                        if (!_mapReady) return;
                        final zoom = camera.zoom.floorToDouble();
                        if (zoom != _markerZoom && mounted) {
                          setState(() => _markerZoom = zoom);
                        }
                        _loadVisibleStations(camera);
                      },
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: const String.fromEnvironment(
                          'MAP_TILE_URL',
                          defaultValue:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        ),
                        userAgentPackageName: 'nexoragen.com',
                        keepBuffer: 1,
                      ),
                      MarkerLayer(
                        markers: [
                          if (_showStationLayer)
                            ...const StationMarkerBuilder().build(
                              stations,
                              _selectedId?.toString(),
                              (station) {
                                final origin = _origin;
                                _showDetails(
                                  station.provider ==
                                              'India charging station dataset' &&
                                          origin != null
                                      ? station.withDistanceFrom(
                                          origin.latitude,
                                          origin.longitude,
                                        )
                                      : station,
                                );
                              },
                              zoom: _markerZoom,
                              onClusterTap: (center, group) {
                                if (!_mapReady) return;
                                final camera = _controller.camera;
                                if (camera.zoom >= 18) {
                                  _showCluster(group);
                                  return;
                                }
                                _controller.move(
                                  center,
                                  math.min(19, camera.zoom + 2),
                                );
                              },
                            ),
                          if (_showLocationLayer && position != null)
                            Marker(
                              point: LatLng(
                                position.latitude,
                                position.longitude,
                              ),
                              width: 20,
                              height: 20,
                              child: const DecoratedBox(
                                decoration: BoxDecoration(
                                  color: Colors.blue,
                                  shape: BoxShape.circle,
                                  border: Border.fromBorderSide(
                                    BorderSide(color: Colors.white, width: 3),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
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
                        MapSearchBar(
                          label: _query.isNotEmpty
                              ? _query
                              : _searchLabel.isNotEmpty
                              ? _searchLabel
                              : 'Search chargers, areas, or cities',
                          hasSelection:
                              _query.isNotEmpty || _searchLabel.isNotEmpty,
                          onSearch: _search,
                          onClear: () => setState(() {
                            _query = '';
                            _searchLabel = '';
                            _filters.clear();
                          }),
                        ),
                        const SizedBox(height: 10),
                        MapFilterBar(
                          selected: _filters,
                          onToggle: _toggleFilter,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (widget.model.loading)
                const Positioned(
                  left: 16,
                  right: 16,
                  top: 112,
                  child: LinearProgressIndicator(),
                ),
              if ((position == null && _manualCenter == null) ||
                  (widget.model.error != null &&
                      widget.model.indiaStations.isEmpty))
                Positioned.fill(
                  top: 124,
                  bottom: bottomNavClearance + 8,
                  child: SafeArea(
                    top: false,
                    bottom: false,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: AnimatedSwitcher(
                            duration: MediaQuery.disableAnimationsOf(context)
                                ? Duration.zero
                                : const Duration(milliseconds: 220),
                            switchInCurve: Curves.easeOutCubic,
                            transitionBuilder: (child, animation) =>
                                FadeTransition(
                                  opacity: animation,
                                  child: ScaleTransition(
                                    scale: Tween<double>(
                                      begin: 0.96,
                                      end: 1,
                                    ).animate(animation),
                                    child: child,
                                  ),
                                ),
                            child: EvCard(
                              key: ValueKey(
                                widget.model.loading
                                    ? 'loading'
                                    : widget.model.error ?? 'location',
                              ),
                              radius: EvRadii.xl,
                              padding: const EdgeInsets.all(22),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 54,
                                    height: 54,
                                    decoration: BoxDecoration(
                                      color: EvColors.primaryContainer,
                                      borderRadius: BorderRadius.circular(
                                        EvRadii.lg,
                                      ),
                                    ),
                                    child: Icon(
                                      widget.model.loading
                                          ? Icons.my_location
                                          : Icons.location_off_outlined,
                                      color: EvColors.primary,
                                      size: 26,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    widget.model.loading
                                        ? 'Finding your location'
                                        : MapScreen.ocmKey.isEmpty
                                        ? 'Map setup needed'
                                        : position == null
                                        ? 'Turn on location'
                                        : 'Could not refresh stations',
                                    textAlign: TextAlign.center,
                                    style: EvTextStyles.headlineSm,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    MapScreen.ocmKey.isEmpty
                                        ? 'Configure the Open Charge Map key to load live stations.'
                                        : widget.model.error ?? 'Enable location services to find chargers near you, or search for a place.',
                                    textAlign: TextAlign.center,
                                    style: EvTextStyles.bodySm.copyWith(
                                      color: EvColors.onSurfaceVariant,
                                    ),
                                  ),
                                  if (!widget.model.loading) ...[
                                    const SizedBox(height: 16),
                                    EvPrimaryButton(
                                      label: position == null
                                          ? 'Turn on location'
                                          : 'Try again',
                                      icon: position == null
                                          ? Icons.location_on_outlined
                                          : Icons.refresh,
                                      onPressed: position == null
                                          ? widget.model.location.openSettings
                                          : _refresh,
                                    ),
                                    if (position == null)
                                      TextButton(
                                        onPressed: _search,
                                        child: const Text(
                                          'Search for a place instead',
                                        ),
                                      ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              if (center != null)
                Positioned(
                  right: 12,
                  bottom:
                      bottomNavClearance +
                      (MediaQuery.sizeOf(context).height - bottomNavClearance) *
                          (selected == null ? 0.15 : _sheetExtent) +
                      12,
                  child: IgnorePointer(
                    ignoring: _sheetExtent > 0.52 && selected != null,
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 160),
                      opacity: _sheetExtent > 0.52 && selected != null ? 0 : 1,
                      child: MapFloatingControls(
                        onZoomIn: () => _zoom(1),
                        onZoomOut: () => _zoom(-1),
                        onLocate: _recenter,
                        onLayers: _showLayers,
                      ),
                    ),
                  ),
                ),
              if (selected != null)
                Positioned.fill(
                  bottom: bottomNavClearance,
                  child: AnimatedSwitcher(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 240),
                    switchInCurve: Curves.easeOutCubic,
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.08),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    ),
                    child: StationDraggableSheet(
                      key: ValueKey(selected.id),
                      station: selected,
                      vehicleLabel:
                          '${vehicle.model} · ${vehicle.currentSoc}% SoC',
                      vehicleIcon: vehicle.category.icon,
                      onVehicleTap: () => context.push(EvRoutes.vehicleSetup),
                      onDirections: () => _directions(selected),
                      onViewDetails: () => _showDetails(selected),
                      onExtentChanged: (extent) {
                        if ((extent - _sheetExtent).abs() > 0.025 && mounted) {
                          setState(() => _sheetExtent = extent);
                        }
                      },
                    ),
                  ),
                ),
              if (selected == null)
                Positioned(
                  left: 8,
                  bottom: bottomNavClearance + 8,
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
                          vertical: 4,
                        ),
                        child: Text(
                          '© OpenStreetMap',
                          style: TextStyle(color: Colors.black87, fontSize: 11),
                        ),
                      ),
                    ),
                  ),
                ),
              if (position != null &&
                  selected == null &&
                  !widget.model.loading &&
                  widget.model.error == null)
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: bottomNavClearance + 16,
                  child: EvCard(
                    child: Text(
                      _filters.isEmpty && _query.isEmpty
                          ? 'No stations reported in this map area.'
                          : 'No stations match these filters.',
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
