import 'package:firebase_core/firebase_core.dart';

/// Supply the Android app's public Firebase identifiers through --dart-define.
abstract final class AppFirebaseOptions {
  static const apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const appId = String.fromEnvironment('FIREBASE_APP_ID');
  static const projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const senderId = String.fromEnvironment('FIREBASE_SENDER_ID');
  static const bucket = String.fromEnvironment('FIREBASE_STORAGE_BUCKET');
  static bool get hasOptions =>
      apiKey.isNotEmpty &&
      appId.isNotEmpty &&
      projectId.isNotEmpty &&
      senderId.isNotEmpty &&
      bucket.isNotEmpty;
  static bool configured = false;

  static const android = FirebaseOptions(
    apiKey: apiKey,
    appId: appId,
    messagingSenderId: senderId,
    projectId: projectId,
    storageBucket: bucket,
  );
}
