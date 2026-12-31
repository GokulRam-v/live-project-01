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

  /// Clean a raw OCM address string by:
  /// 1. Splitting on commas
  /// 2. For each segment: if it has "Key=Value", keep only the value
  /// 3. Title-case ALL-CAPS values, strip empty/duplicate segments
  static String _cleanOcmAddress(String raw) {
    final seen = <String>{};
    final parts = <String>[];
    for (final segment in raw.split(',')) {
      final s = segment.trim();
      if (s.isEmpty) continue;
      String cleaned;
      if (s.contains('=')) {
        // "City=ALANKULAM" or "State=Tamil Nadu" → keep value only
        final eqIdx = s.indexOf('=');
        cleaned = s.substring(eqIdx + 1).trim();
      } else {
        cleaned = s;
      }
      if (cleaned.isEmpty) continue;
      // Title-case ALL-CAPS words
      cleaned = cleaned.splitMapJoin(
        RegExp(r'[A-Z]{2,}'),
        onMatch: (m) {
          final w = m.group(0)!;
          return w[0] + w.substring(1).toLowerCase();
        },
        onNonMatch: (n) => n,
      );
      // Deduplicate case-insensitively
      if (seen.add(cleaned.toLowerCase())) {
        parts.add(cleaned);
      }
    }
    return parts.join(', ');
  }

  /// Shorten a name that is actually a raw address string (> 60 chars).
  static String _cleanName(String raw) {
    // First clean any Key=Value fragments from the name itself
    final cleaned = _cleanOcmAddress(raw);
    if (cleaned.length <= 60) return cleaned;
    // Use only the first comma segment
    final first = cleaned.split(',').first.trim();
    return first.isNotEmpty ? first : '${cleaned.substring(0, 57)}…';
  }

  /// Map verbose OCM connector type titles to short standard labels.
  static String _normaliseConnectorType(String raw) {
    final lower = raw.toLowerCase();
    if (lower.contains('ccs') && lower.contains('type 2')) return 'CCS2';
    if (lower.contains('ccs') && lower.contains('type 1')) return 'CCS1';
    if (lower.contains('ccs')) return 'CCS2';
    if (lower.contains('chademo')) return 'CHAdeMO';
    if (lower.contains('type 2') ||
        lower.contains('type-2') ||
        lower.contains('mennekes')) {
      return 'Type 2 AC';
    }
    if (lower.contains('type 1') || lower.contains('j1772')) return 'Type 1 AC';
    if (lower.contains('gb/t') || lower.contains('gbt')) return 'GB/T';
    if (lower.contains('tesla')) return 'Tesla';
    if (lower.contains('3-pin') ||
        lower.contains('schuko') ||
        lower.contains('bs1363')) {
      return 'Domestic';
    }
    // Trim to 20 chars for anything else
    return raw.length > 20 ? '${raw.substring(0, 18)}…' : raw;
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
      final rawType = _text(_map(connection['ConnectionType'])['Title']);
      // Normalise verbose OCM connector titles to short labels
      final type = rawType == null ? null : _normaliseConnectorType(rawType);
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
    // Build a clean address from OCM fields — each field may contain
    // "Key=Value, Key=Value" fragments from the India dataset.
    final addressParts = <String>[];
    final addressSeen = <String>{};
    final rawFields = [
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
    for (final field in rawFields) {
      final cleaned = _cleanOcmAddress(field);
      for (final part in cleaned.split(', ')) {
        final p = part.trim();
        if (p.isNotEmpty && addressSeen.add(p.toLowerCase())) {
          addressParts.add(p);
        }
      }
    }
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
      name: _cleanName(_text(address['Title']) ?? 'Charging station'),
      address: addressParts.isEmpty
          ? 'Address unavailable'
          : addressParts.join(', '),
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
