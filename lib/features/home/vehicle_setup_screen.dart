import 'package:material_ui/material_ui.dart';

import '../../models/ev_models.dart';
import '../../routes.dart';
import '../../state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/ev_components.dart';

class VehicleSetupScreen extends StatefulWidget {
  const VehicleSetupScreen({super.key, this.returnToCaller = false});

  final bool returnToCaller;

  @override
  State<VehicleSetupScreen> createState() => _VehicleSetupScreenState();
}

class _VehicleSetupScreenState extends State<VehicleSetupScreen> {
  VehicleCategory _selectedCategory = VehicleCategory.fourWheeler;
  String _selectedBrand = 'Tata Motors';
  String _selectedModel = 'Nexon.ev LR';
  final _searchController = TextEditingController();
  final _batteryController = TextEditingController();
  final _rangeController = TextEditingController();
  String _searchQuery = '';
  bool _hasExplicitSelection = false;

  static const _catalog = <VehicleCatalogItem>[
    // 4W (07)
    VehicleCatalogItem(
      brand: 'Tata Motors',
      model: 'Nexon.ev LR',
      category: VehicleCategory.fourWheeler,
      batteryKwh: 40.5,
      rangeKm: 465,
      connectors: ['CCS2 (DC Fast)', 'Type 2 (AC)'],
    ),
    VehicleCatalogItem(
      brand: 'Tata Motors',
      model: 'Punch.ev LR',
      category: VehicleCategory.fourWheeler,
      batteryKwh: 35.0,
      rangeKm: 421,
      connectors: ['CCS2 (DC Fast)', 'Type 2 (AC)'],
    ),
    VehicleCatalogItem(
      brand: 'Tata Motors',
      model: 'Tiago.ev LR',
      category: VehicleCategory.fourWheeler,
      batteryKwh: 24.0,
      rangeKm: 315,
      connectors: ['CCS2 (DC Fast)', 'Type 2 (AC)'],
    ),
    VehicleCatalogItem(
      brand: 'Tata Motors',
      model: 'Curvv.ev 55',
      category: VehicleCategory.fourWheeler,
      batteryKwh: 55.0,
      rangeKm: 585,
      connectors: ['CCS2 (DC Fast)', 'Type 2 (AC)'],
    ),
    VehicleCatalogItem(
      brand: 'MG Motor',
      model: 'ZS EV',
      category: VehicleCategory.fourWheeler,
      batteryKwh: 50.3,
      rangeKm: 461,
      connectors: ['CCS2 (DC Fast)', 'Type 2 (AC)'],
    ),
    VehicleCatalogItem(
      brand: 'MG Motor',
      model: 'Windsor EV',
      category: VehicleCategory.fourWheeler,
      batteryKwh: 38.0,
      rangeKm: 332,
      connectors: ['CCS2 (DC Fast)', 'Type 2 (AC)'],
    ),
    VehicleCatalogItem(
      brand: 'MG Motor',
      model: 'Comet EV',
      category: VehicleCategory.fourWheeler,
      batteryKwh: 17.3,
      rangeKm: 230,
      connectors: ['Type 2 (AC)'],
    ),
    VehicleCatalogItem(
      brand: 'Mahindra',
      model: 'XUV400 EL Pro',
      category: VehicleCategory.fourWheeler,
      batteryKwh: 39.4,
      rangeKm: 456,
      connectors: ['CCS2 (DC Fast)', 'Type 2 (AC)'],
    ),
    VehicleCatalogItem(
      brand: 'Mahindra',
      model: 'BE 6',
      category: VehicleCategory.fourWheeler,
      batteryKwh: 79.0,
      rangeKm: 682,
      connectors: ['CCS2 (DC Fast)', 'Type 2 (AC)'],
    ),
    VehicleCatalogItem(
      brand: 'Mahindra',
      model: 'XEV 9e',
      category: VehicleCategory.fourWheeler,
      batteryKwh: 79.0,
      rangeKm: 656,
      connectors: ['CCS2 (DC Fast)', 'Type 2 (AC)'],
    ),
    VehicleCatalogItem(
      brand: 'Hyundai',
      model: 'Creta Electric',
      category: VehicleCategory.fourWheeler,
      batteryKwh: 51.4,
      rangeKm: 473,
      connectors: ['CCS2 (DC Fast)', 'Type 2 (AC)'],
    ),
    VehicleCatalogItem(
      brand: 'Hyundai',
      model: 'IONIQ 5',
      category: VehicleCategory.fourWheeler,
      batteryKwh: 72.6,
      rangeKm: 631,
      connectors: ['CCS2 (DC Fast)', 'Type 2 (AC)'],
    ),
    VehicleCatalogItem(
      brand: 'Hyundai',
      model: 'Kona Electric',
      category: VehicleCategory.fourWheeler,
      batteryKwh: 39.2,
      rangeKm: 452,
      connectors: ['CCS2 (DC Fast)', 'Type 2 (AC)'],
    ),
    VehicleCatalogItem(
      brand: 'BYD',
      model: 'Atto 3',
      category: VehicleCategory.fourWheeler,
      batteryKwh: 60.5,
      rangeKm: 521,
      connectors: ['CCS2 (DC Fast)', 'Type 2 (AC)'],
    ),
    VehicleCatalogItem(
      brand: 'BYD',
      model: 'Seal',
      category: VehicleCategory.fourWheeler,
      batteryKwh: 82.6,
      rangeKm: 650,
      connectors: ['CCS2 (DC Fast)', 'Type 2 (AC)'],
    ),
    VehicleCatalogItem(
      brand: 'BYD',
      model: 'eMAX 7',
      category: VehicleCategory.fourWheeler,
      batteryKwh: 71.8,
      rangeKm: 530,
      connectors: ['CCS2 (DC Fast)', 'Type 2 (AC)'],
    ),

    // 2W (08)
    VehicleCatalogItem(
      brand: 'Ather Energy',
      model: '450X (3.7 kWh)',
      category: VehicleCategory.twoWheeler,
      batteryKwh: 3.7,
      rangeKm: 150,
      connectors: ['LECCS (Ather Grid)', '3-Pin AC (16A)'],
    ),
    VehicleCatalogItem(
      brand: 'Ather Energy',
      model: '450 Apex',
      category: VehicleCategory.twoWheeler,
      batteryKwh: 3.7,
      rangeKm: 157,
      connectors: ['LECCS (Ather Grid)', '3-Pin AC (16A)'],
    ),
    VehicleCatalogItem(
      brand: 'Ather Energy',
      model: 'Rizta Z',
      category: VehicleCategory.twoWheeler,
      batteryKwh: 3.7,
      rangeKm: 159,
      connectors: ['LECCS (Ather Grid)', '3-Pin AC (16A)'],
    ),
    VehicleCatalogItem(
      brand: 'Ola Electric',
      model: 'S1 Pro Gen 2',
      category: VehicleCategory.twoWheeler,
      batteryKwh: 4.0,
      rangeKm: 195,
      connectors: ['Type 6 Hypercharger', '3-Pin AC (16A)'],
    ),
    VehicleCatalogItem(
      brand: 'Ola Electric',
      model: 'S1 Air',
      category: VehicleCategory.twoWheeler,
      batteryKwh: 3.0,
      rangeKm: 151,
      connectors: ['3-Pin AC (16A)'],
    ),
    VehicleCatalogItem(
      brand: 'Ola Electric',
      model: 'Roadster Pro',
      category: VehicleCategory.twoWheeler,
      batteryKwh: 8.0,
      rangeKm: 316,
      connectors: ['Type 6 Hypercharger', '3-Pin AC (16A)'],
    ),
    VehicleCatalogItem(
      brand: 'TVS Motor',
      model: 'iQube ST',
      category: VehicleCategory.twoWheeler,
      batteryKwh: 5.1,
      rangeKm: 150,
      connectors: ['3-Pin AC (16A)', 'Type 6 DC'],
    ),
    VehicleCatalogItem(
      brand: 'TVS Motor',
      model: 'iQube S',
      category: VehicleCategory.twoWheeler,
      batteryKwh: 3.4,
      rangeKm: 100,
      connectors: ['3-Pin AC (16A)'],
    ),
    VehicleCatalogItem(
      brand: 'TVS Motor',
      model: 'TVS X',
      category: VehicleCategory.twoWheeler,
      batteryKwh: 4.4,
      rangeKm: 140,
      connectors: ['3-Pin AC (16A)', 'SmartXonnect DC'],
    ),
    VehicleCatalogItem(
      brand: 'Bajaj',
      model: 'Chetak 3201',
      category: VehicleCategory.twoWheeler,
      batteryKwh: 3.2,
      rangeKm: 136,
      connectors: ['3-Pin AC (16A)'],
    ),
    VehicleCatalogItem(
      brand: 'Bajaj',
      model: 'Chetak 2903',
      category: VehicleCategory.twoWheeler,
      batteryKwh: 2.9,
      rangeKm: 123,
      connectors: ['3-Pin AC (16A)'],
    ),
    VehicleCatalogItem(
      brand: 'Ultraviolette',
      model: 'F77 Mach 2 Recon',
      category: VehicleCategory.twoWheeler,
      batteryKwh: 10.3,
      rangeKm: 323,
      connectors: ['Type 2 (AC)', 'UV Supernova DC'],
    ),

    // 3W (09)
    VehicleCatalogItem(
      brand: 'Mahindra Last Mile',
      model: 'Treo Zor',
      category: VehicleCategory.threeWheeler,
      batteryKwh: 7.37,
      rangeKm: 125,
      connectors: ['3-Pin AC (16A)', 'GB/T AC'],
    ),
    VehicleCatalogItem(
      brand: 'Mahindra Last Mile',
      model: 'Treo Plus',
      category: VehicleCategory.threeWheeler,
      batteryKwh: 10.24,
      rangeKm: 150,
      connectors: ['3-Pin AC (16A)'],
    ),
    VehicleCatalogItem(
      brand: 'Mahindra Last Mile',
      model: 'Zor Grand',
      category: VehicleCategory.threeWheeler,
      batteryKwh: 10.24,
      rangeKm: 153,
      connectors: ['3-Pin AC (16A)'],
    ),
    VehicleCatalogItem(
      brand: 'Piaggio',
      model: 'Ape E-City FX Max',
      category: VehicleCategory.threeWheeler,
      batteryKwh: 8.0,
      rangeKm: 145,
      connectors: ['3-Pin AC (16A)'],
    ),
    VehicleCatalogItem(
      brand: 'Piaggio',
      model: 'Ape E-Xtra FX',
      category: VehicleCategory.threeWheeler,
      batteryKwh: 8.0,
      rangeKm: 115,
      connectors: ['3-Pin AC (16A)'],
    ),
    VehicleCatalogItem(
      brand: 'Euler Motors',
      model: 'HiLoad EV',
      category: VehicleCategory.threeWheeler,
      batteryKwh: 12.96,
      rangeKm: 170,
      connectors: ['CCS2 (DC Fast)', '3-Pin AC (16A)'],
    ),
    VehicleCatalogItem(
      brand: 'Euler Motors',
      model: 'Storm EV',
      category: VehicleCategory.threeWheeler,
      batteryKwh: 18.0,
      rangeKm: 200,
      connectors: ['CCS2 (DC Fast)', '3-Pin AC (16A)'],
    ),
    VehicleCatalogItem(
      brand: 'Montra Electric',
      model: 'Super Auto ePV 2.0',
      category: VehicleCategory.threeWheeler,
      batteryKwh: 10.0,
      rangeKm: 203,
      connectors: ['3-Pin AC (16A)'],
    ),
    VehicleCatalogItem(
      brand: 'Altigreen',
      model: 'neEV High Deck',
      category: VehicleCategory.threeWheeler,
      batteryKwh: 11.0,
      rangeKm: 151,
      connectors: ['3-Pin AC (16A)'],
    ),

    // Bus (10)
    VehicleCatalogItem(
      brand: 'Olectra Greentech',
      model: 'K9 12m City',
      category: VehicleCategory.bus,
      batteryKwh: 324,
      rangeKm: 280,
      connectors: ['CCS2 Dual-Gun (DC)', 'GB/T DC'],
    ),
    VehicleCatalogItem(
      brand: 'Olectra Greentech',
      model: 'CX2 12m Coach',
      category: VehicleCategory.bus,
      batteryKwh: 360,
      rangeKm: 350,
      connectors: ['CCS2 Dual-Gun (DC)', 'GB/T DC'],
    ),
    VehicleCatalogItem(
      brand: 'Olectra Greentech',
      model: 'C9 9m Midi',
      category: VehicleCategory.bus,
      batteryKwh: 240,
      rangeKm: 210,
      connectors: ['CCS2 (DC Fast)'],
    ),
    VehicleCatalogItem(
      brand: 'Tata Motors',
      model: 'Starbus EV 9m',
      category: VehicleCategory.bus,
      batteryKwh: 186,
      rangeKm: 180,
      connectors: ['CCS2 Dual-Gun (DC)'],
    ),
    VehicleCatalogItem(
      brand: 'Tata Motors',
      model: 'Ultra EV 12m',
      category: VehicleCategory.bus,
      batteryKwh: 300,
      rangeKm: 250,
      connectors: ['CCS2 Dual-Gun (DC)'],
    ),
    VehicleCatalogItem(
      brand: 'Switch Mobility',
      model: 'EiV 12',
      category: VehicleCategory.bus,
      batteryKwh: 300,
      rangeKm: 300,
      connectors: ['CCS2 Dual-Gun (DC)'],
    ),
    VehicleCatalogItem(
      brand: 'Switch Mobility',
      model: 'EiV 22 Double Decker',
      category: VehicleCategory.bus,
      batteryKwh: 231,
      rangeKm: 250,
      connectors: ['CCS2 Dual-Gun (DC)'],
    ),
    VehicleCatalogItem(
      brand: 'JBM Auto',
      model: 'Eco-Life 12m',
      category: VehicleCategory.bus,
      batteryKwh: 300,
      rangeKm: 250,
      connectors: ['CCS2 Dual-Gun (DC)'],
    ),
    VehicleCatalogItem(
      brand: 'JBM Auto',
      model: 'Galaxy 12m Coach',
      category: VehicleCategory.bus,
      batteryKwh: 420,
      rangeKm: 400,
      connectors: ['CCS2 Dual-Gun (DC)'],
    ),
    VehicleCatalogItem(
      brand: 'PMI Electro',
      model: 'Regio E-12',
      category: VehicleCategory.bus,
      batteryKwh: 280,
      rangeKm: 220,
      connectors: ['CCS2 (DC Fast)', 'GB/T DC'],
    ),

    // Truck (11)
    VehicleCatalogItem(
      brand: 'Tata Motors',
      model: 'Ace EV',
      category: VehicleCategory.truck,
      batteryKwh: 21.3,
      rangeKm: 154,
      connectors: ['CCS2 (DC Fast)', 'Type 2 (AC)'],
    ),
    VehicleCatalogItem(
      brand: 'Tata Motors',
      model: 'Ultra E.9',
      category: VehicleCategory.truck,
      batteryKwh: 110,
      rangeKm: 150,
      connectors: ['CCS2 (DC Fast)'],
    ),
    VehicleCatalogItem(
      brand: 'Tata Motors',
      model: 'Prima E.55S',
      category: VehicleCategory.truck,
      batteryKwh: 453,
      rangeKm: 350,
      connectors: ['CCS2 Dual-Gun (DC)'],
    ),
    VehicleCatalogItem(
      brand: 'Switch Mobility',
      model: 'IeV4',
      category: VehicleCategory.truck,
      batteryKwh: 32.2,
      rangeKm: 130,
      connectors: ['CCS2 (DC Fast)', '3-Pin AC (16A)'],
    ),
    VehicleCatalogItem(
      brand: 'Switch Mobility',
      model: 'IeV3',
      category: VehicleCategory.truck,
      batteryKwh: 25.6,
      rangeKm: 140,
      connectors: ['3-Pin AC (16A)'],
    ),
    VehicleCatalogItem(
      brand: 'Euler Motors',
      model: 'Storm EV T1250',
      category: VehicleCategory.truck,
      batteryKwh: 18.0,
      rangeKm: 140,
      connectors: ['CCS2 (DC Fast)', '3-Pin AC (16A)'],
    ),
    VehicleCatalogItem(
      brand: 'Volvo Trucks',
      model: 'FH Electric',
      category: VehicleCategory.truck,
      batteryKwh: 540,
      rangeKm: 300,
      connectors: ['CCS2 (DC Fast)', 'MCS (Megawatt)'],
    ),
    VehicleCatalogItem(
      brand: 'Volvo Trucks',
      model: 'FM Electric',
      category: VehicleCategory.truck,
      batteryKwh: 450,
      rangeKm: 300,
      connectors: ['CCS2 (DC Fast)'],
    ),
    VehicleCatalogItem(
      brand: 'Olectra / BYD',
      model: 'E-Truck T9',
      category: VehicleCategory.truck,
      batteryKwh: 230,
      rangeKm: 220,
      connectors: ['CCS2 (DC Fast)', 'GB/T DC'],
    ),
  ];

