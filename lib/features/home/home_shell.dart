import 'package:material_ui/material_ui.dart';

import '../../state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/ev_components.dart';
import '../nearby/views/map_screen.dart';
import '../nearby/services/api_service.dart';
import '../nearby/services/location_service.dart';
import '../nearby/view_models/nearby_view_model.dart';
import '../nearby/views/nearby_station_list.dart';
import 'more_screen.dart';
import 'trip_planner_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late final _nearby = NearbyViewModel(
    ApiService(apiKey: MapScreen.ocmKey),
    LocationService(),
  );

  @override
  void dispose() {
    _nearby.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = EvAppScope.of(context);
    final idx = appState.mainTabIndex;

    final pages = [
      MapScreen(model: _nearby, onOpenList: () => appState.setMainTab(1)),
      NearbyStationList(model: _nearby, onBack: () => appState.setMainTab(0)),
      const TripPlannerScreen(),
      const MoreScreen(),
    ];

    return Scaffold(
      backgroundColor: EvColors.surface,
      body: EvMobileFrame(
        child: Stack(
          children: [
            Positioned.fill(
              child: IndexedStack(
                index: idx,
                children: [
                  for (var i = 0; i < pages.length; i++)
                    AnimatedSlide(
                      offset: idx == i ? Offset.zero : const Offset(0, 0.012),
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      child: AnimatedOpacity(
                        opacity: idx == i ? 1 : 0,
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 200),
                        curve: Curves.easeOut,
                        child: pages[i],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: EvBottomNavBar(
        currentIndex: idx,
        onTap: appState.setMainTab,
      ),
    );
  }
}
