import 'package:firebase_remote_config/firebase_remote_config.dart';

class ConfigService {
  ConfigService(this.config);
  final FirebaseRemoteConfig config;
  Future<void> initialize() async {
    await config.setConfigSettings(
      RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 10),
        minimumFetchInterval: const Duration(hours: 1),
      ),
    );
    await config.setDefaults(const {
      'maintenance_mode': false,
      'latest_version': '1.0.0',
      'minimum_version': '1.0.0',
      'welcome_message': 'Welcome to EV Charger',
    });
    try {
      await config.fetchAndActivate();
    } catch (_) {
      // Continue with the last activated values or local defaults when offline.
    }
  }

  bool get maintenance => config.getBool('maintenance_mode');
  String get latestVersion => config.getString('latest_version');
  String get minimumVersion => config.getString('minimum_version');
  String get welcomeMessage => config.getString('welcome_message');
}
