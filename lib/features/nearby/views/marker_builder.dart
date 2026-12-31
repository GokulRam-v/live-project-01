import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' show LatLng;

import '../models/charging_station.dart';

class StationMarkerBuilder {
  const StationMarkerBuilder();

  static Color colorFor(ChargingStation station, bool selected) {
    if (selected) return const Color(0xff7044ce);
    final status = station.status?.toLowerCase() ?? '';
    if (status.contains('busy') || status.contains('occupied')) {
      return const Color(0xffb66a09);
    }
    if (station.operational == true) return const Color(0xff087746);
    if (station.operational == false) return const Color(0xffc13c35);
    return const Color(0xff69747f);
  }

  List<Marker> build(
    List<ChargingStation> stations,
    String? selectedId,
    ValueChanged<ChargingStation> onTap, {
    double zoom = 13,
    void Function(LatLng, List<ChargingStation>)? onClusterTap,
  }) {
    final groups = <(int, int), List<ChargingStation>>{};
    final singles = <ChargingStation>[];
    final world = 256 * math.pow(2, zoom.floor()).toDouble();
    const cell = 72.0;
    for (final station in stations) {
      if (station.id.toString() == selectedId) {
        singles.add(station);
        continue;
      }
      final lat = station.latitude.clamp(-85.0511, 85.0511) * math.pi / 180;
      final x = (station.longitude + 180) / 360 * world;
      final y =
          (1 - math.log(math.tan(lat) + 1 / math.cos(lat)) / math.pi) /
          2 *
          world;
      groups
          .putIfAbsent(((x / cell).floor(), (y / cell).floor()), () => [])
          .add(station);
    }
    final clusters = <Marker>[];
    for (final entry in groups.entries) {
      final group = entry.value;
      if (group.length == 1) {
        singles.add(group.first);
        continue;
      }
      final center = LatLng(
        group.fold<double>(0, (sum, s) => sum + s.latitude) / group.length,
        group.fold<double>(0, (sum, s) => sum + s.longitude) / group.length,
      );
      clusters.add(
        Marker(
          key: ValueKey('cluster-${entry.key}'),
          point: center,
          width: 44,
          height: 44,
          child: Semantics(
            button: true,
            label: '${group.length} charging stations. Zoom in.',
            child: GestureDetector(
              onTap: () => onClusterTap?.call(center, group),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0xff087746),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: Center(
                  child: Text(
                    '${group.length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
    return [
      ...clusters,
      for (final station in singles)
        Marker(
          key: ValueKey(station.id),
          point: LatLng(station.latitude, station.longitude),
          width: 44,
          height: 48,
          child: Semantics(
            button: true,
            label: station.name,
            child: GestureDetector(
              onTap: () => onTap(station),
              child: _PinVisual(
                color: colorFor(station, selectedId == station.id.toString()),
                selected: selectedId == station.id.toString(),
              ),
            ),
          ),
        ),
    ];
  }
}

class _PinVisual extends StatelessWidget {
  const _PinVisual({required this.color, required this.selected});
  final Color color;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final pin = CustomPaint(
      painter: _PinPainter(color),
      child: const Padding(
        padding: EdgeInsets.only(bottom: 9),
        child: Icon(Icons.bolt, color: Colors.white, size: 23),
      ),
    );
    if (!selected || MediaQuery.disableAnimationsOf(context)) return pin;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.88, end: 1.12),
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutBack,
      child: pin,
      builder: (_, scale, child) => Transform.scale(scale: scale, child: child),
    );
  }
}

class _PinPainter extends CustomPainter {
  const _PinPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    final path = Path()
      ..moveTo(x, size.height - 2)
      ..cubicTo(x - 5, 37, 5, 26, 5, 18)
      ..cubicTo(5, -1, size.width - 5, -1, size.width - 5, 18)
      ..cubicTo(size.width - 5, 26, x + 5, 37, x, size.height - 2)
      ..close();
    canvas.drawShadow(path, Colors.black, 3, false);
    canvas.drawPath(path, Paint()..color = Colors.white);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_PinPainter oldDelegate) => oldDelegate.color != color;
}
