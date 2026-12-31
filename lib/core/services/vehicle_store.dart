import 'dart:convert';

import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../../models/ev_models.dart';

class StoredGarage {
  const StoredGarage({required this.vehicles, required this.selectedVehicleId});

  final List<EvVehicle> vehicles;
  final String? selectedVehicleId;
}

/// Persists the local vehicle garage and active vehicle in SQLite.
class VehicleStore {
  VehicleStore._();

  static final instance = VehicleStore._();
  Future<Database>? _database;

  Future<Database> get _db => _database ??= _open();

  Future<Database> _open() async {
    final directory = await getDatabasesPath();
    return openDatabase(
      path.join(directory, 'ev_app_local.db'),
      version: 2,
      onCreate: (db, version) async {
        await _createVehicleTable(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE vehicles RENAME TO vehicles_legacy');
          await _createVehicleTable(db);
          await db.execute('''
            INSERT INTO vehicles (
              user_id, id, category, brand, model, battery_kwh, range_km,
              connectors, current_soc, is_selected
            )
            SELECT '', id, category, brand, model, battery_kwh, range_km,
              connectors, current_soc, is_selected
            FROM vehicles_legacy
          ''');
          await db.execute('DROP TABLE vehicles_legacy');
        }
      },
    );
  }

  Future<void> _createVehicleTable(DatabaseExecutor db) => db.execute('''
    CREATE TABLE vehicles (
      user_id TEXT NOT NULL,
      id TEXT NOT NULL,
      category TEXT NOT NULL,
      brand TEXT NOT NULL,
      model TEXT NOT NULL,
      battery_kwh REAL NOT NULL,
      range_km INTEGER NOT NULL,
      connectors TEXT NOT NULL,
      current_soc INTEGER NOT NULL,
      is_selected INTEGER NOT NULL DEFAULT 0,
      PRIMARY KEY (user_id, id)
    )
  ''');

  Future<StoredGarage> readGarage(String userId) async {
    final db = await _db;
    var rows = await db.query(
      'vehicles',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'rowid DESC',
    );
    // Preserve garages created by the earlier unscoped local-storage version
    // by assigning them to the first signed-in account that opens the app.
    if (rows.isEmpty && userId != '__guest__') {
      final legacyRows = await db.query(
        'vehicles',
        where: "user_id = ''",
        orderBy: 'rowid DESC',
      );
      if (legacyRows.isNotEmpty) {
        await db.update(
          'vehicles',
          {'user_id': userId},
          where: "user_id = ''",
        );
        rows = await db.query(
          'vehicles',
          where: 'user_id = ?',
          whereArgs: [userId],
          orderBy: 'rowid DESC',
        );
      }
    }
    final vehicles = <EvVehicle>[];
    String? selectedId;
    for (final row in rows) {
      final categoryName = row['category'] as String;
      final category = VehicleCategory.values.firstWhere(
        (item) => item.name == categoryName,
        orElse: () => VehicleCategory.fourWheeler,
      );
      final decoded = jsonDecode(row['connectors'] as String);
      vehicles.add(
        EvVehicle(
          id: row['id'] as String,
          category: category,
          brand: row['brand'] as String,
          model: row['model'] as String,
          batteryKwh: (row['battery_kwh'] as num).toDouble(),
          rangeKm: row['range_km'] as int,
          connectors: decoded is List
              ? decoded.whereType<String>().toList(growable: false)
              : const [],
          currentSoc: row['current_soc'] as int,
        ),
      );
      if (row['is_selected'] == 1) selectedId = row['id'] as String;
    }
    return StoredGarage(vehicles: vehicles, selectedVehicleId: selectedId);
  }

  Future<void> writeGarage(
    String userId,
    List<EvVehicle> vehicles,
    String? selectedId,
  ) async {
    final db = await _db;
    await db.transaction((txn) async {
      await txn.delete('vehicles', where: 'user_id = ?', whereArgs: [userId]);
      // Rows are read newest-first, so write the list in reverse to preserve
      // the order shown in the garage after the next launch.
      for (final vehicle in vehicles.reversed) {
        await txn.insert('vehicles', {
          'user_id': userId,
          'id': vehicle.id,
          'category': vehicle.category.name,
          'brand': vehicle.brand,
          'model': vehicle.model,
          'battery_kwh': vehicle.batteryKwh,
          'range_km': vehicle.rangeKm,
          'connectors': jsonEncode(vehicle.connectors),
          'current_soc': vehicle.currentSoc,
          'is_selected': vehicle.id == selectedId ? 1 : 0,
        });
      }
    });
  }
}
