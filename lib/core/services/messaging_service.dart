import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../firebase/firebase_options.dart';
import 'firestore_service.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      options: AppFirebaseOptions.hasOptions
          ? AppFirebaseOptions.android
          : null,
    );
  }
}

class MessagingService {
  MessagingService(this.messaging, this.store);
  final FirebaseMessaging messaging;
  final FirestoreService store;
  final local = FlutterLocalNotificationsPlugin();
  final _opens = StreamController<String>.broadcast();
  Stream<String> get opens => _opens.stream;
  StreamSubscription<RemoteMessage>? _foreground;
  StreamSubscription<RemoteMessage>? _opened;
  StreamSubscription<String>? _registrations;
  String? _uid;
  String? _installationId;

  void _open(Map<String, dynamic> data) {
    final route = data['route'];
    if (route is String &&
        const {
          '/notifications',
          '/my-bookings',
          '/charging-history',
        }.contains(route)) {
      _opens.add(route);
    }
  }

  Future<void> initialize() async {
    const channel = AndroidNotificationChannel(
      'ev_updates',
      'EV updates',
      description: 'Charging and booking updates',
      importance: Importance.high,
    );
    await local.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
      onDidReceiveNotificationResponse: (response) {
        if (response.payload != null) {
          final data = jsonDecode(response.payload!);
          if (data is Map<String, dynamic>) _open(data);
        }
      },
    );
    await local
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);
    _foreground = FirebaseMessaging.onMessage.listen((message) async {
      final notification = message.notification;
      if (notification != null) {
        await local.show(
          id: message.hashCode,
          title: notification.title,
          body: notification.body,
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              'ev_updates',
              'EV updates',
              channelDescription: 'Charging and booking updates',
              importance: Importance.high,
              priority: Priority.high,
            ),
          ),
          payload: jsonEncode(message.data),
        );
      }
    });
    _opened = FirebaseMessaging.onMessageOpenedApp.listen(
      (message) => _open(message.data),
    );
    _registrations = messaging.onRegistered.listen((installationId) async {
      _installationId = installationId;
      final uid = _uid;
      if (uid != null) {
        await store.saveInstallationId(uid, installationId);
      }
    });
    final initial = await messaging.getInitialMessage();
    if (initial != null) _open(initial.data);
    final launch = await local.getNotificationAppLaunchDetails();
    final payload = launch?.notificationResponse?.payload;
    if (launch?.didNotificationLaunchApp == true && payload != null) {
      final data = jsonDecode(payload);
      if (data is Map<String, dynamic>) _open(data);
    }
  }

  Future<void> enableForUser(String uid) async {
    _uid = uid;
    final permission = await messaging.requestPermission();
    if (permission.authorizationStatus == AuthorizationStatus.denied ||
        _uid != uid) {
      return;
    }
    await messaging.register();
  }

  Future<void> detachUser() async {
    final uid = _uid;
    final installationId = _installationId;
    _uid = null;
    _installationId = null;
    if (uid == null || installationId == null) return;
    await store.removeInstallationId(uid, installationId);
  }

  Future<void> dispose() async {
    await _foreground?.cancel();
    await _opened?.cancel();
    await _registrations?.cancel();
    await _opens.close();
  }
}
