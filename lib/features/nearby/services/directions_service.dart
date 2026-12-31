import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/charging_station.dart';

Future<void> openGoogleDirections(
  BuildContext context,
  ChargingStation station,
) async {
  final url = Uri.https('www.google.com', '/maps/dir/', {
    'api': '1',
    'destination': '${station.latitude},${station.longitude}',
    'travelmode': 'driving',
    'dir_action': 'navigate',
  });
  try {
    if (await launchUrl(url, mode: LaunchMode.externalApplication)) return;
  } catch (_) {}
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Unable to open Google Maps.')),
    );
  }
}
