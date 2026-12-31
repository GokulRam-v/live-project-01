import 'package:material_ui/material_ui.dart';

import '../models/ev_models.dart';
import '../core/services/vehicle_store.dart';

class EvAppState extends ChangeNotifier {
  EvAppState() {
    _selectedVehicle = _noVehicle;
    _selectedStation = _stations.first;
    _selectedConnector = _stations.first.connectors.first;
  }

  static const EvVehicle _noVehicle = EvVehicle(
    id: '__no_vehicle__',
    category: VehicleCategory.fourWheeler,
    brand: '',
    model: 'No vehicle selected',
    batteryKwh: 0,
    rangeKm: 0,
    connectors: [],
    currentSoc: 0,
  );

  // Auth / user profile
  bool _isSignedIn = false;
  String _phoneNumber = '';
  String _userName = '';
  String _userEmail = '';
  String _photoUrl = '';
  final String _userCity = 'Indiranagar, Bengaluru';
  double _walletBalance = 1450.00;
  int _milesBalance = 2480;
  int _mainTabIndex = 0;

  // Quick map filter chip states (multi-select in v2)
  final Set<String> _quickFilters = {'Available'};
  String _searchQuery = '';

  // Settings toggles
  bool autoSelectCcs2 = true;
  bool availableChargersOnly = true;

  // Garage
  final List<EvVehicle> _garage = [];
  String _vehicleUserId = '__guest__';
  bool _vehiclesLoaded = false;

  late EvVehicle _selectedVehicle;

  Future<void> initialize({String userId = '__guest__'}) async {
    if (_vehiclesLoaded && _vehicleUserId == userId) return;
    try {
      final stored = await VehicleStore.instance.readGarage(userId);
      _garage
        ..clear()
        ..addAll(stored.vehicles);
      final selected = _garage.where((vehicle) {
        return vehicle.id == stored.selectedVehicleId;
      });
      _selectedVehicle = selected.isNotEmpty
          ? selected.first
          : (_garage.isEmpty ? _noVehicle : _garage.first);
      _vehicleUserId = userId;
      _vehiclesLoaded = true;
      _tripStartSoc = _selectedVehicle.currentSoc;
      notifyListeners();
    } catch (_) {
      // The app can still open if local storage is unavailable.
    }
  }

  Future<void> _persistGarage() => VehicleStore.instance
      .writeGarage(
        _vehicleUserId,
        _garage,
        _garage.isEmpty ? null : _selectedVehicle.id,
      )
      .catchError((Object _) {});

