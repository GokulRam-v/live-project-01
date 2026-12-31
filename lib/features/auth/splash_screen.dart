import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/firebase/firebase_options.dart';
import '../../routes.dart';
import '../../state/app_state.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _openApp());
  }

  Future<void> _openApp() async {
    var signedIn = false;
    String? userId;
    if (AppFirebaseOptions.configured) {
      try {
        final user = await FirebaseAuth.instance.authStateChanges().first;
        signedIn = user?.phoneNumber != null;
        userId = user?.uid;
      } catch (_) {
        signedIn = false;
      }
    }
    final appState = EvAppScope.of(context);
    if (signedIn) {
      await appState.initialize(userId: userId ?? '__guest__');
    }
    if (mounted) {
      context.go(
        !signedIn
            ? EvRoutes.onboarding
            : appState.hasVehicle
            ? EvRoutes.homeShell
            : EvRoutes.vehicleSetup,
      );
    }
  }

  @override
  Widget build(BuildContext context) => const Scaffold(
    backgroundColor: Color(0xff071b15),
    body: SizedBox.expand(),
  );
}
