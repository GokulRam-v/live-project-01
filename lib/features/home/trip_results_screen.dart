import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../routes.dart';
import '../../state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/ev_components.dart';

class TripResultsScreen extends StatelessWidget {
  const TripResultsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = EvAppScope.of(context);
    final originShort = appState.tripOrigin.split(',').last.trim();
    final destShort = appState.tripDestination.split(',').first.trim();

    return Scaffold(
      backgroundColor: EvColors.surface,
      body: EvMobileFrame(
        child: Column(
          children: [
            EvHeader(
              title: '$originShort → $destShort',
              subtitle: '346 km · 6h 15m total · 1 Charging Stop',
              onBack: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    height: 176,
                    decoration: BoxDecoration(
                      color: EvColors.mapCanvas,
                      borderRadius: BorderRadius.circular(EvRadii.lg),
                      border: Border.all(color: EvColors.outlineVariant),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: CustomPaint(painter: _RoutePreviewPainter()),
                        ),
                        Positioned(
                          bottom: 10,
                          left: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: EvColors.surfaceContainer,
                              borderRadius: BorderRadius.circular(EvRadii.full),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x140F172A),
                                  blurRadius: 6,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.bolt,
                                  size: 15,
                                  color: EvColors.primary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Vellore Highway Hub (182 km)',
                                  style: EvTextStyles.labelSm,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Row(
                    children: [
                      Expanded(
                        child: _TripStatCard(
                          label: 'Travel Time',
                          value: '6h 15m',
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: _TripStatCard(
                          label: 'Est. Energy',
                          value: '48.2 kWh',
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: _TripStatCard(
                          label: 'Est. Cost',
                          value: '₹540',
                          valueColor: EvColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  EvCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Recommended Charging Stop',
                          style: EvTextStyles.titleMd,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: const BoxDecoration(
                                color: EvColors.lightGreen,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.ev_station,
                                size: 20,
                                color: EvColors.primary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Zeon Vellore Highway Hub',
                                    style: EvTextStyles.titleMd,
                                  ),
                                  Text(
                                    'Arrive 22% → Charge to 80% · 60 kW CCS2',
                                    style: EvTextStyles.bodySm,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: EvColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(EvRadii.md),
                          ),
                          child: Row(
                            children: [
                              const Expanded(
                                child: _StopMetric(
                                  label: 'Charge Time',
                                  value: '28 mins',
                                ),
                              ),
                              const Expanded(
                                child: _StopMetric(
                                  label: 'Energy',
                                  value: '24.5 kWh',
                                ),
                              ),
                              Expanded(
                                child: _StopMetric(
                                  label: 'Cost',
                                  value: '₹540',
                                  valueColor: EvColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            EvStickyFooter(
              child: Row(
                children: [
                  Expanded(
                    child: EvSecondaryButton(
                      label: 'View on Map',
                      icon: Icons.map,
                      onPressed: () {
                        appState.setMainTab(0);
                        context.go(EvRoutes.homeShell);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: EvPrimaryButton(
                      label: 'Start Trip',
                      icon: Icons.navigation,
                      onPressed: () {
                        appState.setMainTab(0);
                        context.go(EvRoutes.homeShell);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Turn-by-turn trip guidance started'),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TripStatCard extends StatelessWidget {
  const _TripStatCard({
    required this.label,
    required this.value,
    this.valueColor = EvColors.onSurface,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return EvCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Text(
            label,
            style: EvTextStyles.labelSm.copyWith(color: EvColors.secondaryText),
          ),
          const SizedBox(height: 2),
          Text(value, style: EvTextStyles.titleMd.copyWith(color: valueColor)),
        ],
      ),
    );
  }
}

class _StopMetric extends StatelessWidget {
  const _StopMetric({
    required this.label,
    required this.value,
    this.valueColor = EvColors.onSurface,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: EvTextStyles.labelSm.copyWith(
            color: EvColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(value, style: EvTextStyles.labelMd.copyWith(color: valueColor)),
      ],
    );
  }
}

class _RoutePreviewPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * 0.10, size.height * 0.77)
      ..quadraticBezierTo(
        size.width * 0.32,
        size.height * 0.60,
        size.width * 0.50,
        size.height * 0.49,
      )
      ..quadraticBezierTo(
        size.width * 0.68,
        size.height * 0.37,
        size.width * 0.90,
        size.height * 0.25,
      );

    final dashPaint = Paint()
      ..color = EvColors.brandGreen
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;

    final metrics = path.computeMetrics();
    for (final metric in metrics) {
      double dist = 0;
      while (dist < metric.length) {
        final next = (dist + 10).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(dist, next), dashPaint);
        dist += 18;
      }
    }

    void drawMarker(Offset pos, Color fill, double r) {
      canvas.drawCircle(pos, r, Paint()..color = fill);
      canvas.drawCircle(
        pos,
        r,
        Paint()
          ..color = ui.Color(0xFFFFFFFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }

    drawMarker(
      Offset(size.width * 0.10, size.height * 0.77),
      EvColors.primary,
      8,
    );
    drawMarker(
      Offset(size.width * 0.50, size.height * 0.49),
      EvColors.accentGreen,
      10,
    );
    drawMarker(
      Offset(size.width * 0.90, size.height * 0.25),
      EvColors.error,
      8,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