  // Stations matching v2 Home Dashboard & Nearby Station List
  final List<ChargingStation> _stations = [
    const ChargingStation(
      id: 'tata',
      name: 'Tata Power EZ Charge',
      hubTitle: 'Indiranagar 100ft Road Hub',
      operatorName: 'Tata Power',
      address: 'Indiranagar 100ft Rd',
      distanceKm: 1.2,
      rating: 4.8,
      reviewCount: 214,
      status: StationStatus.available,
      maxPowerKw: 60,
      currentType: 'DC Fast',
      primaryConnector: 'CCS2',
      availableConnectors: 2,
      totalConnectors: 2,
      tariffPerKwh: 18,
      uptimePercent: 99,
      open24x7: true,
      amenities: ['Restroom', 'Food', 'Café', 'Wi-Fi', 'Parking', 'Lounge'],
      mapX: 0.30,
      mapY: 0.38,
      supportsSlotBooking: true,
      connectors: [
        StationConnector(
          id: 'c-1',
          label: 'Connector 1 – CCS2',
          type: 'CCS2',
          currentType: 'DC',
          maxPowerKw: 60,
          tariffPerKwh: 18,
          status: StationStatus.available,
        ),
        StationConnector(
          id: 'c-2',
          label: 'Connector 2 – CCS2',
          type: 'CCS2',
          currentType: 'DC',
          maxPowerKw: 30,
          tariffPerKwh: 16,
          status: StationStatus.available,
        ),
        StationConnector(
          id: 'c-3',
          label: 'Connector 3 – Type 2',
          type: 'Type 2',
          currentType: 'AC',
          maxPowerKw: 22,
          tariffPerKwh: 14,
          status: StationStatus.busy,
          busyEtaMinutes: 18,
        ),
      ],
    ),
    const ChargingStation(
      id: 'ather',
      name: 'Ather Grid Fast Hub',
      hubTitle: 'CMH Road Metro Hub',
      operatorName: 'Ather Grid',
      address: 'CMH Road Metro',
      distanceKm: 1.8,
      rating: 4.7,
      reviewCount: 164,
      status: StationStatus.available,
      maxPowerKw: 30,
      currentType: 'DC Fast',
      primaryConnector: 'CCS2 / Type 2',
      availableConnectors: 3,
      totalConnectors: 4,
      tariffPerKwh: 15,
      uptimePercent: 98,
      open24x7: true,
      amenities: ['Café', 'Restroom', 'Parking'],
      mapX: 0.78,
      mapY: 0.43,
      supportsSlotBooking: true,
      connectors: [
        StationConnector(
          id: 'a-1',
          label: 'Connector 1 – CCS2',
          type: 'CCS2',
          currentType: 'DC',
          maxPowerKw: 30,
          tariffPerKwh: 15,
          status: StationStatus.available,
        ),
        StationConnector(
          id: 'a-2',
          label: 'Connector 2 – Type 2',
          type: 'Type 2',
          currentType: 'AC',
          maxPowerKw: 22,
          tariffPerKwh: 13,
          status: StationStatus.available,
        ),
      ],
    ),
    const ChargingStation(
      id: 'zeon',
      name: 'Zeon Charging Point',
      hubTitle: 'Domlur 2nd Stage Hub',
      operatorName: 'Zeon Electric',
      address: 'Domlur 2nd Stage',
      distanceKm: 2.1,
      rating: 4.4,
      reviewCount: 98,
      status: StationStatus.busy,
      maxPowerKw: 50,
      currentType: 'DC Fast',
      primaryConnector: 'CCS2',
      availableConnectors: 0,
      totalConnectors: 2,
      tariffPerKwh: 19,
      uptimePercent: 94,
      open24x7: false,
      amenities: ['Food', 'Restroom', 'Parking', 'Wi-Fi'],
      mapX: 0.22,
      mapY: 0.65,
      supportsSlotBooking: false,
      connectors: [
        StationConnector(
          id: 'z-1',
          label: 'Connector 1 – CCS2',
          type: 'CCS2',
          currentType: 'DC',
          maxPowerKw: 50,
          tariffPerKwh: 19,
          status: StationStatus.busy,
          busyEtaMinutes: 15,
        ),
      ],
    ),
    const ChargingStation(
      id: 'statiq',
      name: 'Statiq Ultra Supercharger',
      hubTitle: '12th Main Indiranagar Hub',
      operatorName: 'Statiq',
      address: '12th Main Indiranagar',
      distanceKm: 0.9,
      rating: 4.9,
      reviewCount: 286,
      status: StationStatus.available,
      maxPowerKw: 120,
      currentType: 'DC Fast',
      primaryConnector: 'Dual CCS2',
      availableConnectors: 4,
      totalConnectors: 4,
      tariffPerKwh: 21,
      uptimePercent: 99,
      open24x7: true,
      amenities: ['Café', 'Restroom', 'Parking', 'Lounge', 'Wi-Fi'],
      mapX: 0.74,
      mapY: 0.56,
      supportsSlotBooking: true,
      connectors: [
        StationConnector(
          id: 's-1',
          label: 'Connector 1 – CCS2',
          type: 'CCS2',
          currentType: 'DC',
          maxPowerKw: 120,
          tariffPerKwh: 21,
          status: StationStatus.available,
        ),
        StationConnector(
          id: 's-2',
          label: 'Connector 2 – CCS2',
          type: 'CCS2',
          currentType: 'DC',
          maxPowerKw: 60,
          tariffPerKwh: 19,
          status: StationStatus.available,
        ),
      ],
    ),
  ];

