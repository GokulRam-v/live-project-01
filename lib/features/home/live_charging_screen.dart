// Converted from Payment pages/22_live_charging_session.html
import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../routes.dart';
import '../../state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/ev_components.dart';

class LiveChargingScreen extends StatefulWidget {
  const LiveChargingScreen({super.key, this.embeddedInShell = false});

  final bool embeddedInShell;

  @override
  State<LiveChargingScreen> createState() => _LiveChargingScreenState();
}

class _LiveChargingScreenState extends State<LiveChargingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _boltController;
  Timer? _sessionTimer;

  int _socPercent = 74;
  double _energyKwh = 18.4;
  int _elapsedSeconds = 19 * 60 + 42;
  double _currentCost = 348;

  @override
  void initState() {
    super.initState();
    _boltController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);

    _sessionTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _elapsedSeconds++;
        _energyKwh += 0.016;
        _currentCost += 0.30;
        if (_elapsedSeconds % 12 == 0 && _socPercent < 85) {
          _socPercent++;
        }
      });
    });
  }

  @override
  void dispose() {
    _sessionTimer?.cancel();
    _boltController.dispose();
    super.dispose();
  }

  String _formatElapsed(int seconds) {
    final mins = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  void _stopCharging() {
    _sessionTimer?.cancel();
    final appState = EvAppScope.of(context);
    final mins = _elapsedSeconds ~/ 60;
    final secs = _elapsedSeconds % 60;
    appState.completeChargingSession(
      deliveredKwh: double.parse(_energyKwh.toStringAsFixed(1)),
      durationLabel: '${mins}m ${secs}s',
      finalCost: double.parse(_currentCost.toStringAsFixed(2)),
    );
    if (widget.embeddedInShell) {
      context.push(EvRoutes.chargingCompleted);
    } else {
      context.pushReplacement(EvRoutes.chargingCompleted);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = EvAppScope.of(context);
    final station = appState.selectedStation;
    final conn = appState.selectedConnector;
    final vehicle = appState.selectedVehicle;

    return Scaffold(
      backgroundColor: EvColors.surface,
      body: EvMobileFrame(
        child: Column(
          children: [
            // ── Live Session Header ───────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              decoration: const BoxDecoration(
                color: EvColors.surfaceContainer,
                border: Border(
                  bottom: BorderSide(color: EvColors.outlineVariant),
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: EvColors.brandGreen,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'LIVE SESSION',
                                style: EvTextStyles.labelSm.copyWith(
                                  color: EvColors.primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            station.name,
                            style: EvTextStyles.headlineSm,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    EvStatusBadge(
                      label: '${(conn.maxPowerKw - 1.6).toStringAsFixed(1)} kW',
                      backgroundColor: EvColors.primaryContainer,
                      foregroundColor: EvColors.onPrimaryContainer,
                    ),
                  ],
                ),
              ),
            ),

            // ── Scrollable content ────────────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  16,
                  24,
                  16,
                  widget.embeddedInShell ? 104 : 24,
                ),
                child: Column(
                  children: [
                    // Circular charging ring
                    SizedBox(
                      width: 224,
                      height: 224,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CustomPaint(
                            size: const Size(224, 224),
                            painter: _ChargingRingPainter(
                              progress: _socPercent / 100.0,
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ScaleTransition(
                                scale: Tween(
                                  begin: 1.0,
                                  end: 1.12,
                                ).animate(_boltController),
                                child: const Icon(
                                  Icons.bolt,
                                  size: 28,
                                  color: EvColors.brandGreen,
                                ),
                              ),
                              Text(
                                '$_socPercent%',
                                style: EvTextStyles.displayLg,
                              ),
                              Text(
                                'Target: ${appState.targetSoc}% SOC',
                                style: EvTextStyles.bodySm,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Telemetry metrics
                    Row(
                      children: [
                        Expanded(
                          child: _LiveMetricCard(
                            label: 'Energy',
                            value: '${_energyKwh.toStringAsFixed(1)} kWh',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _LiveMetricCard(
                            label: 'Elapsed',
                            value: _formatElapsed(_elapsedSeconds),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _LiveMetricCard(
                            label: 'Current Cost',
                            value: '₹${_currentCost.round()}',
                            valueColor: EvColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Connector / vehicle detail card
                    EvCard(
                      child: Column(
                        children: [
                          _DetailLine(
                            label: 'Connector',
                            value:
                                '${conn.label} (${conn.maxPowerKw} kW ${conn.currentType})',
                          ),
                          const SizedBox(height: 10),
                          _DetailLine(
                            label: 'Vehicle',
                            value: vehicle.displayName,
                          ),
                          const SizedBox(height: 10),
                          _DetailLine(
                            label: 'Est. Time Remaining',
                            value: '~8 mins',
                            valueColor: EvColors.primary,
                          ),
                        ],
                      ),
                    ),

                    if (widget.embeddedInShell) ...[
                      const SizedBox(height: 16),
                      EvPrimaryButton(
                        label: 'Stop Charging',
                        icon: Icons.stop_circle_outlined,
                        backgroundColor: EvColors.error,
                        foregroundColor: EvColors.onError,
                        onPressed: _stopCharging,
                      ),
                    ],
                  ],
                ),
              ),
            ),

            if (!widget.embeddedInShell)
              EvStickyFooter(
                child: EvPrimaryButton(
                  label: 'Stop Charging',
                  icon: Icons.stop_circle_outlined,
                  backgroundColor: EvColors.error,
                  foregroundColor: EvColors.onError,
                  onPressed: _stopCharging,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ── Circular ring painter ─────────────────────────────────────────────────────
class _ChargingRingPainter extends CustomPainter {
  const _ChargingRingPainter({required this.progress});
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.width / 2) - 14;
    const strokeWidth = 14.0;

    final trackPaint = Paint()
      ..color = EvColors.lightGreen
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final arcPaint = Paint()
      ..color = EvColors.brandGreen
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ChargingRingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

// ── Shared small widgets ──────────────────────────────────────────────────────
class _LiveMetricCard extends StatelessWidget {
  const _LiveMetricCard({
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

class _DetailLine extends StatelessWidget {
  const _DetailLine({
    required this.label,
    required this.value,
    this.valueColor = EvColors.onSurface,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: EvTextStyles.bodySm),
        Flexible(
          child: Text(
            value,
            style: EvTextStyles.labelMd.copyWith(color: valueColor),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}
