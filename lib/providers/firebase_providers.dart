import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../core/services/auth_service.dart';
import '../core/services/config_service.dart';
import '../core/services/firestore_service.dart';
import '../core/services/media_service.dart';
import '../core/services/messaging_service.dart';
import '../core/services/telemetry_service.dart';
import '../repositories/auth_repository.dart';
import '../state/app_state.dart';

final appStateProvider = ChangeNotifierProvider((ref) => EvAppState());
final authServiceProvider = Provider(
  (ref) => AuthService(FirebaseAuth.instance),
);
final firestoreProvider = Provider(
  (ref) => FirestoreService(FirebaseFirestore.instance),
);
final authRepositoryProvider = Provider(
  (ref) => AuthRepository(
    ref.watch(authServiceProvider),
    ref.watch(firestoreProvider),
    ref.watch(mediaProvider),
  ),
);
final authChangesProvider = StreamProvider(
  (ref) => ref.watch(authServiceProvider).userChanges,
);
final mediaProvider = Provider((ref) => MediaService(FirebaseStorage.instance));
final telemetryProvider = Provider(
  (ref) => TelemetryService(
    FirebaseAnalytics.instance,
    FirebaseCrashlytics.instance,
  ),
);
final configProvider = Provider(
  (ref) => ConfigService(FirebaseRemoteConfig.instance),
);
final messagingProvider = Provider((ref) {
  final service = MessagingService(
    FirebaseMessaging.instance,
    ref.watch(firestoreProvider),
  );
  ref.onDispose(service.dispose);
  return service;
});