  late ChargingStation _selectedStation;
  late StationConnector _selectedConnector;
  final Set<String> _bookmarkedStationIds = {};

  StationFilterState _filters = const StationFilterState(
    availability: {},
    currents: {},
    connectorTypes: {},
    minPowerKw: 7,
    maxTariffPerKwh: 30,
    requireHighUptime: false,
    requireHighRating: false,
    requireOpen24x7: false,
    amenities: {},
  );

  // Charging flow
  ChargingMode _chargingMode = ChargingMode.amount;
  double _targetAmount = 500;
  double _targetKwh = 25;
  int _targetMinutes = 30;
  int _targetSoc = 80;
  String _selectedPaymentMethod = 'EV Charger Wallet';
  String _selectedUpiApp = 'GPay';
  String _upiId = '';
  bool _sessionActive = false;

  // Last completed receipt
  ChargingReceipt _lastReceipt = const ChargingReceipt(
    receiptId: 'EV-2026-88412',
    txnId: 'TXN #EV-88412',
    stationName: 'Tata Power EZ Charge',
    stationArea: 'Indiranagar',
    dateLabel: '04 Dec 2026 · 09:15 AM',
    energyKwh: 26.4,
    durationLabel: '27m 14s',
    paymentMethod: 'EV Charger Wallet',
    milesEarned: 50,
    amountPaid: 498.50,
  );

  // Bookings
  final List<SlotBooking> _bookings = [
    const SlotBooking(
      refCode: 'REF #BK-9042',
      stationName: 'Tata Power EZ Charge',
      dateLabel: 'Today',
      timeRange: '11:00 AM – 11:30 AM',
      connectorLabel: 'Connector 1 (CCS2)',
      status: BookingStatus.upcoming,
    ),
    const SlotBooking(
      refCode: 'REF #BK-8710',
      stationName: 'Zeon Charging Hub',
      dateLabel: '28 Nov',
      timeRange: '04:00 PM',
      connectorLabel: '21.2 kWh',
      status: BookingStatus.completed,
    ),
    const SlotBooking(
      refCode: 'REF #BK-8501',
      stationName: 'Statiq Mall Plaza',
      dateLabel: '19 Nov',
      timeRange: '06:30 PM',
      connectorLabel: 'Refunded ₹50',
      status: BookingStatus.cancelled,
    ),
  ];

  // Charging History
  final List<ChargingReceipt> _history = [
    const ChargingReceipt(
      receiptId: 'EV-2026-88412',
      txnId: 'TXN #EV-88412',
      stationName: 'Tata Power EZ Charge',
      stationArea: 'Indiranagar',
      dateLabel: '04 Dec 2026 · 09:15 AM',
      energyKwh: 26.4,
      durationLabel: '27m 14s',
      paymentMethod: 'EV Charger Wallet',
      milesEarned: 50,
      amountPaid: 498.50,
    ),
    const ChargingReceipt(
      receiptId: 'EV-2026-87904',
      txnId: 'TXN #EV-87904',
      stationName: 'Zeon Charging Hub',
      stationArea: 'CMH Road',
      dateLabel: '28 Nov 2026 · 04:05 PM',
      energyKwh: 21.2,
      durationLabel: '18m 50s',
      paymentMethod: 'UPI',
      milesEarned: 45,
      amountPaid: 445.20,
    ),
    const ChargingReceipt(
      receiptId: 'EV-2026-86119',
      txnId: 'TXN #EV-86119',
      stationName: 'Jio-bp pulse Domlur',
      stationArea: 'Domlur',
      dateLabel: '15 Nov 2026 · 07:40 PM',
      energyKwh: 16.0,
      durationLabel: '21m 10s',
      paymentMethod: 'EV Charger Wallet',
      milesEarned: 32,
      amountPaid: 304.00,
    ),
  ];

