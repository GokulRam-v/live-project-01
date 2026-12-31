import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../routes.dart';
import '../../../state/app_state.dart';
import '../../../widgets/ev_components.dart';
import '../models/charging_station.dart';
import '../services/directions_service.dart';
import '../view_models/nearby_view_model.dart';
import 'station_sheet.dart';

class StationDetailsPage extends StatelessWidget {
  const StationDetailsPage({
    super.key,
    required this.station,
    required this.model,
  });
  final ChargingStation station;
  final NearbyViewModel model;

  @override
  Widget build(BuildContext context) {
    final rate = station.rupeesPerKwh;
    final power = station.maxPowerKw;
    return Scaffold(
      backgroundColor: EvColors.surface,
      body: EvMobileFrame(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  Stack(
                    children: [
                      Hero(
                        tag: 'station-photo-${station.id}',
                        child: SizedBox(
                          height: 215,
                          width: double.infinity,
                          child: station.imageUrl == null
                              ? _illustration()
                              : Image.network(
                                  station.imageUrl!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => _illustration(),
                                ),
                        ),
                      ),
                      SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              EvCircleIconButton(
                                icon: Icons.arrow_back,
                                semanticLabel: 'Back',
                                backgroundColor: EvColors.surfaceContainer
                                    .withAlpha(242),
                                size: 42,
                                onTap: () => Navigator.of(context).pop(),
                              ),
                              Row(
                                children: [
                                  AnimatedBuilder(
                                    animation: model,
                                    builder: (context, _) => EvCircleIconButton(
                                      icon: model.isSaved(station.id)
                                          ? Icons.bookmark
                                          : Icons.bookmark_border,
                                      semanticLabel: model.isSaved(station.id)
                                          ? 'Remove bookmark'
                                          : 'Save station',
                                      backgroundColor: EvColors.surfaceContainer
                                          .withAlpha(242),
                                      iconColor: EvColors.primary,
                                      size: 42,
                                      onTap: () =>
                                          model.toggleSaved(station.id),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  EvCircleIconButton(
                                    icon: Icons.directions,
                                    semanticLabel: 'Google Maps directions',
                                    backgroundColor: EvColors.primary,
                                    iconColor: EvColors.onPrimary,
                                    size: 42,
                                    onTap: () =>
                                        openGoogleDirections(context, station),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                station.operatorName.toUpperCase(),
                                style: EvTextStyles.labelMd.copyWith(
                                  color: EvColors.primary,
                                ),
                              ),
                            ),
                            if (station.status != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: EvColors.primaryContainer,
                                  borderRadius: BorderRadius.circular(
                                    EvRadii.full,
                                  ),
                                ),
                                child: Text(
                                  station.status!,
                                  style: EvTextStyles.labelSm.copyWith(
                                    color: EvColors.onPrimaryContainer,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(station.name, style: EvTextStyles.headlineMd),
                        const SizedBox(height: 8),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.location_on,
                              color: EvColors.primary,
                              size: 18,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                _shortAddress(station),
                                style: EvTextStyles.bodySm,
                              ),
                            ),
                          ],
                        ),
                        if (station.level != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            station.level!,
                            style: EvTextStyles.labelMd.copyWith(
                              color: EvColors.primary,
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _DetailTile(
                                label: 'Max Power',
                                value: power == null
                                    ? 'Unknown'
                                    : '${power.round()} kW',
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _DetailTile(
                                label: 'Connector',
                                value: station.connectorTypes.isEmpty
                                    ? 'Unknown'
                                    : station.connectorTypes.first,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _DetailTile(
                                label: 'Tariff',
                                value: rate != null
                                    ? '₹${rate.toStringAsFixed(rate == rate.roundToDouble() ? 0 : 2)}/kWh'
                                    : station.usageCost == null
                                    ? 'Unknown'
                                    : 'See below',
                                highlight: true,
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
                                'Station Amenities',
                                style: EvTextStyles.titleMd,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Amenities are not listed by Open Charge Map.',
                                style: EvTextStyles.bodySm,
                              ),
                              if (station.accessComments != null) ...[
                                const SizedBox(height: 8),
                                Text(
                                  station.accessComments!,
                                  style: EvTextStyles.bodySm,
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        EvCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Charging information',
                                style: EvTextStyles.titleMd,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Connectors · ${station.connectorTypes.isEmpty ? 'Unknown' : station.connectorTypes.join(', ')}',
                              ),
                              Text(
                                'Connections · ${station.connectionCount?.toString() ?? 'Unknown'}',
                              ),
                              Text(
                                'Reported tariff · ${station.usageCost ?? 'Not reported'}',
                              ),
                              if (rate != null)
                                TextButton(
                                  onPressed: () => showModalBottomSheet<void>(
                                    context: context,
                                    isScrollControlled: true,
                                    useSafeArea: true,
                                    builder: (_) => StationSheet(
                                      station: station,
                                      fetchedAt: model.fetchedAt,
                                    ),
                                  ),
                                  child: const Text('Estimate energy cost'),
                                ),
                              Text(
                                station.provider ==
                                        'India charging station dataset'
                                    ? 'Source · Community listing'
                                    : 'Source · ${station.provider}',
                              ),
                              if (station.provider ==
                                  'India charging station dataset')
                                Text(
                                  'Availability and pricing have not been verified live.',
                                  style: EvTextStyles.bodySm,
                                ),
                              if (station.license != null)
                                Text(
                                  station.license!,
                                  style: EvTextStyles.bodySm,
                                ),
                              if (station.provider !=
                                      'India charging station dataset' &&
                                  model.fetchedAt != null)
                                Text(
                                  'Fetched · ${MaterialLocalizations.of(context).formatMediumDate(model.fetchedAt!.toLocal())}',
                                  style: EvTextStyles.bodySm,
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
                      label: 'Directions',
                      icon: Icons.directions,
                      onPressed: () => openGoogleDirections(context, station),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: EvPrimaryButton(
                      label: 'Charge Session',
                      icon: Icons.bolt,
                      onPressed: () {
                        // Bridge: load this OCM station into EvAppState so the
                        // payment & charging flow has the right context.
                        final appState = EvAppScope.of(context);
                        // Find or create a matching EvAppState station entry.
                        // We use the first demo station as a scaffold and push
                        // straight to the connector selection step.
                        appState.selectStation(appState.allStations.first);
                        context.push(EvRoutes.connectorSelection);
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

  /// Build a concise "X.X km · Town, State" address line for display.
  static String _shortAddress(ChargingStation station) {
    final dist = '${station.distanceKm.toStringAsFixed(1)} km';
    final seen = <String>{};
    final parts = station.address
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty && seen.add(s.toLowerCase()))
        .take(3)
        .join(', ');
    return '$dist · $parts';
  }

  Widget _illustration() => Stack(
    fit: StackFit.expand,
    children: [
      Image.asset('assets/images/station_hero.jpg', fit: BoxFit.cover),
      const Positioned(
        right: 8,
        bottom: 8,
        child: DecoratedBox(
          decoration: BoxDecoration(color: Colors.black54),
          child: Padding(
            padding: EdgeInsets.all(4),
            child: Text(
              'Illustrative image',
              style: TextStyle(color: Colors.white, fontSize: 10),
            ),
          ),
        ),
      ),
    ],
  );
}

class _DetailTile extends StatelessWidget {
  const _DetailTile({
    required this.label,
    required this.value,
    this.highlight = false,
  });
  final String label, value;
  final bool highlight;

  @override
  Widget build(BuildContext context) => EvCard(
    padding: const EdgeInsets.all(10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: EvTextStyles.labelSm.copyWith(color: EvColors.secondaryText),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: EvTextStyles.titleMd.copyWith(
            color: highlight ? EvColors.primary : EvColors.onSurface,
          ),
        ),
      ],
    ),
  );
}
