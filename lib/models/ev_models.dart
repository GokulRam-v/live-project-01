import 'package:material_ui/material_ui.dart';

enum VehicleCategory {
  twoWheeler('2W', Icons.two_wheeler),
  threeWheeler('3W', Icons.electric_rickshaw),
  fourWheeler('4W', Icons.directions_car),
  bus('Bus', Icons.directions_bus),
  truck('Truck', Icons.local_shipping);

  const VehicleCategory(this.label, this.icon);
  final String label;
  final IconData icon;
}

class EvVehicle {
  const EvVehicle({
    required this.id,
    required this.category,
    required this.brand,
    required this.model,
    required this.batteryKwh,
    required this.rangeKm,
    required this.connectors,
    this.currentSoc = 72,
  });

  final String id;
  final VehicleCategory category;
  final String brand;
  final String model;
  final double batteryKwh;
  final int rangeKm;
  final List<String> connectors;
  final int currentSoc;

  String get displayName => brand.isEmpty ? model : '$brand $model';
}

class VehicleCatalogItem {
  const VehicleCatalogItem({
    required this.brand,
    required this.model,
    required this.category,
    required this.batteryKwh,
    required this.rangeKm,
    required this.connectors,
  });

  final String brand;
  final String model;
  final VehicleCategory category;
  final double batteryKwh;
  final int rangeKm;
  final List<String> connectors;
}

enum StationStatus { available, busy, offline }

class StationConnector {
  const StationConnector({
    required this.id,
    required this.label,
    required this.type,
    required this.currentType,
    required this.maxPowerKw,
    required this.tariffPerKwh,
    required this.status,
    this.busyEtaMinutes,
  });

  final String id;
  final String label;
  final String type;
  final String currentType; // DC or AC
  final int maxPowerKw;
  final double tariffPerKwh;
  final StationStatus status;
  final int? busyEtaMinutes;

  bool get isAvailable => status == StationStatus.available;
}

class ChargingStation {
  const ChargingStation({
    required this.id,
    required this.name,
    required this.hubTitle,
    required this.operatorName,
    required this.address,
    required this.distanceKm,
    required this.rating,
    required this.reviewCount,
    required this.status,
    required this.maxPowerKw,
    required this.currentType,
    required this.primaryConnector,
    required this.availableConnectors,
    required this.totalConnectors,
    required this.tariffPerKwh,
    required this.uptimePercent,
    required this.open24x7,
    required this.amenities,
    required this.connectors,
    required this.mapX,
    required this.mapY,
    this.supportsSlotBooking = true,
  });

  final String id;
  final String name;
  final String hubTitle;
  final String operatorName;
  final String address;
  final double distanceKm;
  final double rating;
  final int reviewCount;
  final StationStatus status;
  final int maxPowerKw;
  final String currentType;
  final String primaryConnector;
  final int availableConnectors;
  final int totalConnectors;
  final double tariffPerKwh;
  final int uptimePercent;
  final bool open24x7;
  final List<String> amenities;
  final List<StationConnector> connectors;
  final double mapX; // 0..1 normalized coordinates
  final double mapY; // 0..1 normalized coordinates
  final bool supportsSlotBooking;
}

enum ChargingMode {
  amount(
    'Amount Mode – ₹',
    'Charge for a fixed rupee budget',
    Icons.currency_rupee,
  ),
  units('Units Mode – kWh', 'Deliver an exact amount of energy', Icons.bolt),
  time('Time Mode – Minutes', 'Charge for a set duration', Icons.timer),
  soc(
    'Battery % Mode – SOC',
    'Auto-stop at target battery % (DC Supported)',
    Icons.battery_charging_full,
  );

  const ChargingMode(this.title, this.subtitle, this.icon);
  final String title;
  final String subtitle;
  final IconData icon;
}

enum BookingStatus { upcoming, completed, cancelled }

class SlotBooking {
  const SlotBooking({
    required this.refCode,
    required this.stationName,
    required this.dateLabel,
    required this.timeRange,
    required this.connectorLabel,
    required this.status,
    this.amountLabel,
  });

