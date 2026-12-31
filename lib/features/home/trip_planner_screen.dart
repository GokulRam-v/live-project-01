import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geocoding/geocoding.dart';
import 'package:latlong2/latlong.dart';

import '../../core/theme/app_theme.dart';
import '../../state/app_state.dart';
import '../../widgets/ev_components.dart';
import '../nearby/services/directions_service.dart';
import '../nearby/services/location_service.dart';
import '../nearby/services/trip_service.dart';
import '../nearby/views/map_screen.dart';
import 'vehicle_setup_screen.dart';

class TripPlannerScreen extends StatefulWidget {
  const TripPlannerScreen({super.key});
  @override
  State<TripPlannerScreen> createState() => _TripPlannerScreenState();
}

class _TripPlannerScreenState extends State<TripPlannerScreen> {
  final _origin = TextEditingController();
  final _destination = TextEditingController();
  final _tariff = TextEditingController();
  final _service = TripService(MapScreen.ocmKey);
  LatLng? _originPoint;
  TripPlan? _plan;
  double? _soc;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _origin.dispose();
    _destination.dispose();
    _tariff.dispose();
    _service.dispose();
    super.dispose();
  }

  Future<LatLng> _resolve(String address) async {
    final places = await Geocoding().locationFromAddress(address);
    if (places.isEmpty) throw StateError('Address not found');
    return LatLng(places.first.latitude, places.first.longitude);
  }

  Future<void> _useLocation() async {
    setState(() {
      _busy = true;
      _error = null;
      _plan = null;
    });
    try {
      final p = await LocationService().currentPosition();
      if (!mounted) return;
      _originPoint = LatLng(p.latitude, p.longitude);
      _origin.text = 'Current location';
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Location unavailable. Enter a starting address.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _calculate() async {
    final appState = EvAppScope.of(context);
    if (!appState.hasVehicle) {
      setState(() => _error = 'Add a vehicle before planning your trip.');
      return;
    }
    final vehicle = appState.selectedVehicle;
    if (vehicle.batteryKwh <= 0 || vehicle.rangeKm <= 0) {
      setState(
        () => _error =
            'Add this vehicle’s battery capacity and rated range before planning.',
      );
      return;
    }
    final origin = _origin.text.trim(), destination = _destination.text.trim();
    final tariffText = _tariff.text.trim();
    final tariff = double.tryParse(tariffText);
    if (origin.isEmpty ||
        destination.isEmpty ||
        (tariffText.isNotEmpty &&
            (tariff == null || !tariff.isFinite || tariff < 0))) {
      setState(
        () => _error = 'Enter both locations and a valid optional tariff.',
      );
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
      _plan = null;
    });
    try {
      final start = _originPoint ?? await _resolve(origin);
      final end = await _resolve(destination);
      final plan = await _service.plan(
        origin: start,
        destination: end,
        vehicle: vehicle,
        soc: _soc ?? vehicle.currentSoc.toDouble(),
        tariff: tariff,
      );
      if (mounted) setState(() => _plan = plan);
    } catch (error) {
      if (mounted) {
        final details = error.toString().toLowerCase();
        final message = details.contains('address not found')
            ? 'Could not find one of those places. Try a city and country or a full address.'
            : details.contains('no driving route')
            ? 'No driving route was found between those locations.'
            : error is TimeoutException
            ? 'The route service took too long. Check your connection and try again.'
            : 'Could not calculate the route. Check the addresses and connection.';
        setState(() => _error = message);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = EvAppScope.of(context);
    final vehicle = appState.selectedVehicle;
    final hasVehicle = appState.hasVehicle;
    final vehicleNeedsSpecs =
        hasVehicle && (vehicle.batteryKwh <= 0 || vehicle.rangeKm <= 0);
    final soc = _soc ?? vehicle.currentSoc.toDouble();
    final plan = _plan;
    return Scaffold(
      backgroundColor: EvColors.surface,
      body: EvMobileFrame(
        child: Column(
          children: [
            const EvHeader(
              title: 'Trip Planner',
              subtitle: 'Plan a drive with your EV',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                children: [
                  EvCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('Route details', style: EvTextStyles.titleMd),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _origin,
                          enabled: !_busy,
                          onChanged: (_) {
                            _originPoint = null;
                            setState(() => _plan = null);
                          },
                          decoration: const InputDecoration(
                            labelText: 'Starting location',
                            prefixIcon: Icon(Icons.trip_origin),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: _busy ? null : _useLocation,
                          icon: const Icon(Icons.my_location),
                          label: const Text('Use current location'),
                        ),
                        TextField(
                          controller: _destination,
                          enabled: !_busy,
                          onChanged: (_) => setState(() => _plan = null),
                          decoration: const InputDecoration(
                            labelText: 'Destination',
                            prefixIcon: Icon(Icons.location_on_outlined),
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  EvCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.electric_car,
                              color: EvColors.primary,
                              size: 32,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                hasVehicle
                                    ? vehicle.displayName
                                    : 'No vehicle selected',
                                style: EvTextStyles.titleMd,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            TextButton(
                              onPressed: _busy
                                  ? null
                                  : () async {
                                      await Navigator.of(context).push<void>(
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              const VehicleSetupScreen(
                                                returnToCaller: true,
                                              ),
                                        ),
                                      );
                                      if (mounted) {
                                        setState(() {
                                          _soc = null;
                                          _plan = null;
                                        });
                                      }
                                    },
                              child: Text(
                                vehicleNeedsSpecs ? 'Add details' : 'Change',
                              ),
                            ),
                          ],
                        ),
                        Text(
                          vehicleNeedsSpecs
                              ? 'Battery capacity and rated range are needed for trip estimates.'
                              : hasVehicle
                              ? '${vehicle.batteryKwh} kWh · ${vehicle.rangeKm} km rated range'
                              : 'Choose a saved vehicle to calculate range and charging stops.',
                          style: EvTextStyles.bodySm,
                        ),
                        if (vehicleNeedsSpecs) ...[
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.all(11),
                            decoration: BoxDecoration(
                              color: EvColors.warning.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(EvRadii.md),
                              border: Border.all(
                                color: EvColors.warning.withValues(alpha: 0.28),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.info_outline,
                                  color: EvColors.warning,
                                  size: 19,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Tap Add details to enter the battery capacity and rated range for this vehicle.',
                                    style: EvTextStyles.bodySm,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: soc),
                          duration: MediaQuery.disableAnimationsOf(context)
                              ? Duration.zero
                              : const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, _) => Text(
                            'Starting battery · ${value.round()}%',
                            style: EvTextStyles.labelMd,
                          ),
                        ),
                        Slider(
                          value: soc.clamp(0, 100).toDouble(),
                          min: 0,
                          max: 100,
                          divisions: 100,
                          onChanged: _busy
                              ? null
                              : (v) => setState(() {
                                  _soc = v;
                                  _plan = null;
                                }),
                        ),
                        TextField(
                          controller: _tariff,
                          enabled: !_busy,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: (_) => setState(() => _plan = null),
                          decoration: const InputDecoration(
                            labelText: 'Charging tariff ₹/kWh (optional)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: EvColors.error.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(EvRadii.md),
                          border: Border.all(
                            color: EvColors.error.withValues(alpha: 0.24),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              color: EvColors.error,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _error!,
                                style: EvTextStyles.bodySm.copyWith(
                                  color: EvColors.error,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 14),
                  EvPrimaryButton(
                    label: _busy
                        ? 'Calculating…'
                        : vehicleNeedsSpecs
                        ? 'Add vehicle details first'
                        : 'Calculate trip',
                    icon: Icons.route,
                    onPressed: _busy || vehicleNeedsSpecs || !hasVehicle
                        ? null
                        : _calculate,
                  ),
                  if (_busy) const LinearProgressIndicator(),
                  if (plan != null) ...[
                    const SizedBox(height: 16),
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 300),
                      builder: (context, value, child) =>
                          Opacity(opacity: value, child: child),
                      child: _TripResults(plan: plan),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Text(
                    'Routing by OSRM · © OpenStreetMap · Stations by Open Charge Map',
                    style: EvTextStyles.bodySm,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TripResults extends StatelessWidget {
  const _TripResults({required this.plan});
  final TripPlan plan;

  @override
  Widget build(BuildContext context) {
    final total = plan.chargeMinutes == null
        ? null
        : plan.driveMinutes + plan.chargeMinutes!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EvCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                plan.reachable
                    ? 'Estimated trip is reachable'
                    : 'Charging gap on this route',
                style: EvTextStyles.titleMd.copyWith(
                  color: plan.reachable ? EvColors.primary : EvColors.error,
                ),
              ),
              Text(
                '${plan.distanceKm.toStringAsFixed(0)} km · ${plan.driveMinutes.round()} min driving',
              ),
              Text(
                '${plan.stops.length} planned stops · ${plan.stations.length} stations near route',
              ),
              Text(
                total == null
                    ? 'Total time unavailable'
                    : 'Estimated total time · ${total.round()} min',
              ),
              Text(
                'Energy estimate · ${plan.energyKwh.toStringAsFixed(1)} kWh',
              ),
              Text(
                plan.cost == null
                    ? 'Cost unavailable without a tariff'
                    : 'Estimated energy cost · ₹${plan.cost!.toStringAsFixed(0)}',
              ),
              const SizedBox(height: 8),
              Text(
                'Assumes a 10% reserve and charging to 80%. Time excludes detours and queues. Actual range and charging speed vary.',
                style: EvTextStyles.bodySm,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 280,
            child: FlutterMap(
              options: MapOptions(
                initialCameraFit: CameraFit.bounds(
                  bounds: LatLngBounds.fromPoints(plan.points),
                  padding: const EdgeInsets.all(28),
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'nexoragen.com',
                ),
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: plan.points,
                      strokeWidth: 4,
                      color: EvColors.primary,
                    ),
                  ],
                ),
                MarkerLayer(
                  markers: [
                    for (final s in plan.stations)
                      Marker(
                        point: LatLng(s.station.latitude, s.station.longitude),
                        width: 28,
                        height: 28,
                        child: GestureDetector(
                          onTap: () => showModalBottomSheet<void>(
                            context: context,
                            builder: (_) => SafeArea(
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: _StationRow(
                                  station: s,
                                  planned: plan.stops.contains(s),
                                ),
                              ),
                            ),
                          ),
                          child: Icon(
                            Icons.location_on,
                            color: plan.stops.contains(s)
                                ? Colors.green
                                : Colors.orange,
                            size: 26,
                          ),
                        ),
                      ),
                  ],
                ),
                ExpandableAttributionLayer(
                  expandedBuilder: (_) => const Text(
                    '© OpenStreetMap',
                    style: TextStyle(fontSize: 11),
                  ),
                ),
              ],
            ),
          ),
        ),
        const Text('Green · Planned stop    Orange · Other reported station'),
        const SizedBox(height: 12),
        Text('Planned stops', style: EvTextStyles.titleMd),
        if (plan.stops.isEmpty)
          const Text(
            'No stops selected. Check the reachability estimate above.',
          ),
        for (final s in plan.stops) _StationRow(station: s, planned: true),
        const SizedBox(height: 12),
        ExpansionTile(
          title: Text('Reported stations near route (${plan.stations.length})'),
          children: [
            SizedBox(
              height: 360,
              child: ListView.builder(
                itemCount: plan.stations.length,
                itemBuilder: (context, index) {
                  final s = plan.stations[index];
                  return _StationRow(
                    station: s,
                    planned: plan.stops.contains(s),
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StationRow extends StatelessWidget {
  const _StationRow({required this.station, required this.planned});
  final RouteStation station;
  final bool planned;
  @override
  Widget build(BuildContext context) => EvCard(
    onTap: () => openGoogleDirections(context, station.station),
    child: ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        Icons.location_on,
        color: planned ? Colors.green : Colors.orange,
      ),
      title: Text(station.station.name),
      subtitle: Text(
        '${station.routeKm.toStringAsFixed(0)} km along route · ${station.offsetKm.toStringAsFixed(1)} km away\n${station.station.connectorTypes.join(', ')}',
      ),
      trailing: const Icon(Icons.directions_outlined),
    ),
  );
}
