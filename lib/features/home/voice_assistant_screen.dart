import 'package:material_ui/material_ui.dart';

import '../../routes.dart';
import '../../state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/ev_components.dart';

class VoiceAssistantScreen extends StatefulWidget {
  const VoiceAssistantScreen({super.key});

  @override
  State<VoiceAssistantScreen> createState() => _VoiceAssistantScreenState();
}

class _VoiceAssistantScreenState extends State<VoiceAssistantScreen>
    with SingleTickerProviderStateMixin {
  String _lang = 'hi';
  bool _listening = true;
  late final AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = EvAppScope.of(context);
    final matches = appState.allStations.take(2).toList();
    final speechText = _lang == 'hi'
        ? '“पास में fast charging station कहाँ है?”'
        : '“Find a compatible charger with a café nearby.”';

    return Scaffold(
      backgroundColor: EvColors.surface,
      body: EvMobileFrame(
        child: Column(
          children: [
            EvHeader(
              title: 'Voice Assistant',
              backIcon: Icons.close,
              onBack: () => Navigator.of(context).pop(),
              trailing: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: EvColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(EvRadii.full),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _LangButton(
                      label: 'हिंदी',
                      selected: _lang == 'hi',
                      onTap: () => setState(() => _lang = 'hi'),
                    ),
                    _LangButton(
                      label: 'English',
                      selected: _lang == 'en',
                      onTap: () => setState(() => _lang = 'en'),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const SizedBox(height: 8),
                  Center(
                    child: GestureDetector(
                      onTap: () => setState(() => _listening = !_listening),
                      child: SizedBox(
                        width: 96,
                        height: 96,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            if (_listening)
                              AnimatedBuilder(
                                animation: _waveController,
                                builder: (_, _) {
                                  return Transform.scale(
                                    scale: 1.0 + (_waveController.value * 0.25),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: EvColors.lightGreen.withValues(
                                          alpha:
                                              0.9 - _waveController.value * 0.5,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            Container(
                              width: 78,
                              height: 78,
                              decoration: const BoxDecoration(
                                color: EvColors.primary,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Color(0x2815803D),
                                    blurRadius: 16,
                                    offset: Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Icon(
                                _listening ? Icons.mic : Icons.mic_off,
                                size: 34,
                                color: EvColors.onPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 32,
                    child: AnimatedBuilder(
                      animation: _waveController,
                      builder: (_, _) {
                        const phases = [0.1, 0.35, 0.6, 0.85, 0.4];
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(phases.length, (i) {
                            final v = _listening
                                ? 0.35 +
                                      0.65 *
                                          ((_waveController.value + phases[i]) %
                                              1.0)
                                : 0.35;
                            return Container(
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              width: 6,
                              height: 28 * v,
                              decoration: BoxDecoration(
                                color: EvColors.brandGreen,
                                borderRadius: BorderRadius.circular(
                                  EvRadii.full,
                                ),
                              ),
                            );
                          }),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  EvCard(
                    child: Column(
                      children: [
                        Text(
                          'RECOGNISED SPEECH',
                          style: EvTextStyles.labelSm.copyWith(
                            color: EvColors.primary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          speechText,
                          textAlign: TextAlign.center,
                          style: EvTextStyles.titleMd,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Best Matching Nearby Chargers',
                    style: EvTextStyles.labelMd.copyWith(
                      color: EvColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...matches.map((s) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: EvCard(
                        padding: const EdgeInsets.all(14),
                        onTap: () {
                          appState.selectStation(s);
                          context.push(EvRoutes.stationDetails);
                        },
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(s.name, style: EvTextStyles.titleMd),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${s.distanceKm} km · ${s.maxPowerKw} kW ${s.currentType == 'AC' ? 'AC' : 'DC'} · ${s.amenities.contains('Café') ? 'Café available' : '${s.availableConnectors}/${s.totalConnectors} Free'}',
                                    style: EvTextStyles.bodySm,
                                  ),
                                ],
                              ),
                            ),
                            EvStatusBadge.station(s.status),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
              child: SafeArea(
                top: false,
                child: Text(
                  'Tap हिंदी or English above to switch voice recognition',
                  textAlign: TextAlign.center,
                  style: EvTextStyles.bodySm,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LangButton extends StatelessWidget {
  const _LangButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? EvColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(EvRadii.full),
        ),
        child: Text(
          label,
          style: EvTextStyles.labelSm.copyWith(
            color: selected ? EvColors.onPrimary : EvColors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
