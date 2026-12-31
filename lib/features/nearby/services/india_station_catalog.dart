import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/charging_station.dart';

class IndiaStationCatalog {
  const IndiaStationCatalog();

  static const assetPath = 'assets/data/india_charging_stations.json';

  Future<List<ChargingStation>> load() async {
    final source = await rootBundle.loadString(assetPath);
    final rows = await compute(_decodeRows, source);
    return List<ChargingStation>.unmodifiable([
      for (final row in rows) ?_stationFromRow(row),
    ]);
  }
}

List<List<dynamic>> _decodeRows(String source) {
  final value = jsonDecode(source);
  if (value is! List) return const [];
  return value
      .whereType<List>()
      .map((row) => List<dynamic>.from(row))
      .toList(growable: false);
}

ChargingStation? _stationFromRow(List<dynamic> row) {
  Object? value(int index) => index < row.length ? row[index] : null;

  final sourceId = int.tryParse(value(0)?.toString() ?? '');
  final latitude = double.tryParse(value(6)?.toString() ?? '');
  final longitude = double.tryParse(value(7)?.toString() ?? '');
  if (sourceId == null ||
      latitude == null ||
      longitude == null ||
      !latitude.isFinite ||
      !longitude.isFinite ||
      latitude.abs() > 90 ||
      longitude.abs() > 180) {
    return null;
  }

  String text(int index) => value(index)?.toString().trim() ?? '';
  final operatorName = text(1).isEmpty ? 'Unknown operator' : text(1);
  final state = text(2);
  final district = text(3);
  final city = text(4);
  final location = text(5);
  final addressParts = <String>{
    if (location.isNotEmpty) location,
    if (city.isNotEmpty) city,
    if (district.isNotEmpty) district,
    if (state.isNotEmpty) state,
  };
  final connector = text(8);
  final power = double.tryParse(value(9)?.toString() ?? '');
  final count = int.tryParse(value(10)?.toString() ?? '');

  return ChargingStation(
    id: -sourceId,
    name: location.isNotEmpty
        ? location
        : city.isNotEmpty
        ? city
        : '$operatorName charging point',
    address: addressParts.isEmpty
        ? 'Address unavailable'
        : addressParts.join(', '),
    operatorName: operatorName,
    latitude: latitude,
    longitude: longitude,
    connectorTypes: connector.isEmpty ? const [] : [connector],
    connectionCount: count,
    distanceKm: 0,
    provider: 'India charging station dataset',
    maxPowerKw: power != null && power > 0 ? power : null,
  );
}
