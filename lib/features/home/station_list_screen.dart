import 'package:material_ui/material_ui.dart';

import '../../routes.dart';
import '../../state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/ev_components.dart';

class StationListScreen extends StatelessWidget {
  const StationListScreen({super.key, this.onBackToMap});

  final VoidCallback? onBackToMap;

  @override
  Widget build(BuildContext context) {
    final appState = EvAppScope.of(context);
    final stations = appState.filteredStations;

    return Scaffold(
      backgroundColor: EvColors.surface,
      body: EvMobileFrame(
        child: Column(
          children: [
            EvHeader(
              title: 'Nearby Stations',
              subtitle: '${stations.length} stations within 5 km · Indiranagar',
              onBack:
                  onBackToMap ??
                  () {
                    if (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    } else {
                      appState.setMainTab(0);
                    }
                  },
              trailing: InkWell(
                onTap: () => context.push(EvRoutes.stationFilters),
                borderRadius: BorderRadius.circular(EvRadii.full),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: EvColors.primaryContainer,
                    borderRadius: BorderRadius.circular(EvRadii.full),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.tune,
                        size: 16,
                        color: EvColors.onPrimaryContainer,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Filters',
                        style: EvTextStyles.labelMd.copyWith(
                          color: EvColors.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: TextField(
                onChanged: appState.setSearchQuery,
                decoration: InputDecoration(
                  hintText: 'Search area, station, or operator',
                  hintStyle: EvTextStyles.bodyMd.copyWith(
                    color: EvColors.secondaryText,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    size: 20,
                    color: EvColors.secondaryText,
                  ),
                  filled: true,
                  fillColor: EvColors.surfaceContainer,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(EvRadii.md),
                    borderSide: const BorderSide(
                      color: EvColors.outlineVariant,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(EvRadii.md),
                    borderSide: const BorderSide(
                      color: EvColors.outlineVariant,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: stations.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.ev_station_outlined,
                              size: 48,
                              color: EvColors.secondaryText,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No matching stations',
                              style: EvTextStyles.titleMd,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Try adjusting your filters or search query.',
                              style: EvTextStyles.bodySm,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: stations.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final station = stations[index];
                        return EvCard(
                          onTap: () {
                            appState.selectStation(station);
                            context.push(EvRoutes.stationDetails);
                          },
                          child: Column(
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          station.name,
                                          style: EvTextStyles.titleMd,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${station.operatorName} · ${station.distanceKm} km away',
                                          style: EvTextStyles.bodySm,
                                        ),
                                      ],
                                    ),
                                  ),
                                  EvStatusBadge.station(station.status),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.only(top: 10),
                                decoration: const BoxDecoration(
                                  border: Border(
                                    top: BorderSide(
                                      color: EvColors.outlineVariant,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Flexible(
                                      child: Wrap(
                                        spacing: 10,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          Text(
                                            '${station.maxPowerKw} kW ${station.currentType == 'AC' ? 'AC' : 'DC'}',
                                            style: EvTextStyles.labelMd,
                                          ),
                                          Text(
                                            station.primaryConnector,
                                            style: EvTextStyles.bodySm.copyWith(
                                              color: EvColors.onSurfaceVariant,
                                            ),
                                          ),
                                          Text(
                                            '${station.availableConnectors}/${station.totalConnectors} Free',
                                            style: EvTextStyles.bodySm.copyWith(
                                              color: EvColors.onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Row(
                                      children: [
                                        Text(
                                          '₹${station.tariffPerKwh.toInt()}/kWh',
                                          style: EvTextStyles.labelMd.copyWith(
                                            color: EvColors.primary,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          '★ ${station.rating}',
                                          style: EvTextStyles.labelSm,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