  // Catalogue entries without a verified trim specification remain selectable;
  // their capacity and range are shown as unavailable instead of guessed.
  static const _requestedModels = <(VehicleCategory, String, String)>[
    (VehicleCategory.fourWheeler, 'Tata', 'Nexon EV'),
    (VehicleCategory.fourWheeler, 'Tata', 'Punch EV'),
    (VehicleCategory.fourWheeler, 'Tata', 'Tiago EV'),
    (VehicleCategory.fourWheeler, 'Tata', 'Tigor EV'),
    (VehicleCategory.fourWheeler, 'Tata', 'Curvv EV'),
    (VehicleCategory.fourWheeler, 'Tata', 'Harrier EV'),
    (VehicleCategory.fourWheeler, 'Tata', 'Sierra EV'),
    (VehicleCategory.fourWheeler, 'Mahindra', 'XUV400'),
    (VehicleCategory.fourWheeler, 'Mahindra', 'BE 6'),
    (VehicleCategory.fourWheeler, 'Mahindra', 'XEV 9e'),
    (VehicleCategory.fourWheeler, 'Mahindra', 'XUV.e8'),
    (VehicleCategory.fourWheeler, 'Mahindra', 'BE.05'),
    (VehicleCategory.fourWheeler, 'MG', 'ZS EV'),
    (VehicleCategory.fourWheeler, 'MG', 'Comet EV'),
    (VehicleCategory.fourWheeler, 'MG', 'Windsor EV'),
    (VehicleCategory.fourWheeler, 'Hyundai', 'Kona Electric'),
    (VehicleCategory.fourWheeler, 'Hyundai', 'Ioniq 5'),
    (VehicleCategory.fourWheeler, 'Hyundai', 'Ioniq 6'),
    (VehicleCategory.fourWheeler, 'Kia', 'EV6'),
    (VehicleCategory.fourWheeler, 'Kia', 'EV9'),
    (VehicleCategory.fourWheeler, 'BYD', 'Atto 3'),
    (VehicleCategory.fourWheeler, 'BYD', 'Seal'),
    (VehicleCategory.fourWheeler, 'BYD', 'Dolphin'),
    (VehicleCategory.fourWheeler, 'BYD', 'eMAX 7'),
    (VehicleCategory.fourWheeler, 'Citroen', 'eC3'),
    (VehicleCategory.fourWheeler, 'Citroen', 'eC3 Aircross'),
    (VehicleCategory.fourWheeler, 'Volvo', 'EX30'),
    (VehicleCategory.fourWheeler, 'Volvo', 'XC40 Recharge'),
    (VehicleCategory.fourWheeler, 'Volvo', 'C40 Recharge'),
    (VehicleCategory.fourWheeler, 'Volvo', 'EX90'),
    (VehicleCategory.fourWheeler, 'BMW', 'i4'),
    (VehicleCategory.fourWheeler, 'BMW', 'i5'),
    (VehicleCategory.fourWheeler, 'BMW', 'i7'),
    (VehicleCategory.fourWheeler, 'BMW', 'iX1'),
    (VehicleCategory.fourWheeler, 'BMW', 'iX'),
    (VehicleCategory.fourWheeler, 'BMW', 'iX3'),
    (VehicleCategory.fourWheeler, 'Mercedes-Benz', 'EQA'),
    (VehicleCategory.fourWheeler, 'Mercedes-Benz', 'EQB'),
    (VehicleCategory.fourWheeler, 'Mercedes-Benz', 'EQE'),
    (VehicleCategory.fourWheeler, 'Mercedes-Benz', 'EQS'),
    (VehicleCategory.fourWheeler, 'Mercedes-Benz', 'G580 EQ'),
    (VehicleCategory.fourWheeler, 'Audi', 'Q8 e-tron'),
    (VehicleCategory.fourWheeler, 'Audi', 'e-tron GT'),
    (VehicleCategory.fourWheeler, 'Audi', 'Q6 e-tron'),
    (VehicleCategory.fourWheeler, 'Tesla', 'Model 3'),
    (VehicleCategory.fourWheeler, 'Tesla', 'Model Y'),
    (VehicleCategory.fourWheeler, 'Tesla', 'Model S'),
    (VehicleCategory.fourWheeler, 'Tesla', 'Model X'),
    (VehicleCategory.fourWheeler, 'Tesla', 'Cybertruck'),
    (VehicleCategory.twoWheeler, 'Ola', 'S1 Air'),
    (VehicleCategory.twoWheeler, 'Ola', 'S1 X'),
    (VehicleCategory.twoWheeler, 'Ola', 'S1 Pro'),
    (VehicleCategory.twoWheeler, 'Ather', '450S'),
    (VehicleCategory.twoWheeler, 'Ather', '450X'),
    (VehicleCategory.twoWheeler, 'Ather', 'Rizta'),
    (VehicleCategory.twoWheeler, 'TVS', 'iQube'),
    (VehicleCategory.twoWheeler, 'TVS', 'X'),
    (VehicleCategory.twoWheeler, 'Bajaj', 'Chetak'),
    (VehicleCategory.twoWheeler, 'Hero', 'Vida V2'),
    (VehicleCategory.twoWheeler, 'Hero', 'Vida VX2'),
    (VehicleCategory.twoWheeler, 'Simple Energy', 'Simple One'),
    (VehicleCategory.twoWheeler, 'Ultraviolette', 'F77'),
    (VehicleCategory.twoWheeler, 'Revolt', 'RV400'),
    (VehicleCategory.twoWheeler, 'Revolt', 'RV1'),
    (VehicleCategory.twoWheeler, 'Oben', 'Rorr'),
    (VehicleCategory.twoWheeler, 'Tork', 'Kratos R'),
    (VehicleCategory.threeWheeler, 'Mahindra', 'Treo'),
    (VehicleCategory.threeWheeler, 'Mahindra', 'e-Alfa'),
    (VehicleCategory.threeWheeler, 'Piaggio', 'Ape E-City'),
    (VehicleCategory.threeWheeler, 'Euler', 'HiLoad Auto'),
    (VehicleCategory.threeWheeler, 'Altigreen', 'Auto'),
    (VehicleCategory.bus, 'Tata', 'Starbus EV'),
    (VehicleCategory.bus, 'Tata', 'Ultra EV'),
    (VehicleCategory.bus, 'Ashok Leyland', 'Switch EiV12'),
    (VehicleCategory.bus, 'Ashok Leyland', 'Switch EiV22'),
    (VehicleCategory.bus, 'Olectra', 'CX2'),
    (VehicleCategory.bus, 'Olectra', 'CX2 Intercity'),
    (VehicleCategory.bus, 'PMI', 'PMI E-Bus'),
    (VehicleCategory.truck, 'Tata', 'Ace EV'),
    (VehicleCategory.truck, 'Tata', 'Ultra EV Truck'),
    (VehicleCategory.truck, 'Ashok Leyland', 'BOSS EV'),
    (VehicleCategory.truck, 'Eicher', 'Pro EV'),
    (VehicleCategory.truck, 'Volvo', 'FH Electric'),
    (VehicleCategory.truck, 'Daimler', 'eActros'),
  ];

