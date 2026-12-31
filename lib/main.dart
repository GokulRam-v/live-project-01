import 'dart:async';

import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/firebase/firebase_options.dart';
import 'core/routes/app_router.dart';
import 'core/services/messaging_service.dart';
import 'features/settings/startup_gate.dart';
import 'core/services/local_profile_store.dart';
import 'providers/firebase_providers.dart';
import 'routes.dart';
import 'state/app_state.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    if (kIsWeb) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    } else if (AppFirebaseOptions.hasOptions) {
      await Firebase.initializeApp(options: AppFirebaseOptions.android);
    } else {
      await Firebase.initializeApp();
    }
    AppFirebaseOptions.configured = true;
  } catch (e) {
    debugPrint('Firebase init failed: $e');
    runApp(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text(
              'Firebase configuration is required. See FIREBASE_SETUP.md.',
            ),
          ),
        ),
      ),
    );
    return;
  }
  if (!kIsWeb) {
    await FirebaseAppCheck.instance.activate(
      providerAndroid: kDebugMode
          ? const AndroidDebugProvider()
          : const AndroidPlayIntegrityProvider(),
    );
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
      !kDebugMode,
    );
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      unawaited(
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true),
      );
      return true;
    };
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  }
  final container = ProviderContainer();
  await container.read(configProvider).initialize();
  final initialUser = await FirebaseAuth.instance.authStateChanges().first;
  await container
      .read(appStateProvider)
      .initialize(userId: initialUser?.uid ?? '__guest__');
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: StartupGate(
        child: EvChargingApp(providerContainer: container),
      ),
    ),
  );
}

class EvChargingApp extends StatelessWidget {
  const EvChargingApp({
    super.key,
    this.initialRoute = EvRoutes.splash,
    this.providerContainer,
  });

  final String initialRoute;
  final ProviderContainer? providerContainer;

  @override
  Widget build(BuildContext context) {
    final app = _App(initialRoute: initialRoute);
    return providerContainer == null ? ProviderScope(child: app) : app;
  }
}

class _App extends ConsumerStatefulWidget {
  const _App({required this.initialRoute});
  final String initialRoute;
  @override
  ConsumerState<_App> createState() => _AppState();
}

class _AppState extends ConsumerState<_App> {
  late final router = createRouter(
    widget.initialRoute,
    observers: [_AnalyticsObserver()],
  );
  StreamSubscription<String>? _opens;
  String? _uid;
  String? _pendingRoute;
  String? _messagingUid;

  @override
  void initState() {
    super.initState();
    router.routeInformationProvider.addListener(_flushPending);
    if (!AppFirebaseOptions.configured) return;
    final messaging = ref.read(messagingProvider);
    _opens = messaging.opens.listen((route) {
      if (ref.read(appStateProvider).isSignedIn &&
          router.routeInformationProvider.value.uri.path != EvRoutes.splash) {
        router.push(route);
      } else {
        _pendingRoute = route;
      }
    });
    unawaited(messaging.initialize().catchError(_record));
  }

  void _flushPending() {
    if (_pendingRoute == null ||
        !ref.read(appStateProvider).isSignedIn ||
        router.routeInformationProvider.value.uri.path == EvRoutes.splash) {
      return;
    }
    final route = _pendingRoute!;
    _pendingRoute = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) router.push(route);
    });
  }

  void _record(Object error, StackTrace stack) {
    unawaited(ref.read(telemetryProvider).record(error, stack));
  }

  void _identityChanged(User? user) {
    final state = ref.read(appStateProvider);
    final verified =
        user?.phoneNumber != null &&
        user!.providerData.any((p) => p.providerId == 'phone');
    final sameUser = _uid == user?.uid && user != null;
    state.setIdentity(
      verified: verified,
      name: sameUser ? state.userName : '',
      email: user?.email ?? '',
      phone: sameUser ? state.phoneNumber : user?.phoneNumber ?? '',
      photoUrl: sameUser ? state.photoUrl : '',
    );
    if (verified) _flushPending();
    if (verified && _messagingUid != user.uid) {
      _messagingUid = user.uid;
      unawaited(
        ref.read(messagingProvider).enableForUser(user.uid).catchError(_record),
      );
    }
    if (user == null) _messagingUid = null;
    if (_uid == user?.uid) return;
    _uid = user?.uid;
    unawaited(
      state
          .initialize(userId: user?.uid ?? '__guest__')
          .catchError(_record),
    );
    if (user == null) return;
    unawaited(_loadLocalProfile(user.uid));
  }

  Future<void> _loadLocalProfile(String uid) async {
    try {
      var profile = await LocalProfileStore.instance.read(uid);
      final legacyName = FirebaseAuth.instance.currentUser?.uid == uid
          ? FirebaseAuth.instance.currentUser?.displayName?.trim()
          : null;
      if (profile == null && legacyName != null && legacyName.isNotEmpty) {
        await LocalProfileStore.instance.save(uid, legacyName, null);
        profile = LocalProfile(legacyName, null);
      }
      if (!mounted || _uid != uid || profile == null) return;
      final state = ref.read(appStateProvider);
      state.setIdentity(
        verified: state.isSignedIn,
        name: profile.name,
        email: state.userEmail,
        phone: state.phoneNumber,
        photoUrl: localPhotoUrl(profile.photo),
      );
    } catch (error, stack) {
      _record(error, stack);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (AppFirebaseOptions.configured) {
      ref.listen(authChangesProvider, (previous, next) {
        next.whenData(_identityChanged);
      });
    }
    return EvAppScope(
      state: ref.watch(appStateProvider),
      child: MaterialApp.router(
        title: 'EV Charger',
        debugShowCheckedModeBanner: false,
        theme: buildEvTheme(),
        routerConfig: router,
      ),
    );
  }

  @override
  void dispose() {
    _opens?.cancel();
    router.routeInformationProvider.removeListener(_flushPending);
    router.dispose();
    super.dispose();
  }
}

class _AnalyticsObserver extends NavigatorObserver {
  void _screen(Route<dynamic>? route) {
    final name = route?.settings.name;
    if (AppFirebaseOptions.configured && name != null) {
      // GoRouter supplies the location as the page name.
      unawaited(FirebaseAnalytics.instance.logScreenView(screenName: name));
    }
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _screen(route);
  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _screen(previousRoute);
  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) =>
      _screen(newRoute);
}