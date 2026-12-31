export 'package:go_router/go_router.dart';

abstract final class EvRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String otpVerification = '/otp-verification';
  static const String vehicleSetup = '/vehicle-setup';
  static const String homeShell = '/home';
  static const String stationList = '/stations';
  static const String stationFilters = '/filters';
  static const String stationDetails = '/station-details';
  static const String connectorSelection = '/connector-selection';
  static const String chargingMode = '/charging-mode';
  static const String chargingTarget = '/charging-target';
  static const String reviewStart = '/review-start';
  static const String paymentPreAuth = '/payment-pre-auth';
  static const String paymentPreAuthFailed = '/payment-pre-auth-failed';
  static const String liveCharging = '/live-charging';
  static const String chargingCompleted = '/charging-completed';
  static const String slotBooking = '/slot-booking';
  static const String slotBookingUnavailable = '/slot-booking-unavailable';
  static const String myBookings = '/my-bookings';
  static const String chargingHistory = '/charging-history';
  static const String milesRewards = '/miles-rewards';
  static const String wallet = '/wallet';
  static const String tripPlanner = '/trip-planner';
  static const String tripResults = '/trip-results';
  static const String voiceAssistant = '/voice-assistant';
  static const String more = '/more';
  static const String notifications = '/notifications';
  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String privacyPolicy = '/privacy-policy';
  static const String helpSupport = '/help-support';
}