  final String refCode;
  final String stationName;
  final String dateLabel;
  final String timeRange;
  final String connectorLabel;
  final BookingStatus status;
  final String? amountLabel;

  SlotBooking copyWith({BookingStatus? status, String? amountLabel}) {
    return SlotBooking(
      refCode: refCode,
      stationName: stationName,
      dateLabel: dateLabel,
      timeRange: timeRange,
      connectorLabel: connectorLabel,
      status: status ?? this.status,
      amountLabel: amountLabel ?? this.amountLabel,
    );
  }
}

class ChargingReceipt {
  const ChargingReceipt({
    required this.receiptId,
    required this.txnId,
    required this.stationName,
    required this.stationArea,
    required this.dateLabel,
    required this.energyKwh,
    required this.durationLabel,
    required this.paymentMethod,
    required this.milesEarned,
    required this.amountPaid,
  });

  final String receiptId;
  final String txnId;
  final String stationName;
  final String stationArea;
  final String dateLabel;
  final double energyKwh;
  final String durationLabel;
  final String paymentMethod;
  final int milesEarned;
  final double amountPaid;
}

class StationFilterState {
  const StationFilterState({
    this.availability = const {StationStatus.available},
    this.currents = const {'DC Fast'},
    this.connectorTypes = const {'CCS2'},
    this.minPowerKw = 30,
    this.maxTariffPerKwh = 22,
    this.requireHighUptime = true,
    this.requireHighRating = false,
    this.requireOpen24x7 = false,
    this.amenities = const {'Café'},
  });

  final Set<StationStatus> availability;
  final Set<String> currents;
  final Set<String> connectorTypes;
  final int minPowerKw;
  final int maxTariffPerKwh;
  final bool requireHighUptime;
  final bool requireHighRating;
  final bool requireOpen24x7;
  final Set<String> amenities;

  StationFilterState copyWith({
    Set<StationStatus>? availability,
    Set<String>? currents,
    Set<String>? connectorTypes,
    int? minPowerKw,
    int? maxTariffPerKwh,
    bool? requireHighUptime,
    bool? requireHighRating,
    bool? requireOpen24x7,
    Set<String>? amenities,
  }) {
    return StationFilterState(
      availability: availability ?? this.availability,
      currents: currents ?? this.currents,
      connectorTypes: connectorTypes ?? this.connectorTypes,
      minPowerKw: minPowerKw ?? this.minPowerKw,
      maxTariffPerKwh: maxTariffPerKwh ?? this.maxTariffPerKwh,
      requireHighUptime: requireHighUptime ?? this.requireHighUptime,
      requireHighRating: requireHighRating ?? this.requireHighRating,
      requireOpen24x7: requireOpen24x7 ?? this.requireOpen24x7,
      amenities: amenities ?? this.amenities,
    );
  }
}

class RewardTransaction {
  const RewardTransaction({required this.title, required this.milesDelta});
  final String title;
  final int milesDelta;
}

class RedeemableOffer {
  const RedeemableOffer({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.costMiles,
    this.redeemed = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final int costMiles;
  final bool redeemed;

  RedeemableOffer copyWith({bool? redeemed}) => RedeemableOffer(
    id: id,
    title: title,
    subtitle: subtitle,
    costMiles: costMiles,
    redeemed: redeemed ?? this.redeemed,
  );
}

enum NotificationCategory { charging, bookings, offers }

class AppNotification {
  const AppNotification({
    required this.id,
    required this.category,
    required this.title,
    required this.summary,
    required this.detail,
    required this.timeAgo,
    required this.actionLabel,
    required this.actionTarget,
    required this.isToday,
    this.unread = true,
  });

  final String id;
  final NotificationCategory category;
  final String title;
  final String summary;
  final String detail;
  final String timeAgo;
  final String actionLabel;
  final String actionTarget;
  final bool isToday;
  final bool unread;

  AppNotification copyWith({bool? unread}) => AppNotification(
    id: id,
    category: category,
    title: title,
    summary: summary,
    detail: detail,
    timeAgo: timeAgo,
    actionLabel: actionLabel,
    actionTarget: actionTarget,
    isToday: isToday,
    unread: unread ?? this.unread,
  );
}
