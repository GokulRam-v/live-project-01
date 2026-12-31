import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:ev_app/features/nearby/models/charging_station.dart';
import 'package:ev_app/features/nearby/services/api_service.dart';

void main() {
  test('parses OCM station details and a reported INR rate', () {
    final station = ChargingStation.fromJson(
      {
        'ID': 42,
        'AddressInfo': {
          'Title': 'Test charger',
          'Latitude': 12.97,
          'Longitude': 77.59,
          'Town': 'Bengaluru',
        },
        'OperatorInfo': {'Title': 'Test operator'},
        'Connections': [
          {
            'ConnectionType': {'Title': 'CCS'},
            'Level': {'Title': 'DC fast'},
            'Quantity': 2,
          },
        ],
        'UsageCost': 'INR 18/kWh',
        'DateLastVerified': '2026-01-01T00:00:00Z',
      },
      12.97,
      77.59,
    )!;
    expect(station.connectorTypes, ['CCS']);
    expect(station.connectionCount, 2);
    expect(station.distanceKm, closeTo(0, 0.001));
    expect(station.rupeesPerKwh, 18);
    expect(station.lastVerified, isNotNull);
  });

  test('skips records without coordinates', () {
    expect(ChargingStation.fromJson({'ID': 1}, 0, 0), isNull);
  });

  test('requests nearby POIs with the API key header', () async {
    final client = MockClient((request) async {
      expect(request.url.queryParameters['distance'], '20');
      expect(request.url.queryParameters['maxresults'], '100');
      expect(request.headers['X-API-Key'], 'test-key');
      return http.Response('[]', 200);
    });
    final api = ApiService(apiKey: 'test-key', client: client);
    expect(await api.nearby(12.97, 77.59), isEmpty);
    api.dispose();
  });
}