  // Rewards
  final List<RedeemableOffer> _offers = [
    const RedeemableOffer(
      id: 'off-1',
      title: '₹150 Charging Voucher',
      subtitle: 'Valid on Tata Power & Zeon hubs',
      costMiles: 1000,
    ),
    const RedeemableOffer(
      id: 'off-2',
      title: 'Free Café Beverage',
      subtitle: 'At Indiranagar 100ft Hub Lounge',
      costMiles: 450,
    ),
  ];

  final List<RewardTransaction> _rewardTransactions = [
    const RewardTransaction(
      title: 'Charging at Indiranagar Hub',
      milesDelta: 50,
    ),
    const RewardTransaction(title: 'Weekend Highway Bonus', milesDelta: 120),
  ];

  final List<AppNotification> _notifications = [];

  // Trip Planner
  String _tripOrigin = 'Indiranagar, Bengaluru';
  String _tripDestination = 'Chennai Central, Tamil Nadu';
  int _tripStartSoc = 0;
  String _tripPreference = 'Fewest Stops';

  // Getters
  bool get isSignedIn => _isSignedIn;
  String get phoneNumber => _phoneNumber;
  String get userName => _userName;
  String get userEmail => _userEmail;
  String get photoUrl => _photoUrl;
  String get userCity => _userCity;
  double get walletBalance => _walletBalance;
  int get milesBalance => _milesBalance;
  int get mainTabIndex => _mainTabIndex;
  Set<String> get quickFilters => Set.unmodifiable(_quickFilters);
  String get searchQuery => _searchQuery;

  List<EvVehicle> get garage => List.unmodifiable(_garage);
  bool get hasVehicle => _garage.isNotEmpty;
  EvVehicle get selectedVehicle => _selectedVehicle;

  List<ChargingStation> get allStations => List.unmodifiable(_stations);
  ChargingStation get selectedStation => _selectedStation;
  StationConnector get selectedConnector => _selectedConnector;
  StationFilterState get filters => _filters;
  bool isBookmarked(String stationId) =>
      _bookmarkedStationIds.contains(stationId);

  List<ChargingStation> get filteredStations => filterStationsWith(_filters);

  List<ChargingStation> filterStationsWith(StationFilterState f) {
    return _stations.where((s) {
      if (_searchQuery.trim().isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final matches =
            s.name.toLowerCase().contains(q) ||
            s.address.toLowerCase().contains(q) ||
            s.operatorName.toLowerCase().contains(q);
        if (!matches) return false;
      }
      if (f.availability.isNotEmpty && !f.availability.contains(s.status)) {
        return false;
      }
      if (f.currents.isNotEmpty && !f.currents.contains(s.currentType)) {
        return false;
      }
      if (f.connectorTypes.isNotEmpty &&
          !s.connectors.any((c) => f.connectorTypes.contains(c.type))) {
        return false;
      }
      if (s.maxPowerKw < f.minPowerKw) return false;
      if (s.tariffPerKwh > f.maxTariffPerKwh) return false;
      if (f.requireHighUptime && s.uptimePercent < 95) return false;
      if (f.requireHighRating && s.rating < 4.5) return false;
      if (f.requireOpen24x7 && !s.open24x7) return false;
      if (f.amenities.isNotEmpty &&
          !f.amenities.every((a) => s.amenities.contains(a))) {
        return false;
      }
      return true;
    }).toList();
  }

  ChargingMode get chargingMode => _chargingMode;
  double get targetAmount => _targetAmount;
  double get targetKwh => _targetKwh;
  int get targetMinutes => _targetMinutes;
  int get targetSoc => _targetSoc;
  String get selectedPaymentMethod => _selectedPaymentMethod;
  String get selectedUpiApp => _selectedUpiApp;
  String get upiId => _upiId;
  bool get upiVerified => _upiId.contains('@');
  bool get isSessionActive => _sessionActive;
  ChargingReceipt get lastReceipt => _lastReceipt;

