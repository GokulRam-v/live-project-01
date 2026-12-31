import 'package:material_ui/material_ui.dart';

import '../../routes.dart';
import '../../state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/ev_components.dart';
import '../nearby/views/map_screen.dart';
import '../nearby/services/api_service.dart';
import '../nearby/services/location_service.dart';
import '../nearby/view_models/nearby_view_model.dart';
import '../nearby/views/nearby_station_list.dart';
import 'live_charging_screen.dart';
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
    final sessionActive = appState.isSessionActive;

    final pages = [
      MapScreen(model: _nearby, onOpenList: () => appState.setMainTab(1)),
      NearbyStationList(model: _nearby, onBack: () => appState.setMainTab(0)),
      const TripPlannerScreen(),
      const MoreScreen(),
      // Tab 4 — Live Session
      sessionActive
          ? const LiveChargingScreen(embeddedInShell: true)
          : _NoSessionPlaceholder(
              onStartSession: () => context.push(EvRoutes.stationDetails),
            ),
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
        sessionActive: sessionActive,
      ),
    );
  }
}

// ── "No Session" placeholder shown when no live session is running ────────────
class _NoSessionPlaceholder extends StatelessWidget {
  const _NoSessionPlaceholder({required this.onStartSession});

  final VoidCallback onStartSession;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EvColors.surface,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(
                  color: EvColors.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.bolt_outlined,
                  size: 40,
                  color: EvColors.primary,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'No Active Session',
                style: EvTextStyles.headlineSm,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'You don\'t have a live charging session running.\nTap a station and start charging to see it here.',
                style: EvTextStyles.bodyMd.copyWith(
                  color: EvColors.secondaryText,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),
              EvPrimaryButton(
                label: 'Start a Session',
                icon: Icons.ev_station,
                onPressed: onStartSession,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
