import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/charging_station.dart';

class ApiService {
  ApiService({required this.apiKey, http.Client? client})
    : _client = client ?? http.Client();

  final String apiKey;
  final http.Client _client;

  Future<List<ChargingStation>> nearby(
    double latitude,
    double longitude,
  ) async {
    if (apiKey.isEmpty) {
      throw const FormatException('Open Charge Map API key is not configured.');
    }
    final uri = Uri.https('api.openchargemap.io', '/v3/poi', {
      'output': 'json',
      'latitude': latitude.toString(),
      'longitude': longitude.toString(),
      'distance': '20',
      'distanceunit': 'KM',
      'maxresults': '100',
      'compact': 'false',
      'verbose': 'true',
    });
    // Keep keys out of URLs and logs.
    final response = await _client
        .get(
          uri,
          headers: {
            'X-API-Key': apiKey,
            'Accept': 'application/json',
            'User-Agent': 'EVApp/1.0 (nexoragen.com)',
          },
        )
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw Exception('Open Charge Map returned HTTP ${response.statusCode}.');
    }
    final data = jsonDecode(utf8.decode(response.bodyBytes));
    if (data is! List) throw const FormatException('Invalid station response.');
    final stations = <int, ChargingStation>{};
    for (final item in data.whereType<Map<String, dynamic>>()) {
      final station = ChargingStation.fromJson(item, latitude, longitude);
      if (station != null && station.distanceKm.isFinite) {
        stations[station.id] = station;
      }
    }
    return stations.values.toList(growable: false)
      ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
  }

  Future<List<ChargingStation>> inBounds({
    required double north,
    required double west,
    required double south,
    required double east,
    required double originLat,
    required double originLng,
  }) async {
    if (apiKey.isEmpty) {
      throw const FormatException('Open Charge Map API key is not configured.');
    }
    // Split views crossing the date line into two valid bounding boxes.
    if (west > east) {
      final parts = await Future.wait([
        inBounds(
          north: north,
          west: west,
          south: south,
          east: 180,
          originLat: originLat,
          originLng: originLng,
        ),
        inBounds(
          north: north,
          west: -180,
          south: south,
          east: east,
          originLat: originLat,
          originLng: originLng,
        ),
      ]);
      return {
        for (final station in parts.expand((part) => part)) station.id: station,
      }.values.toList()..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    }
    final uri = Uri.https('api.openchargemap.io', '/v3/poi', {
      'output': 'json',
      'boundingbox': '($north,$west),($south,$east)',
      'maxresults': '500',
      'compact': 'false',
      'verbose': 'true',
    });
    final response = await _client
        .get(
          uri,
          headers: {
            'X-API-Key': apiKey,
            'Accept': 'application/json',
            'User-Agent': 'EVApp/1.0 (nexoragen.com)',
          },
        )
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw Exception('Open Charge Map returned HTTP ${response.statusCode}.');
    }
    final data = jsonDecode(utf8.decode(response.bodyBytes));
    if (data is! List) throw const FormatException('Invalid station response.');
    final stations = <int, ChargingStation>{};
    for (final item in data.whereType<Map<String, dynamic>>()) {
      final station = ChargingStation.fromJson(item, originLat, originLng);
      if (station != null) stations[station.id] = station;
    }
    return stations.values.toList()
      ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
  }

  void dispose() => _client.close();
}