  String get targetLabel {
    switch (_chargingMode) {
      case ChargingMode.amount:
        return '₹${_targetAmount.toInt()} Amount';
      case ChargingMode.units:
        return '${_targetKwh.toInt()} kWh Energy';
      case ChargingMode.time:
        return '$_targetMinutes mins Duration';
      case ChargingMode.soc:
        return '$_targetSoc% Target SOC';
    }
  }

  double get estimatedPayable {
    final tariff = _selectedConnector.tariffPerKwh;
    switch (_chargingMode) {
      case ChargingMode.amount:
        return _targetAmount;
      case ChargingMode.units:
        return _targetKwh * tariff * 1.05;
      case ChargingMode.time:
        final kwh =
            (_targetMinutes / 60) * (_selectedConnector.maxPowerKw * 0.85);
        return kwh * tariff * 1.05;
      case ChargingMode.soc:
        final deltaSoc = (_targetSoc - _selectedVehicle.currentSoc).clamp(
          5,
          90,
        );
        final kwh = (_selectedVehicle.batteryKwh * deltaSoc) / 100;
        return kwh * tariff * 1.05;
    }
  }

  double get estimatedEnergyKwh {
    final tariff = _selectedConnector.tariffPerKwh;
    switch (_chargingMode) {
      case ChargingMode.amount:
        return (_targetAmount * 0.95) / tariff;
      case ChargingMode.units:
        return _targetKwh;
      case ChargingMode.time:
        return (_targetMinutes / 60) * (_selectedConnector.maxPowerKw * 0.85);
      case ChargingMode.soc:
        final deltaSoc = (_targetSoc - _selectedVehicle.currentSoc).clamp(
          5,
          90,
        );
        return (_selectedVehicle.batteryKwh * deltaSoc) / 100;
    }
  }

  int get estimatedMinutes {
    if (_chargingMode == ChargingMode.time) return _targetMinutes;
    return (estimatedEnergyKwh * 1.05).round().clamp(6, 180);
  }

  double get estimatedTax => estimatedPayable * 0.0476;

  List<SlotBooking> get bookings => List.unmodifiable(_bookings);
  List<ChargingReceipt> get history => List.unmodifiable(_history);
  List<RedeemableOffer> get offers => List.unmodifiable(_offers);
  List<RewardTransaction> get rewardTransactions =>
      List.unmodifiable(_rewardTransactions);
  List<AppNotification> get notifications => List.unmodifiable(_notifications);
  int get unreadNotificationCount =>
      _notifications.where((n) => n.unread).length;

  String get tripOrigin => _tripOrigin;
  String get tripDestination => _tripDestination;
  int get tripStartSoc => _tripStartSoc;
  String get tripPreference => _tripPreference;

  // Actions
  void setMainTab(int index) {
    _mainTabIndex = index;
    notifyListeners();
  }

  void setIdentity({
    required bool verified,
    required String name,
    required String email,
    required String phone,
    String photoUrl = '',
  }) {
    _isSignedIn = verified;
    _userName = name;
    _userEmail = email;
    _phoneNumber = phone;
    _photoUrl = photoUrl;
    notifyListeners();
  }

