import 'package:material_ui/material_ui.dart';

import '../../state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/ev_components.dart';

class SlotBookingUnavailableScreen extends StatelessWidget {
  const SlotBookingUnavailableScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final station = EvAppScope.of(context).selectedStation;

    return Scaffold(
      backgroundColor: EvColors.surface,
      body: EvMobileFrame(
        child: Column(
          children: [
            EvHeader(
              title: 'Book a Charging Slot',
              subtitle: station.name,
              onBack: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: EvCard(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 68,
                          height: 68,
                          decoration: const BoxDecoration(
                            color: EvColors.warningContainer,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.event_busy,
                            size: 34,
                            color: EvColors.onWarningContainer,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'Booking Not Available',
                          textAlign: TextAlign.center,
                          style: EvTextStyles.headlineSm,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Advance slot reservations are temporarily unavailable at ${station.name}. Walk-in charging remains open on a first-come, first-served basis.',
                          textAlign: TextAlign.center,
                          style: EvTextStyles.bodyMd.copyWith(
                            color: EvColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 20),
                        EvPrimaryButton(
                          label: 'Back to Station Details',
                          icon: Icons.arrow_back,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