  static final _allCatalog = <VehicleCatalogItem>[
    ..._catalog,
    for (final (category, brand, model) in _requestedModels)
      if (!_catalog.any(
        (item) =>
            item.category == category &&
            item.brand.toLowerCase() == brand.toLowerCase() &&
            item.model.toLowerCase() == model.toLowerCase(),
      ))
        VehicleCatalogItem(
          brand: brand,
          model: model,
          category: category,
          batteryKwh: 0,
          rangeKm: 0,
          connectors: const [],
        ),
  ];

  static String _categoryName(VehicleCategory category) => switch (category) {
    VehicleCategory.fourWheeler => 'Cars',
    VehicleCategory.twoWheeler => 'Bikes',
    VehicleCategory.threeWheeler => 'Auto Rickshaw',
    VehicleCategory.bus => 'Electric Buses',
    VehicleCategory.truck => 'Trucks',
  };

  List<VehicleCatalogItem> get _searchResults {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return const [];
    return _allCatalog
        .where(
          (item) =>
              '${item.brand} ${item.model} ${_categoryName(item.category)}'
                  .toLowerCase()
                  .contains(query),
        )
        .take(8)
        .toList(growable: false);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _batteryController.dispose();
    _rangeController.dispose();
    super.dispose();
  }

  List<String> get _brandsForCategory {
    final brands = _allCatalog
        .where((e) => e.category == _selectedCategory)
        .map((e) => e.brand)
        .toSet()
        .toList();
    return brands.isEmpty ? ['Tata Motors'] : brands;
  }

