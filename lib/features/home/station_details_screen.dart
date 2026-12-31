import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../routes.dart';
import '../../state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/ev_components.dart';

class StationDetailsScreen extends StatelessWidget {
  const StationDetailsScreen({super.key});

  Future<void> _directions(BuildContext context, String destination) async {
    final url = Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': destination,
      'travelmode': 'driving',
    });
    try {
      final opened = await launchUrl(url, mode: LaunchMode.externalApplication);
      if (!opened && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to open Google Maps.')),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to open Google Maps.')),
        );
      }
    }
  }

  static const _amenityIcons = <String, IconData>{
    'Restroom': Icons.wc,
    'Food': Icons.restaurant,
    'Café': Icons.local_cafe,
    'Wi-Fi': Icons.wifi,
    'Parking': Icons.local_parking,
    'Lounge': Icons.weekend,
  };

  @override
  Widget build(BuildContext context) {
    final appState = EvAppScope.of(context);
    final station = appState.selectedStation;
    final isSaved = appState.isBookmarked(station.id);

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
                      Image.asset(
                        'assets/images/station_hero.jpg',
                        height: 215,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          height: 215,
                          color: EvColors.primaryContainer,
                          child: const Icon(
                            Icons.ev_station,
                            size: 64,
                            color: EvColors.primary,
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
                                backgroundColor: EvColors.surfaceContainer
                                    .withAlpha(242),
                                borderColor: EvColors.outlineVariant,
                                semanticLabel: 'Back',
                                onTap: () => Navigator.of(context).pop(),
                              ),
                              Row(
                                children: [
                                  EvCircleIconButton(
                                    icon: isSaved
                                        ? Icons.bookmark
                                        : Icons.bookmark_border,
                                    backgroundColor: isSaved
                                        ? EvColors.primaryContainer
                                        : EvColors.surfaceContainer.withAlpha(
                                            242,
                                          ),
                                    iconColor: EvColors.primary,
                                    borderColor: isSaved
                                        ? EvColors.primary
                                        : EvColors.outlineVariant,
                                    semanticLabel: 'Save station',
                                    onTap: () =>
                                        appState.toggleBookmark(station.id),
                                  ),
                                  const SizedBox(width: 8),
                                  EvCircleIconButton(
                                    icon: Icons.directions,
                                    backgroundColor: EvColors.primary,
                                    iconColor: EvColors.onPrimary,
                                    semanticLabel: 'Navigate',
                                    onTap: () => _directions(
                                      context,
                                      '${station.name}, ${station.address}, Bengaluru',
                                    ),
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
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    station.name.toUpperCase(),
                                    style: EvTextStyles.labelSm.copyWith(
                                      color: EvColors.primary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    station.hubTitle,
                                    style: EvTextStyles.headlineMd,
                                  ),
                                ],
                              ),
                            ),
                            EvStatusBadge.station(station.status),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 12,
                          runSpacing: 4,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.location_on,
                                  size: 16,
                                  color: EvColors.primary,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    '${station.distanceKm} km · ${station.address}',
                                    style: EvTextStyles.bodySm,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.star,
                                  size: 16,
                                  color: Color(0xFFFACC15),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${station.rating} (${station.reviewCount})',
                                  style: EvTextStyles.labelMd,
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(
                              Icons.schedule,
                              size: 16,
                              color: EvColors.primary,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                '${station.open24x7 ? 'Open 24 Hours' : '06:00 AM – 11:00 PM'} · ${station.uptimePercent}% Uptime',
                                style: EvTextStyles.labelMd.copyWith(
                                  color: EvColors.primary,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _TelemetryBox(
                                label: 'Max Power',
                                value:
                                    '${station.maxPowerKw} kW ${station.currentType == 'AC' ? 'AC' : 'DC'}',
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _TelemetryBox(
                                label: 'Connector',
                                value: station.primaryConnector,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _TelemetryBox(
                                label: 'Tariff',
                                value: '₹${station.tariffPerKwh.toInt()}/kWh',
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
                                'Station Amenities',
                                style: EvTextStyles.titleMd,
                              ),
                              const SizedBox(height: 12),
                              GridView.count(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                crossAxisCount: 3,
                                childAspectRatio: 2.6,
                                crossAxisSpacing: 8,
                                mainAxisSpacing: 8,
                                children: station.amenities.map((amenity) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: EvColors.surfaceContainerLow,
                                      borderRadius: BorderRadius.circular(
                                        EvRadii.md,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          _amenityIcons[amenity] ??
                                              Icons.check_circle_outline,
                                          size: 17,
                                          color: EvColors.primary,
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            amenity,
                                            style: EvTextStyles.bodySm.copyWith(
                                              color: EvColors.onSurface,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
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
              child: EvPrimaryButton(
                label: 'Charge Session',
                icon: Icons.bolt,
                onPressed: () => context.push(EvRoutes.connectorSelection),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TelemetryBox extends StatelessWidget {
  const _TelemetryBox({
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
        crossAxisAlignment: CrossAxisAlignment.start,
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
