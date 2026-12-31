import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../../../models/ev_models.dart' show EvVehicle;
import '../models/charging_station.dart';

class RouteStation {
  const RouteStation(this.station, this.routeKm, this.offsetKm);
  final ChargingStation station;
  final double routeKm, offsetKm;
}

class TripPlan {
  const TripPlan({
    required this.points,
    required this.distanceKm,
    required this.driveMinutes,
    required this.stations,
    required this.stops,
    required this.reachable,
    required this.energyKwh,
    required this.chargeMinutes,
    required this.cost,
  });
  final List<LatLng> points;
  final double distanceKm, driveMinutes, energyKwh;
  final List<RouteStation> stations, stops;
  final bool reachable;
  final double? chargeMinutes, cost;
}

class TripService {
  TripService(this.ocmKey, {http.Client? client})
    : _client = client ?? http.Client();
  final String ocmKey;
  final http.Client _client;
  static const routingBase = String.fromEnvironment(
    'OSRM_BASE_URL',
    defaultValue: 'https://router.project-osrm.org',
  );

  Future<TripPlan> plan({
    required LatLng origin,
    required LatLng destination,
    required EvVehicle vehicle,
    required double soc,
    double? tariff,
  }) async {
    final coords =
        '${origin.longitude},${origin.latitude};${destination.longitude},${destination.latitude}';
    final routeUri = Uri.parse('$routingBase/route/v1/driving/$coords').replace(
      queryParameters: {
        'overview': 'full',
        'geometries': 'geojson',
        'steps': 'false',
      },
    );
    final response = await _client
        .get(routeUri)
        .timeout(const Duration(seconds: 25));
    if (response.statusCode != 200) {
      throw StateError('Routing service unavailable.');
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final routes = body['routes'] as List?;
    if (body['code'] != 'Ok' || routes == null || routes.isEmpty) {
      throw StateError('No driving route found.');
    }
    final route = routes.first as Map<String, dynamic>;
    final distance = (route['distance'] as num).toDouble() / 1000;
    final minutes = (route['duration'] as num).toDouble() / 60;
    final points = ((route['geometry'] as Map)['coordinates'] as List)
        .map((c) => LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble()))
        .toList();
    if (points.length < 2 ||
        distance <= 0 ||
        vehicle.rangeKm <= 0 ||
        vehicle.batteryKwh <= 0) {
      throw StateError('Invalid route or vehicle range.');
    }

    // Limit the geometry sent to OCM while retaining the end points.
    final step = math.max(1, (points.length / 100).ceil());
    final sampled = [for (var i = 0; i < points.length; i += step) points[i]];
    if (sampled.last != points.last) sampled.add(points.last);
    final uri = Uri.https('api.openchargemap.io', '/v3/poi', {
      'output': 'json',
      'polyline': _encode(sampled),
      'distance': '5',
      'distanceunit': 'KM',
      'maxresults': '500',
      'verbose': 'true',
      'compact': 'false',
    });
    final stationResponse = await _client
        .get(
          uri,
          headers: {
            'X-API-Key': ocmKey,
            'Accept': 'application/json',
            'User-Agent': 'EVApp/1.0 (nexoragen.com)',
          },
        )
        .timeout(const Duration(seconds: 25));
    if (stationResponse.statusCode != 200) {
      throw StateError('Charging station service unavailable.');
    }
    final raw = jsonDecode(utf8.decode(stationResponse.bodyBytes));
    if (raw is! List) throw StateError('Invalid station response.');
    final stations = <int, RouteStation>{};
    final lengths = <double>[0];
    const distanceCalc = Distance();
    for (var i = 1; i < sampled.length; i++) {
      lengths.add(
        lengths.last + distanceCalc(sampled[i - 1], sampled[i]) / 1000,
      );
    }
    for (final item in raw.whereType<Map<String, dynamic>>()) {
      final station = ChargingStation.fromJson(
        item,
        origin.latitude,
        origin.longitude,
      );
      if (station == null) continue;
      final projection = _project(
        LatLng(station.latitude, station.longitude),
        sampled,
        lengths,
      );
      if (projection.$2 <= 5) {
        stations[station.id] = RouteStation(
          station,
          projection.$1 / lengths.last * distance,
          projection.$2,
        );
      }
    }
    final ordered = stations.values.toList()
      ..sort((a, b) => a.routeKm.compareTo(b.routeKm));
    final compatible = ordered
        .where(
          (s) =>
              s.station.operational != false &&
              _compatible(vehicle.connectors, s.station.connectorTypes),
        )
        .toList();

    // Reserve 10% of the battery and use 80% as the target after each stop.
    var available = vehicle.rangeKm * math.max(0, soc / 100 - 0.10);
    var current = 0.0;
    var reachable = true;
    final stops = <RouteStation>[];
    double? chargeMinutes = 0;
    while (distance - current > available) {
      RouteStation? chosen;
      for (final station in compatible) {
        if (station.routeKm > current + 1 &&
            station.routeKm <= current + available - station.offsetKm) {
          chosen = station;
        }
      }
      if (chosen == null) {
        reachable = false;
        break;
      }
      final usedKm = chosen.routeKm - current + chosen.offsetKm * 2;
      final chargeKwh = usedKm / vehicle.rangeKm * vehicle.batteryKwh;
      final power = chosen.station.maxPowerKw;
      if (power == null || power <= 0) {
        chargeMinutes = null;
      } else if (chargeMinutes != null) {
        chargeMinutes += chargeKwh / power * 60;
      }
      stops.add(chosen);
      current = chosen.routeKm + chosen.offsetKm;
      available = vehicle.rangeKm * 0.70;
    }
    final extraKm = stops.fold<double>(0, (sum, s) => sum + s.offsetKm * 2);
    final energy = (distance + extraKm) / vehicle.rangeKm * vehicle.batteryKwh;
    return TripPlan(
      points: points,
      distanceKm: distance,
      driveMinutes: minutes,
      stations: ordered,
      stops: stops,
      reachable: reachable,
      energyKwh: energy,
      chargeMinutes: reachable ? chargeMinutes : null,
      cost: tariff == null ? null : energy * tariff,
    );
  }

