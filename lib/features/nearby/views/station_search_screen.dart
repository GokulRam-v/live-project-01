import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../widgets/ev_components.dart';
import '../models/charging_station.dart';

class StationSearchSelection {
  const StationSearchSelection.station(this.station) : location = null;
  const StationSearchSelection.location(this.location) : station = null;
  const StationSearchSelection.currentLocation()
    : station = null,
      location = null;

  final ChargingStation? station;
  final String? location;
}

class StationSearchScreen extends StatefulWidget {
  const StationSearchScreen({
    super.key,
    required this.stations,
    this.initialQuery = '',
    this.recentSearches = const [],
  });

  final List<ChargingStation> stations;
  final String initialQuery;
  final List<String> recentSearches;

  @override
  State<StationSearchScreen> createState() => _StationSearchScreenState();
}

class _StationSearchScreenState extends State<StationSearchScreen> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _query = widget.initialQuery;
    _controller.text = widget.initialQuery;
    _controller.selection = TextSelection.collapsed(
      offset: _controller.text.length,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _selectLocation(String location) {
    Navigator.of(context).pop(StationSearchSelection.location(location));
  }

  @override
  Widget build(BuildContext context) {
    final query = _query.trim().toLowerCase();
    final matches = widget.stations
        .where((station) {
          if (query.isEmpty) return true;
          return '${station.name} ${station.address} ${station.operatorName}'
              .toLowerCase()
              .contains(query);
        })
        .take(query.isEmpty ? 8 : 20)
        .toList(growable: false);

    return Scaffold(
      backgroundColor: EvColors.surface,
      body: EvMobileFrame(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Row(
                  children: [
                    EvCircleIconButton(
                      icon: Icons.arrow_back,
                      semanticLabel: 'Back to map',
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Find a charger',
                        style: EvTextStyles.headlineSm,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  autofocus: true,
                  textInputAction: TextInputAction.search,
                  onChanged: (value) => setState(() => _query = value),
                  onSubmitted: (value) {
                    if (value.trim().isNotEmpty) _selectLocation(value.trim());
                  },
                  decoration: InputDecoration(
                    hintText: 'Search chargers, areas, or cities',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            onPressed: () {
                              _controller.clear();
                              setState(() => _query = '');
                              _focusNode.requestFocus();
                            },
                            icon: const Icon(Icons.close),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Material(
                  color: EvColors.primaryContainer,
                  borderRadius: BorderRadius.circular(EvRadii.md),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(EvRadii.md),
                    onTap: () => Navigator.of(context)
                        .pop(const StationSearchSelection.currentLocation()),
                    child: const Padding(
                      padding: EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Icon(Icons.my_location, color: EvColors.primary),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Use my current location',
                              style: EvTextStyles.labelLg,
                            ),
                          ),
                          Icon(Icons.chevron_right, color: EvColors.primary),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: ListView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                  children: [
                    if (query.isEmpty && widget.recentSearches.isNotEmpty) ...[
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Recent searches',
                              style: EvTextStyles.titleMd,
                            ),
                          ),
                        ],
                      ),
                      for (final recent in widget.recentSearches)
                        _SearchTile(
                          icon: Icons.history,
                          title: recent,
                          subtitle: 'Search this place again',
                          onTap: () => _selectLocation(recent),
                        ),
                      const SizedBox(height: 12),
                    ],
                    Text(
                      query.isEmpty ? 'Nearby chargers' : 'Matching chargers',
                      style: EvTextStyles.titleMd,
                    ),
                    const SizedBox(height: 8),
                    if (query.isNotEmpty)
                      _SearchTile(
                        icon: Icons.location_on_outlined,
                        title: 'Search "$query" on the map',
                        subtitle: 'Show chargers and places in this area',
                        onTap: () => _selectLocation(_query.trim()),
                      ),
                    for (final station in matches)
                      _SearchTile(
                        icon: Icons.ev_station_outlined,
                        title: station.name,
                        subtitle:
                            '${station.address} · ${station.operatorName}',
                        onTap: () =>
                            Navigator.of(context)
                                .pop(StationSearchSelection.station(station)),
                      ),
                    if (matches.isEmpty && query.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 36),
                        child: Text(
                          'No charger results yet. Try a city or area name.',
                          textAlign: TextAlign.center,
                          style: EvTextStyles.bodyMd,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchTile extends StatelessWidget {
  const _SearchTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(EvRadii.md),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: EvColors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(EvRadii.md),
              ),
              child: Icon(icon, color: EvColors.primary, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: EvTextStyles.titleMd,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: EvTextStyles.bodySm,
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.north_west,
              size: 17,
              color: EvColors.secondaryText,
            ),
          ],
        ),
      ),
    ),
  );
}
