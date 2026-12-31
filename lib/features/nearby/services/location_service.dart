import 'package:geolocator/geolocator.dart';

class LocationService {
  // Request foreground permission before asking the platform for a fix.
  Future<Position> currentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationFailure(
        'Turn on location services to find nearby chargers.',
      );
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationFailure('Allow location access in app settings.');
    }
    if (permission == LocationPermission.denied) {
      throw const LocationFailure(
        'Location permission is needed to find nearby chargers.',
      );
    }
    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: Duration(seconds: 20),
      ),
    );
  }

  Future<bool> openSettings() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return Geolocator.openLocationSettings();
    }
    return Geolocator.openAppSettings();
  }
}

class LocationFailure implements Exception {
  const LocationFailure(this.message);
  final String message;
  @override
  String toString() => message;
}