  static bool _compatible(List<String> vehicle, List<String> station) {
    String type(String s) =>
        s.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
    String? family(String s) {
      final t = type(s);
      if (t.contains('LECCS')) return 'LECCS';
      if (t.contains('CCS') &&
          (t.contains('COMBO2') || t.contains('TYPE2') || t.contains('CCS2'))) {
        return 'CCS2';
      }
      if (t.contains('CCS') &&
          (t.contains('COMBO1') || t.contains('TYPE1') || t.contains('CCS1'))) {
        return 'CCS1';
      }
      for (final name in [
        'CHADEMO',
        'TYPE2',
        'TYPE1',
        'GB T'.replaceAll(' ', ''),
        '3PIN',
      ]) {
        if (t.contains(name)) return name;
      }
      return null;
    }

    final supported = vehicle.map(family).whereType<String>().toSet();
    return station.map(family).whereType<String>().any(supported.contains);
  }

  static (double, double) _project(
    LatLng p,
    List<LatLng> points,
    List<double> lengths,
  ) {
    double best = double.infinity, along = 0;
    final cos = math.cos(p.latitude * math.pi / 180);
    for (var i = 1; i < points.length; i++) {
      final a = points[i - 1], b = points[i];
      final ax = (a.longitude - p.longitude) * cos,
          ay = a.latitude - p.latitude;
      final dx = (b.longitude - a.longitude) * cos,
          dy = b.latitude - a.latitude;
      final denom = dx * dx + dy * dy;
      final t = denom == 0
          ? 0.0
          : (-(ax * dx + ay * dy) / denom).clamp(0.0, 1.0);
      final distance =
          math.sqrt(math.pow(ax + t * dx, 2) + math.pow(ay + t * dy, 2)) *
          111.195;
      if (distance < best) {
        best = distance;
        along = lengths[i - 1] + t * (lengths[i] - lengths[i - 1]);
      }
    }
    return (along, best);
  }

  static String _encode(List<LatLng> points) {
    final out = StringBuffer();
    var lat = 0, lng = 0;
    void write(int delta) {
      var value = delta < 0 ? ~(delta << 1) : delta << 1;
      while (value >= 0x20) {
        out.writeCharCode((0x20 | (value & 0x1f)) + 63);
        value >>= 5;
      }
      out.writeCharCode(value + 63);
    }

    for (final p in points) {
      final nextLat = (p.latitude * 1e5).round(),
          nextLng = (p.longitude * 1e5).round();
      write(nextLat - lat);
      write(nextLng - lng);
      lat = nextLat;
      lng = nextLng;
    }
    return out.toString();
  }

  void dispose() => _client.close();
}
