import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/charging_station.dart';
import '../services/directions_service.dart';

class StationSheet extends StatefulWidget {
  const StationSheet({
    super.key,
    required this.station,
    required this.fetchedAt,
    this.originLatitude,
    this.originLongitude,
  });
  final ChargingStation station;
  final DateTime? fetchedAt;
  final double? originLatitude, originLongitude;

  @override
  State<StationSheet> createState() => _StationSheetState();
}

class _StationSheetState extends State<StationSheet> {
  final _energy = TextEditingController();
  double? _kwh;

  @override
  void dispose() {
    _energy.dispose();
    super.dispose();
  }

  String _date(DateTime? date) => date == null
      ? 'Unknown'
      : MaterialLocalizations.of(context).formatMediumDate(date.toLocal());

  Future<void> _open(Uri uri) async {
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } catch (_) {}
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Unable to open link.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final station = widget.station;
    final rate = station.rupeesPerKwh;
    final fetched = widget.fetchedAt?.toLocal();
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          24 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              station.name,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(station.address),
            const Divider(height: 28),
            Text('Distance · ${station.distanceKm.toStringAsFixed(1)} km'),
            Text('Operator · ${station.operatorName}'),
            Text(
              'Connections · ${station.connectionCount?.toString() ?? 'Unknown'}',
            ),
            Text(
              'Connectors · ${station.connectorTypes.isEmpty ? 'Unknown' : station.connectorTypes.join(', ')}',
            ),
            if (station.level != null)
              Text('Charging level · ${station.level}'),
            const Divider(height: 28),
            Text(
              'Reported usage cost',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              station.usageCost ??
                  'No tariff reported. Check with the operator.',
            ),
            if (rate != null) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _energy,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Energy to charge (kWh)',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) => setState(() {
                  final parsed = double.tryParse(value);
                  _kwh = parsed != null && parsed.isFinite && parsed >= 0
                      ? parsed
                      : null;
                }),
              ),
              if (_kwh != null)
                Text(
                  'Estimated energy cost: ₹${(rate * _kwh!).toStringAsFixed(2)}',
                ),
              const Text(
                'Estimate excludes parking, session fees and taxes. Confirm with the operator.',
              ),
            ],
            const SizedBox(height: 8),
            Text('Last verified: ${_date(station.lastVerified)}'),
            Text(
              'Fetched: ${_date(fetched)} ${fetched == null ? '' : TimeOfDay.fromDateTime(fetched).format(context)}',
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => openGoogleDirections(context, station),
              icon: const Icon(Icons.directions),
              label: const Text('Directions'),
            ),
            TextButton(
              onPressed: () => _open(
                Uri.https(
                  'openchargemap.org',
                  '/site/poi/details/${station.id}',
                ),
              ),
              child: Text('Data · ${station.provider} · Open Charge Map'),
            ),
            if (station.license != null)
              Text(
                station.license!,
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
      ),
    );
  }
}
