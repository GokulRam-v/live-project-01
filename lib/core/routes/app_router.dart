import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../firebase/firebase_options.dart';

import '../../routes.dart';
import '../../features/home/help_support_screen.dart';
import '../../features/home/home_shell.dart';
import '../../features/home/payment_pre_auth_failed_screen.dart';
import '../../features/home/payment_pre_auth_screen.dart';
import '../../features/auth/login_screen.dart';
import '../../features/home/more_screen.dart';
import '../../features/notifications/notifications_screen.dart';
import '../../features/auth/onboarding_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/settings/privacy_policy_screen.dart';
import '../../features/auth/splash_screen.dart';
import '../../features/home/charging_completed_screen.dart';
import '../../features/home/charging_mode_screen.dart';
import '../../features/home/charging_target_screen.dart';
import '../../features/home/connector_selection_screen.dart';
import '../../features/home/live_charging_screen.dart';
import '../../features/home/review_start_screen.dart';
import '../../features/home/station_details_screen.dart';
import '../../features/home/station_filters_screen.dart';
import '../../features/home/station_list_screen.dart';
import '../../features/home/trip_planner_screen.dart';
import '../../features/home/trip_results_screen.dart';
import '../../features/home/vehicle_setup_screen.dart';
import '../../features/home/wallet_screen.dart';
import '../../features/home/voice_assistant_screen.dart';

Map<String, WidgetBuilder> buildScreenRoutes() => {
  EvRoutes.splash: (_) => const SplashScreen(),
  EvRoutes.onboarding: (_) => const OnboardingScreen(),
  EvRoutes.login: (_) => const LoginScreen(),
  EvRoutes.otpVerification: (_) => const LoginScreen(),
  EvRoutes.vehicleSetup: (_) => const VehicleSetupScreen(),
  EvRoutes.wallet: (_) => const WalletScreen(),
  EvRoutes.homeShell: (_) => const HomeShell(),
  EvRoutes.stationList: (_) => const StationListScreen(),
  EvRoutes.stationFilters: (_) => const StationFiltersScreen(),
  EvRoutes.stationDetails: (_) => const StationDetailsScreen(),
  EvRoutes.connectorSelection: (_) => const ConnectorSelectionScreen(),
  EvRoutes.chargingMode: (_) => const ChargingModeScreen(),
  EvRoutes.chargingTarget: (_) => const ChargingTargetScreen(),
  EvRoutes.reviewStart: (_) => const ReviewStartScreen(),
  EvRoutes.paymentPreAuth: (_) => const PaymentPreAuthScreen(),
  EvRoutes.paymentPreAuthFailed: (_) => const PaymentPreAuthFailedScreen(),
  EvRoutes.liveCharging: (_) => const LiveChargingScreen(),
  EvRoutes.chargingCompleted: (_) => const ChargingCompletedScreen(),
  EvRoutes.tripPlanner: (_) => const TripPlannerScreen(),
  EvRoutes.tripResults: (_) => const TripResultsScreen(),
  EvRoutes.voiceAssistant: (_) => const VoiceAssistantScreen(),
  EvRoutes.more: (_) => const MoreScreen(),
  EvRoutes.notifications: (_) => const NotificationsScreen(),
  EvRoutes.profile: (_) => const ProfileScreen(),
  EvRoutes.settings: (_) => const SettingsScreen(),
  EvRoutes.privacyPolicy: (_) => const PrivacyPolicyScreen(),
  EvRoutes.helpSupport: (_) => const HelpSupportScreen(),
};

GoRouter createRouter(
  String initial, {
  List<NavigatorObserver> observers = const [],
}) {
  final screens = buildScreenRoutes();
  return GoRouter(
    initialLocation: initial,
    observers: observers,
    redirect: (context, state) {
      const removedRoutes = {
        EvRoutes.slotBooking,
        EvRoutes.slotBookingUnavailable,
        EvRoutes.myBookings,
        EvRoutes.chargingHistory,
        EvRoutes.milesRewards,
      };
      if (removedRoutes.contains(state.uri.path)) return EvRoutes.homeShell;
      const protectedRoutes = {EvRoutes.profile};
      if (!AppFirebaseOptions.configured ||
          !protectedRoutes.contains(state.uri.path)) {
        return null;
      }
      final user = FirebaseAuth.instance.currentUser;
      if (user?.phoneNumber == null ||
          !user!.providerData.any((p) => p.providerId == 'phone')) {
        return EvRoutes.login;
      }
      return null;
    },
    routes: [
      for (final entry in screens.entries)
        GoRoute(
          path: entry.key,
          name: entry.key,
          pageBuilder: (context, state) {
            final child = entry.value(context);
            if (entry.key == EvRoutes.splash) {
              return NoTransitionPage<void>(key: state.pageKey, child: child);
            }
            return CustomTransitionPage<void>(
              key: state.pageKey,
              name: entry.key,
              child: child,
              transitionDuration: const Duration(milliseconds: 240),
              reverseTransitionDuration: const Duration(milliseconds: 200),
              transitionsBuilder: (context, animation, _, child) {
                if (MediaQuery.disableAnimationsOf(context)) return child;
                final curve = CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOutCubic,
                );
                return FadeTransition(
                  opacity: curve,
                  child: SlideTransition(
                    position: Tween(
                      begin: const Offset(0.035, 0),
                      end: Offset.zero,
                    ).animate(curve),
                    child: child,
                  ),
                );
              },
            );
          },
        ),
    ],
    errorBuilder: (context, state) =>
        const Scaffold(body: Center(child: Text('Page not found'))),
  );
}