  Future<bool> addVehicle(EvVehicle vehicle) async {
    final brand = vehicle.brand.trim().toLowerCase();
    final model = vehicle.model.trim().toLowerCase();
    for (var index = 0; index < _garage.length; index++) {
      final existing = _garage[index];
      if (existing.category == vehicle.category &&
          existing.brand.trim().toLowerCase() == brand &&
          existing.model.trim().toLowerCase() == model) {
        final updated = EvVehicle(
          id: existing.id,
          category: vehicle.category,
          brand: vehicle.brand,
          model: vehicle.model,
          batteryKwh: vehicle.batteryKwh > 0
              ? vehicle.batteryKwh
              : existing.batteryKwh,
          rangeKm: vehicle.rangeKm > 0 ? vehicle.rangeKm : existing.rangeKm,
          connectors: vehicle.connectors.isNotEmpty
              ? vehicle.connectors
              : existing.connectors,
          currentSoc: existing.currentSoc,
        );
        _garage[index] = updated;
        _selectedVehicle = updated;
        _tripStartSoc = updated.currentSoc;
        await _persistGarage();
        notifyListeners();
        return false;
      }
    }
    _garage.insert(0, vehicle);
    _selectedVehicle = vehicle;
    _tripStartSoc = vehicle.currentSoc;
    await _persistGarage();
    notifyListeners();
    return true;
  }

  Future<bool> removeVehicle(String vehicleId) async {
    final index = _garage.indexWhere((vehicle) => vehicle.id == vehicleId);
    if (index < 0) return false;
    final removedSelected = _selectedVehicle.id == vehicleId;
    _garage.removeAt(index);
    if (removedSelected) {
      _selectedVehicle = _garage.isEmpty ? _noVehicle : _garage.first;
      _tripStartSoc = _selectedVehicle.currentSoc;
    }
    await _persistGarage();
    notifyListeners();
    return true;
  }

  Future<void> selectVehicle(EvVehicle vehicle) async {
    if (!_garage.any((saved) => saved.id == vehicle.id)) return;
    _selectedVehicle = vehicle;
    _tripStartSoc = vehicle.currentSoc;
    await _persistGarage();
    notifyListeners();
  }

  void toggleQuickFilter(String chip) {
    if (_quickFilters.contains(chip)) {
      _quickFilters.remove(chip);
    } else {
      _quickFilters.add(chip);
    }
    notifyListeners();
  }

