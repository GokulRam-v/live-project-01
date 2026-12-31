import 'package:material_ui/material_ui.dart';

import '../models/charging_station.dart';
import '../view_models/nearby_view_model.dart';
import 'station_details_page.dart';

Route<void> stationDetailsRoute(
  ChargingStation station,
  NearbyViewModel model,
) => PageRouteBuilder<void>(
  pageBuilder: (_, _, _) => StationDetailsPage(station: station, model: model),
  transitionDuration: const Duration(milliseconds: 280),
  reverseTransitionDuration: const Duration(milliseconds: 220),
  transitionsBuilder: (context, animation, _, child) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.10),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  },
);
