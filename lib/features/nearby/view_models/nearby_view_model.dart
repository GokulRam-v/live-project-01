import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../models/charging_station.dart';
import '../services/api_service.dart';
import '../services/india_station_catalog.dart';
import '../services/location_service.dart';

class NearbyViewModel extends ChangeNotifier {
  NearbyViewModel(this.api, this.location) {
    unawaited(_loadIndiaStations());
  }

  final ApiService api;
  final LocationService location;
  final IndiaStationCatalog _indiaCatalog = const IndiaStationCatalog();
  Position? position;
  List<ChargingStation> stations = const [];
  List<ChargingStation> indiaStations = const [];
  bool loadingIndiaStations = true;
  DateTime? fetchedAt;
  String? error;
  bool loading = false;
  bool _disposed = false;
  int _requestId = 0;
  final Set<int> _savedIds = {};

  Future<void> _loadIndiaStations() async {
    try {
      indiaStations = await _indiaCatalog.load();
    } catch (_) {
      indiaStations = const [];
    } finally {
      loadingIndiaStations = false;
      if (!_disposed) notifyListeners();
    }
  }

  bool isSaved(int id) => _savedIds.contains(id);

  void toggleSaved(int id) {
    if (!_savedIds.remove(id)) _savedIds.add(id);
    notifyListeners();
  }

  Future<void> refresh() async {
    if (loading) return;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final nextPosition = await location.currentPosition();
      if (_disposed) return;
      position = nextPosition;
      notifyListeners();
      await loadBounds(
        north: (nextPosition.latitude + 0.25).clamp(-90.0, 90.0),
        south: (nextPosition.latitude - 0.25).clamp(-90.0, 90.0),
        west: _wrapLongitude(nextPosition.longitude - 0.25),
        east: _wrapLongitude(nextPosition.longitude + 0.25),
        originLat: nextPosition.latitude,
        originLng: nextPosition.longitude,
      );
    } on LocationFailure catch (e) {
      error = e.message;
    } on FormatException catch (e) {
      error = e.message;
    } catch (e) {
      error = 'Unable to load nearby stations. Check your connection and API configuration.';
    } finally {
      if (!_disposed) {
        loading = false;
        notifyListeners();
      }
    }
  }

  double _wrapLongitude(double value) => (value + 180) % 360 - 180;

  Future<void> loadBounds({
    required double north,
    required double south,
    required double west,
    required double east,
    required double originLat,
    required double originLng,
  }) async {
    final requestId = ++_requestId;
    try {
      final results = await api.inBounds(
        north: north,
        south: south,
        west: west,
        east: east,
        originLat: position?.latitude ?? originLat,
        originLng: position?.longitude ?? originLng,
      );
      if (_disposed || requestId != _requestId) return;
      stations = results;
      fetchedAt = DateTime.now();
      error = null;
    } catch (_) {
      if (_disposed || requestId != _requestId) return;
      error = 'Unable to load stations in this map area. Check your connection and API configuration.';
    }
    if (!_disposed && requestId == _requestId) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    api.dispose();
    super.dispose();
  }
}