  bool matchesQuickFilters(ChargingStation s) {
    if (_quickFilters.contains('Available') &&
        s.status != StationStatus.available) {
      return false;
    }
    if (_quickFilters.contains('Max Power') && s.maxPowerKw < 60) {
      return false;
    }
    if (_quickFilters.contains('Highly Reliable') && s.rating < 4.7) {
      return false;
    }
    return true;
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void selectStation(ChargingStation station) {
    _selectedStation = station;
    final available = station.connectors.where((c) => c.isAvailable);
    _selectedConnector = available.isNotEmpty
        ? available.first
        : station.connectors.first;
    notifyListeners();
  }

  void toggleBookmark(String stationId) {
    if (_bookmarkedStationIds.contains(stationId)) {
      _bookmarkedStationIds.remove(stationId);
    } else {
      _bookmarkedStationIds.add(stationId);
    }
    notifyListeners();
  }

  void applyFilters(StationFilterState next) {
    _filters = next;
    notifyListeners();
  }

  void selectConnector(StationConnector connector) {
    _selectedConnector = connector;
    notifyListeners();
  }

  void startSession() {
    _sessionActive = true;
    notifyListeners();
  }

  void selectUpiApp(String app) {
    _selectedUpiApp = app;
    _selectedPaymentMethod = 'UPI · $app';
    notifyListeners();
  }

  void setUpiId(String id) {
    _upiId = id.trim();
    notifyListeners();
  }

  void setChargingMode(ChargingMode mode) {
    _chargingMode = mode;
    notifyListeners();
  }

  void setTargetAmount(double amt) {
    _targetAmount = amt;
    notifyListeners();
  }

  void setTargetKwh(double kwh) {
    _targetKwh = kwh;
    notifyListeners();
  }

  void setTargetMinutes(int minutes) {
    _targetMinutes = minutes;
    notifyListeners();
  }

  void setTargetSoc(int soc) {
    _targetSoc = soc;
    notifyListeners();
  }

  void completeChargingSession({
    required double deliveredKwh,
    required String durationLabel,
    required double finalCost,
  }) {
    _sessionActive = false;
    final earnedMiles = (finalCost / 10).round().clamp(10, 200);
    _walletBalance = (_walletBalance - finalCost).clamp(0, 999999);
    _milesBalance += earnedMiles;
    final idNum = 88413 + _history.length;
    final receipt = ChargingReceipt(
      receiptId: 'EV-2026-$idNum',
      txnId: 'TXN #EV-$idNum',
      stationName: _selectedStation.name,
      stationArea: _selectedStation.address.split(',').first,
      dateLabel: '17 Dec 2026 · Just Now',
      energyKwh: deliveredKwh,
      durationLabel: durationLabel,
      paymentMethod: _selectedPaymentMethod,
      milesEarned: earnedMiles,
      amountPaid: finalCost,
    );
    _lastReceipt = receipt;
    _history.insert(0, receipt);
    _rewardTransactions.insert(
      0,
      RewardTransaction(
        title: 'Charging at ${_selectedStation.name}',
        milesDelta: earnedMiles,
      ),
    );
    notifyListeners();
  }

  void openReceipt(ChargingReceipt receipt) {
    _lastReceipt = receipt;
    notifyListeners();
  }

  void addBooking({
    required String stationName,
    required String dateLabel,
    required String timeRange,
    required String connectorLabel,
  }) {
    final ref = 'REF #BK-${9043 + _bookings.length}';
    _bookings.insert(
      0,
      SlotBooking(
        refCode: ref,
        stationName: stationName,
        dateLabel: dateLabel,
        timeRange: timeRange,
        connectorLabel: connectorLabel,
        status: BookingStatus.upcoming,
      ),
    );
    notifyListeners();
  }

  void cancelBooking(String refCode) {
    final idx = _bookings.indexWhere((b) => b.refCode == refCode);
    if (idx != -1) {
      _bookings[idx] = _bookings[idx].copyWith(
        status: BookingStatus.cancelled,
        amountLabel: 'Refunded ₹50',
      );
      notifyListeners();
    }
  }

  bool redeemOffer(String offerId) {
    final idx = _offers.indexWhere((o) => o.id == offerId);
    if (idx == -1) return false;
    final offer = _offers[idx];
    if (offer.redeemed || _milesBalance < offer.costMiles) return false;
    _milesBalance -= offer.costMiles;
    _offers[idx] = offer.copyWith(redeemed: true);
    _rewardTransactions.insert(
      0,
      RewardTransaction(
        title: 'Redeemed: ${offer.title}',
        milesDelta: -offer.costMiles,
      ),
    );
    notifyListeners();
    return true;
  }

  void markNotificationRead(String id) {
    final idx = _notifications.indexWhere((n) => n.id == id);
    if (idx != -1 && _notifications[idx].unread) {
      _notifications[idx] = _notifications[idx].copyWith(unread: false);
      notifyListeners();
    }
  }

  void markAllNotificationsRead() {
    for (var i = 0; i < _notifications.length; i++) {
      if (_notifications[i].unread) {
        _notifications[i] = _notifications[i].copyWith(unread: false);
      }
    }
    notifyListeners();
  }

  void toggleSetting(String key, bool value) {
    switch (key) {
      case 'autoSelectCcs2':
        autoSelectCcs2 = value;
      case 'availableChargersOnly':
        availableChargersOnly = value;
    }
    notifyListeners();
  }

  void updateTripPlan({
    required String origin,
    required String destination,
    required int startSoc,
    required String preference,
  }) {
    _tripOrigin = origin;
    _tripDestination = destination;
    _tripStartSoc = startSoc;
    _tripPreference = preference;
    notifyListeners();
  }
}

class EvAppScope extends InheritedNotifier<EvAppState> {
  const EvAppScope({super.key, required EvAppState state, required super.child})
    : super(notifier: state);

  static EvAppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<EvAppScope>();
    assert(scope != null, 'EvAppScope not found in widget tree');
    return scope!.notifier!;
  }
}
