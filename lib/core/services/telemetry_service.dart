import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

class TelemetryService {
  TelemetryService(this.analytics, this.crashes);
  final FirebaseAnalytics analytics;
  final FirebaseCrashlytics crashes;
  Future<void> login(String method) => analytics.logLogin(loginMethod: method);
  Future<void> register(String method) =>
      analytics.logSignUp(signUpMethod: method);
  Future<void> logout() => analytics.logEvent(name: 'logout');
  Future<void> button(String name) =>
      analytics.logEvent(name: 'button_click', parameters: {'button': name});
  Future<void> record(Object error, StackTrace stack) =>
      crashes.recordError(error, stack);
}
