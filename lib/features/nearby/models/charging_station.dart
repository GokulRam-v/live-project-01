import 'dart:math' as math;

class ChargingStation {
  const ChargingStation({
    required this.id,
    required this.name,
    required this.address,
    required this.operatorName,
    required this.latitude,
    required this.longitude,
    required this.connectorTypes,
    required this.connectionCount,
    required this.distanceKm,
    required this.provider,
    this.level,
    this.usageCost,
    this.lastVerified,
    this.license,
    this.status,
    this.operational,
    this.maxPowerKw,
    this.imageUrl,
    this.accessComments,
  });

  final int id;
  final String name, address, operatorName, provider;
  final double latitude, longitude, distanceKm;
  final List<String> connectorTypes;
  final int? connectionCount;
  final String? level, usageCost, license;
  final DateTime? lastVerified;
  final String? status;
  final bool? operational;
  final double? maxPowerKw;
  final String? imageUrl, accessComments;

  // OCM costs are free text. Only estimate energy for an explicit INR/kWh rate.
  double? get rupeesPerKwh {
    final matches = RegExp(
      r'(?:₹|INR|Rs\.?)\s*(\d+(?:\.\d+)?)\s*(?:/|per)\s*kwh\b',
      caseSensitive: false,
    ).allMatches(usageCost ?? '').toList();
    return matches.length == 1
        ? double.tryParse(matches.single.group(1)!)
        : null;
  }

  ChargingStation withDistanceFrom(double originLat, double originLng) =>
      ChargingStation(
        id: id,
        name: name,
        address: address,
        operatorName: operatorName,
        latitude: latitude,
        longitude: longitude,
        connectorTypes: connectorTypes,
        connectionCount: connectionCount,
        distanceKm: _distance(originLat, originLng, latitude, longitude),
        provider: provider,
        level: level,
        usageCost: usageCost,
        lastVerified: lastVerified,
        license: license,
        status: status,
        operational: operational,
        maxPowerKw: maxPowerKw,
        imageUrl: imageUrl,
        accessComments: accessComments,
      );

  static Map<String, dynamic> _map(Object? value) =>
      value is Map<String, dynamic> ? value : const {};

  static String? _text(Object? value) {
    final text = value?.toString().trim();
    return text == null || text.isEmpty ? null : text;
  }

  static double? _number(Object? value) => value is num
      ? value.toDouble()
      : double.tryParse(value?.toString() ?? '');

  static ChargingStation? fromJson(
    Map<String, dynamic> json,
    double originLat,
    double originLng,
  ) {
    final address = _map(json['AddressInfo']);
    final lat = _number(address['Latitude']);
    final lng = _number(address['Longitude']);
    final id = int.tryParse(json['ID']?.toString() ?? '');
    if (id == null ||
        lat == null ||
        lng == null ||
        !lat.isFinite ||
        !lng.isFinite ||
        lat.abs() > 90 ||
        lng.abs() > 180) {
      return null;
    }
    final connections = json['Connections'] is List
        ? (json['Connections'] as List).whereType<Map<String, dynamic>>()
        : const <Map<String, dynamic>>[];
    final types = <String>{};
    final levels = <String>{};
    var count = 0;
    var hasCount = false;
    double? maxPower;
    for (final connection in connections) {
      final type = _text(_map(connection['ConnectionType'])['Title']);
      final level = _text(_map(connection['Level'])['Title']);
      if (type != null) types.add(type);
      if (level != null) levels.add(level);
      final power = _number(connection['PowerKW']);
      if (power != null &&
          power.isFinite &&
          power > 0 &&
          (maxPower == null || power > maxPower)) {
        maxPower = power;
      }
      final quantity = int.tryParse(connection['Quantity']?.toString() ?? '');
      if (quantity != null && quantity > 0) {
        count += quantity;
        hasCount = true;
      }
    }
    final parts = [
      for (final key in [
        'AddressLine1',
        'AddressLine2',
        'Town',
        'StateOrProvince',
        'Postcode',
      ])
        ?_text(address[key]),
      ?_text(_map(address['Country'])['Title']),
    ];
    String? imageUrl;
    final media = json['MediaItems'];
    if (media is List) {
      for (final item in media) {
        final url =
            _text(_map(item)['ItemThumbnailURL']) ??
            _text(_map(item)['ItemURL']);
        final uri = Uri.tryParse(url ?? '');
        if (uri != null && uri.scheme == 'https' && uri.host.isNotEmpty) {
          imageUrl = uri.toString();
          break;
        }
      }
    }
    return ChargingStation(
      id: id,
      name: _text(address['Title']) ?? 'Charging station',
      address: parts.isEmpty ? 'Address unavailable' : parts.join(', '),
      operatorName:
          _text(_map(json['OperatorInfo'])['Title']) ?? 'Unknown operator',
      latitude: lat,
      longitude: lng,
      connectorTypes: List.unmodifiable(types),
      connectionCount:
          int.tryParse(json['NumberOfPoints']?.toString() ?? '') ??
          (hasCount ? count : null),
      distanceKm: _distance(originLat, originLng, lat, lng),
      level: levels.isEmpty ? null : levels.join(', '),
      usageCost: _text(json['UsageCost']),
      lastVerified: DateTime.tryParse(
        json['DateLastVerified']?.toString() ?? '',
      ),
      provider: _text(_map(json['DataProvider'])['Title']) ?? 'Open Charge Map',
      license: _text(_map(json['DataProvider'])['License']),
      status: _text(_map(json['StatusType'])['Title']),
      operational: _map(json['StatusType'])['IsOperational'] as bool?,
      maxPowerKw: maxPower,
      imageUrl: imageUrl,
      accessComments: _text(address['AccessComments']),
    );
  }

  static double _distance(double lat1, double lng1, double lat2, double lng2) {
    const radians = math.pi / 180;
    final a =
        math.pow(math.sin((lat2 - lat1) * radians / 2), 2) +
        math.cos(lat1 * radians) *
            math.cos(lat2 * radians) *
            math.pow(math.sin((lng2 - lng1) * radians / 2), 2);
    return 6371 * 2 * math.asin(math.sqrt(a.clamp(0, 1)));
  }
}