  List<String> get _modelsForBrand {
    final models = _allCatalog
        .where(
          (e) => e.category == _selectedCategory && e.brand == _selectedBrand,
        )
        .map((e) => e.model)
        .toList();
    return models.isEmpty ? ['Nexon.ev LR'] : models;
  }

  VehicleCatalogItem get _activeCatalogItem {
    return _allCatalog.firstWhere(
      (e) =>
          e.category == _selectedCategory &&
          e.brand == _selectedBrand &&
          e.model == _selectedModel,
      orElse: () => _catalog.first,
    );
  }

  void _onCategoryTap(VehicleCategory category) {
    setState(() {
      _selectedCategory = category;
      _selectedBrand = _brandsForCategory.first;
      _selectedModel = _modelsForBrand.first;
      _hasExplicitSelection = false;
      _batteryController.clear();
      _rangeController.clear();
    });
  }

  void _selectCatalogItem(VehicleCatalogItem item) {
    setState(() {
      _selectedCategory = item.category;
      _selectedBrand = item.brand;
      _selectedModel = item.model;
      _hasExplicitSelection = true;
      _searchQuery = '';
      _searchController.clear();
      _batteryController.clear();
      _rangeController.clear();
    });
  }

  Future<void> _addToGarage() async {
    if (!_hasExplicitSelection) {
      _showChooseVehicleMessage();
      return;
    }
    final item = _activeCatalogItem;
    if (!_hasVehicleSpecifications(item)) {
      _showVehicleSpecificationMessage();
      return;
    }
    final state = EvAppScope.of(context);
    final newVehicle = EvVehicle(
      id: 'veh-${DateTime.now().millisecondsSinceEpoch}',
      category: item.category,
      brand: item.brand,
      model: item.model,
      batteryKwh: _batteryFor(item),
      rangeKm: _rangeFor(item),
      connectors: item.connectors,
    );
    final added = await state.addVehicle(newVehicle);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          added
              ? '${newVehicle.displayName} added to your garage'
              : '${newVehicle.displayName} is already in your garage',
        ),
      ),
    );
  }

  Future<void> _removeVehicle(EvVehicle vehicle) async {
    final appState = EvAppScope.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove vehicle?'),
        content: Text('Remove ${vehicle.displayName} from your garage?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await appState.removeVehicle(vehicle.id);
    }
  }

  Future<void> _saveAndContinue() async {
    if (!_hasExplicitSelection) {
      _showChooseVehicleMessage();
      return;
    }
    final item = _activeCatalogItem;
    if (!_hasVehicleSpecifications(item)) {
      _showVehicleSpecificationMessage();
      return;
    }
    final state = EvAppScope.of(context);
    await state.addVehicle(
      EvVehicle(
        id: 'veh-${DateTime.now().millisecondsSinceEpoch}',
        category: item.category,
        brand: item.brand,
        model: item.model,
        batteryKwh: _batteryFor(item),
        rangeKm: _rangeFor(item),
        connectors: item.connectors,
      ),
    );

    if (!mounted) return;
    if (widget.returnToCaller) {
      Navigator.of(context).pop();
    } else {
      context.go(EvRoutes.homeShell);
    }
  }

  Future<void> _selectGarageVehicle(EvVehicle vehicle) async {
    await EvAppScope.of(context).selectVehicle(vehicle);
    if (!mounted) return;
    final hasCompleteSpecifications =
        vehicle.batteryKwh > 0 && vehicle.rangeKm > 0;
    if (widget.returnToCaller && hasCompleteSpecifications) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _hasExplicitSelection = true;
      _selectedCategory = vehicle.category;
      _selectedBrand = vehicle.brand;
      _selectedModel = vehicle.model;
      _searchQuery = '';
      _searchController.clear();
      _batteryController.text = vehicle.batteryKwh > 0
          ? vehicle.batteryKwh.toString()
          : '';
      _rangeController.text = vehicle.rangeKm > 0
          ? vehicle.rangeKm.toString()
          : '';
    });
  }

  void _showChooseVehicleMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Search for a make or model, then select it first.'),
      ),
    );
  }

  bool _hasVehicleSpecifications(VehicleCatalogItem item) {
    final battery = item.batteryKwh > 0
        ? item.batteryKwh
        : _positiveBattery(_batteryController.text.trim());
    final range = item.rangeKm > 0
        ? item.rangeKm
        : _positiveRange(_rangeController.text.trim());
    return battery > 0 && range > 0;
  }

  void _showVehicleSpecificationMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Enter the battery capacity and rated range first.'),
      ),
    );
  }

  double _batteryFor(VehicleCatalogItem item) => item.batteryKwh > 0
      ? item.batteryKwh
      : _positiveBattery(_batteryController.text.trim());

  int _rangeFor(VehicleCatalogItem item) => item.rangeKm > 0
      ? item.rangeKm
      : _positiveRange(_rangeController.text.trim());

  double _positiveBattery(String value) {
    final parsed = double.tryParse(value);
    return parsed != null && parsed.isFinite && parsed > 0 ? parsed : 0;
  }

  int _positiveRange(String value) {
    final parsed = int.tryParse(value);
    return parsed != null && parsed > 0 ? parsed : 0;
  }

  @override
  Widget build(BuildContext context) {
    final appState = EvAppScope.of(context);
    final activeSpec = _activeCatalogItem;
    final isFleet =
        _selectedCategory == VehicleCategory.threeWheeler ||
        _selectedCategory == VehicleCategory.bus ||
        _selectedCategory == VehicleCategory.truck;

    return Scaffold(
      backgroundColor: EvColors.surface,
      body: EvMobileFrame(
        child: Column(
          children: [
            EvHeader(
              title: 'Vehicle Setup',
              subtitle: 'Add one or more EVs for smart matching',
              onBack: () => Navigator.of(context).pop(),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text('Vehicle Category', style: EvTextStyles.labelMd),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: VehicleCategory.values.map((cat) {
                        final selected = cat == _selectedCategory;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: InkWell(
                            onTap: () => _onCategoryTap(cat),
                            borderRadius: BorderRadius.circular(EvRadii.md),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 11,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? EvColors.primaryContainer
                                    : EvColors.surfaceContainer,
                                borderRadius: BorderRadius.circular(EvRadii.md),
                                border: Border.all(
                                  color: selected
                                      ? EvColors.primary
                                      : EvColors.outlineVariant,
                                  width: selected ? 2 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    cat.icon,
                                    size: 20,
                                    color: selected
                                        ? EvColors.primary
                                        : EvColors.secondaryText,
                                  ),
                                  const SizedBox(width: 7),
                                  Text(
                                    _categoryName(cat),
                                    style: EvTextStyles.labelSm.copyWith(
                                      color: selected
                                          ? EvColors.onPrimaryContainer
                                          : EvColors.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _searchController,
                    onChanged: (value) => setState(() {
                      _searchQuery = value;
                      if (value.isNotEmpty) _hasExplicitSelection = false;
                    }),
                    decoration: InputDecoration(
                      hintText: 'Search any make or model',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchQuery.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear search',
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _searchQuery = '';
                                  _hasExplicitSelection = false;
                                });
                              },
                              icon: const Icon(Icons.close),
                            ),
                    ),
                  ),
                  if (_searchQuery.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    if (_searchResults.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          'No matching EVs found. Try another make or model.',
                          style: EvTextStyles.bodySm,
                        ),
                      )
                    else
                      ..._searchResults.map(
                        (item) => Card(
                          color: EvColors.surfaceContainer,
                          child: ListTile(
                            leading: Icon(
                              item.category.icon,
                              color: EvColors.primary,
                            ),
                            title: Text(
                              item.model,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              '${item.brand} · ${_categoryName(item.category)}',
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => _selectCatalogItem(item),
                          ),
                        ),
                      ),
                  ],
                  const SizedBox(height: 14),
                  if (_hasExplicitSelection)
                    EvCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Selected vehicle',
                            style: EvTextStyles.labelSm.copyWith(
                              color: EvColors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${activeSpec.brand} ${activeSpec.model}',
                            style: EvTextStyles.headlineSm,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 12),
                          if (activeSpec.batteryKwh <= 0 ||
                              activeSpec.rangeKm <= 0) ...[
                            Text(
                              'This model has multiple trims. Add your vehicle’s exact figures for trip estimates.',
                              style: EvTextStyles.bodySm.copyWith(
                                color: EvColors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _batteryController,
                                    onChanged: (_) => setState(() {}),
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                          decimal: true,
                                        ),
                                    decoration: const InputDecoration(
                                      labelText: 'Battery kWh',
                                      hintText: 'Required',
                                      prefixIcon: Icon(
                                        Icons.battery_charging_full,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: TextField(
                                    controller: _rangeController,
                                    onChanged: (_) => setState(() {}),
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(
                                      labelText: 'Rated range km',
                                      hintText: 'Required',
                                      prefixIcon: Icon(Icons.route),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                          ],
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: EvColors.surfaceContainerLow,
                                    borderRadius: BorderRadius.circular(
                                      EvRadii.md,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Battery Capacity',
                                        style: EvTextStyles.labelSm.copyWith(
                                          color: EvColors.onSurfaceVariant,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        activeSpec.batteryKwh > 0
                                            ? '${activeSpec.batteryKwh} kWh'
                                            : 'Not listed',
                                        style: EvTextStyles.titleMd,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: EvColors.surfaceContainerLow,
                                    borderRadius: BorderRadius.circular(
                                      EvRadii.md,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Certified Range',
                                        style: EvTextStyles.labelSm.copyWith(
                                          color: EvColors.onSurfaceVariant,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        activeSpec.rangeKm > 0
                                            ? '${activeSpec.rangeKm} km'
                                            : 'Not listed',
                                        style: EvTextStyles.titleMd,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            activeSpec.connectors.isEmpty
                                ? 'Connector details not listed'
                                : 'Compatible Connectors',
                            style: EvTextStyles.labelMd,
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: activeSpec.connectors.map((c) {
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: EvColors.primaryContainer,
                                  borderRadius: BorderRadius.circular(
                                    EvRadii.full,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      c.contains('Type 2') || c.contains('AC')
                                          ? Icons.power
                                          : Icons.ev_station,
                                      size: 15,
                                      color: EvColors.onPrimaryContainer,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      c,
                                      style: EvTextStyles.labelMd.copyWith(
                                        color: EvColors.onPrimaryContainer,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    )
                  else
                    EvCard(
                      child: Row(
                        children: [
                          const Icon(Icons.search, color: EvColors.primary),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Search for a make or model, then select it to add your vehicle.',
                              style: EvTextStyles.bodySm,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${isFleet ? 'Your Fleet' : 'Your Garage'} (${appState.garage.length} Vehicles)',
                        style: EvTextStyles.labelMd,
                      ),
                      TextButton.icon(
                        onPressed: _hasExplicitSelection ? _addToGarage : null,
                        icon: const Icon(
                          Icons.add_circle,
                          size: 18,
                          color: EvColors.primary,
                        ),
                        label: Text(
                          'Add Another',
                          style: EvTextStyles.labelMd.copyWith(
                            color: EvColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (appState.garage.isEmpty)
                    EvCard(
                      child: Text(
                        'Your garage is empty. Search for your vehicle above to add it.',
                        style: EvTextStyles.bodySm,
                      ),
                    ),
                  ...appState.garage.map((veh) {
                    final isCurrent = appState.selectedVehicle.id == veh.id;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: EvCard(
                        padding: const EdgeInsets.all(12),
                        selected: isCurrent,
                        onTap: () => _selectGarageVehicle(veh),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: EvColors.lightGreen,
                                borderRadius: BorderRadius.circular(EvRadii.md),
                              ),
                              child: Icon(
                                veh.category.icon,
                                size: 22,
                                color: EvColors.primary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${veh.brand} ${veh.model}',
                                    style: EvTextStyles.titleMd,
                                  ),
                                  Text(
                                    '${veh.batteryKwh > 0 ? '${veh.batteryKwh} kWh' : 'Battery not listed'} · ${veh.rangeKm > 0 ? '${veh.rangeKm} km' : 'Range not listed'} · ${veh.connectors.isEmpty ? 'Connector not listed' : veh.connectors.first.split(' ').first}',
                                    style: EvTextStyles.bodySm,
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                EvStatusBadge(
                                  label: isCurrent ? 'Active' : 'Saved',
                                  backgroundColor: isCurrent
                                      ? EvColors.primaryContainer
                                      : EvColors.surfaceContainerLow,
                                  foregroundColor: isCurrent
                                      ? EvColors.onPrimaryContainer
                                      : EvColors.onSurfaceVariant,
                                ),
                                IconButton(
                                  tooltip: 'Remove ${veh.displayName}',
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () => _removeVehicle(veh),
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: EvColors.error,
                                    size: 20,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
            EvStickyFooter(
              child: EvPrimaryButton(
                label: 'Save & Explore Chargers',
                onPressed: _hasExplicitSelection &&
                        _hasVehicleSpecifications(_activeCatalogItem)
                    ? _saveAndContinue
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
