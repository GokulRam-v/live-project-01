import 'package:material_ui/material_ui.dart';

import '../../models/ev_models.dart';
import '../../state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/ev_components.dart';

class StationFiltersScreen extends StatefulWidget {
  const StationFiltersScreen({super.key});

  @override
  State<StationFiltersScreen> createState() => _StationFiltersScreenState();
}

class _StationFiltersScreenState extends State<StationFiltersScreen> {
  late Set<StationStatus> _availability;
  late Set<String> _currents;
  late Set<String> _connectors;
  late int _minPower;
  late int _maxTariff;
  late bool _highUptime;
  late bool _highRating;
  late bool _open24x7;
  late Set<String> _amenities;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final current = EvAppScope.of(context).filters;
    _availability = Set.of(current.availability);
    _currents = Set.of(current.currents);
    _connectors = Set.of(current.connectorTypes);
    _minPower = current.minPowerKw;
    _maxTariff = current.maxTariffPerKwh;
    _highUptime = current.requireHighUptime;
    _highRating = current.requireHighRating;
    _open24x7 = current.requireOpen24x7;
    _amenities = Set.of(current.amenities);
  }

  StationFilterState get _draft => StationFilterState(
    availability: _availability,
    currents: _currents,
    connectorTypes: _connectors,
    minPowerKw: _minPower,
    maxTariffPerKwh: _maxTariff,
    requireHighUptime: _highUptime,
    requireHighRating: _highRating,
    requireOpen24x7: _open24x7,
    amenities: _amenities,
  );

  void _resetAll() {
    setState(() {
      _availability.clear();
      _currents.clear();
      _connectors.clear();
      _minPower = 7;
      _maxTariff = 30;
      _highUptime = false;
      _highRating = false;
      _open24x7 = false;
      _amenities.clear();
    });
  }

  void _apply() {
    final appState = EvAppScope.of(context);
    appState.applyFilters(_draft);
    Navigator.of(context).pop();
    appState.setMainTab(1);
  }

  @override
  Widget build(BuildContext context) {
    final appState = EvAppScope.of(context);
    final matchCount = appState.filterStationsWith(_draft).length;

    const amenitySpecs = [
      (label: 'Café', icon: Icons.local_cafe),
      (label: 'Restroom', icon: Icons.wc),
      (label: 'Food', icon: Icons.restaurant),
      (label: 'Wi-Fi', icon: Icons.wifi),
      (label: 'Parking', icon: Icons.local_parking),
      (label: 'Lounge', icon: Icons.weekend),
    ];

    return Scaffold(
      backgroundColor: EvColors.surface,
      body: EvMobileFrame(
        child: Column(
          children: [
            EvHeader(
              title: 'Station Filters',
              backIcon: Icons.close,
              onBack: () => Navigator.of(context).pop(),
              trailing: TextButton(
                onPressed: _resetAll,
                child: Text(
                  'Reset All',
                  style: EvTextStyles.labelMd.copyWith(color: EvColors.primary),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text('Availability', style: EvTextStyles.labelMd),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _FilterChipButton(
                        label: 'Available',
                        icon: Icons.check_circle,
                        selected: _availability.contains(
                          StationStatus.available,
                        ),
                        onTap: () => setState(() {
                          _toggle(_availability, StationStatus.available);
                        }),
                      ),
                      _FilterChipButton(
                        label: 'Busy',
                        selected: _availability.contains(StationStatus.busy),
                        onTap: () => setState(() {
                          _toggle(_availability, StationStatus.busy);
                        }),
                      ),
                      _FilterChipButton(
                        label: 'Offline',
                        selected: _availability.contains(StationStatus.offline),
                        onTap: () => setState(() {
                          _toggle(_availability, StationStatus.offline);
                        }),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text('Current & Connector Type', style: EvTextStyles.labelMd),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _FilterChipButton(
                        label: 'DC Fast',
                        selected: _currents.contains('DC Fast'),
                        onTap: () =>
                            setState(() => _toggle(_currents, 'DC Fast')),
                      ),
                      _FilterChipButton(
                        label: 'AC',
                        selected: _currents.contains('AC'),
                        onTap: () => setState(() => _toggle(_currents, 'AC')),
                      ),
                      for (final conn in ['CCS2', 'Type 2', 'CHAdeMO'])
                        _FilterChipButton(
                          label: conn,
                          selected: _connectors.contains(conn),
                          onTap: () =>
                              setState(() => _toggle(_connectors, conn)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  EvCard(
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Minimum Power', style: EvTextStyles.labelMd),
                            Text(
                              '$_minPower kW+',
                              style: EvTextStyles.labelMd.copyWith(
                                color: EvColors.primary,
                              ),
                            ),
                          ],
                        ),
                        Slider(
                          min: 7,
                          max: 150,
                          value: _minPower.toDouble(),
                          onChanged: (v) =>
                              setState(() => _minPower = v.round()),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('7 kW', style: EvTextStyles.bodySm),
                            Text('60 kW', style: EvTextStyles.bodySm),
                            Text('150 kW', style: EvTextStyles.bodySm),
                          ],
                        ),
                        const Divider(
                          height: 24,
                          color: EvColors.outlineVariant,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Max Tariff', style: EvTextStyles.labelMd),
                            Text(
                              'Up to ₹$_maxTariff/kWh',
                              style: EvTextStyles.labelMd.copyWith(
                                color: EvColors.primary,
                              ),
                            ),
                          ],
                        ),
                        Slider(
                          min: 10,
                          max: 30,
                          value: _maxTariff.toDouble(),
                          onChanged: (v) =>
                              setState(() => _maxTariff = v.round()),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('Reliability Score', style: EvTextStyles.labelMd),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _GridToggleButton(
                          label: '95%+ Uptime',
                          selected: _highUptime,
                          onTap: () =>
                              setState(() => _highUptime = !_highUptime),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _GridToggleButton(
                          label: '4.5 ★ & Up',
                          selected: _highRating,
                          onTap: () =>
                              setState(() => _highRating = !_highRating),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _GridToggleButton(
                          label: '24×7 Open',
                          selected: _open24x7,
                          onTap: () => setState(() => _open24x7 = !_open24x7),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text('Amenities', style: EvTextStyles.labelMd),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: amenitySpecs.map((a) {
                      return _FilterChipButton(
                        label: a.label,
                        icon: a.icon,
                        selected: _amenities.contains(a.label),
                        onTap: () =>
                            setState(() => _toggle(_amenities, a.label)),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            EvStickyFooter(
              child: EvPrimaryButton(
                label: 'Show $matchCount Matching Stations',
                onPressed: _apply,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _toggle<T>(Set<T> set, T item) {
    if (set.contains(item)) {
      set.remove(item);
    } else {
      set.add(item);
    }
  }
}

class _FilterChipButton extends StatelessWidget {
  const _FilterChipButton({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(EvRadii.full),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? EvColors.primaryContainer
              : EvColors.surfaceContainer,
          borderRadius: BorderRadius.circular(EvRadii.full),
          border: Border.all(
            color: selected ? EvColors.primary : EvColors.outlineVariant,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 15,
                color: selected
                    ? EvColors.onPrimaryContainer
                    : EvColors.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: EvTextStyles.labelMd.copyWith(
                color: selected
                    ? EvColors.onPrimaryContainer
                    : EvColors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GridToggleButton extends StatelessWidget {
  const _GridToggleButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(EvRadii.md),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected
              ? EvColors.primaryContainer
              : EvColors.surfaceContainer,
          borderRadius: BorderRadius.circular(EvRadii.md),
          border: Border.all(
            color: selected ? EvColors.primary : EvColors.outlineVariant,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: EvTextStyles.labelMd.copyWith(
            color: selected ? EvColors.onPrimaryContainer : EvColors.onSurface,
          ),
        ),
      ),
    );
  }
}
