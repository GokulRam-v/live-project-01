import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

class LocalProfile {
  const LocalProfile(this.name, this.photo);

  final String name;
  final Uint8List? photo;
}

class LocalProfileStore {
  LocalProfileStore._();
  static final instance = LocalProfileStore._();
  Future<Database>? _database;

  Future<Database> get _db => _database ??= _open();

  Future<Database> _open() async {
    final directory = await getDatabasesPath();
    return openDatabase(
      path.join(directory, 'local_profiles.db'),
      version: 1,
      onCreate: (db, version) => db.execute(
        'CREATE TABLE profiles (uid TEXT PRIMARY KEY, name TEXT NOT NULL, photo BLOB)',
      ),
    );
  }

  Future<LocalProfile?> read(String uid) async {
    final db = await _db;
    final rows = await db.query('profiles', where: 'uid = ?', whereArgs: [uid]);
    if (rows.isEmpty) return null;
    return LocalProfile(
      rows.first['name'] as String,
      rows.first['photo'] as Uint8List?,
    );
  }

  Future<void> save(String uid, String name, Uint8List? photo) async {
    final db = await _db;
    await db.insert('profiles', {
      'uid': uid,
      'name': name,
      'photo': photo,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> delete(String uid) async {
    final db = await _db;
    await db.delete('profiles', where: 'uid = ?', whereArgs: [uid]);
  }
}

String localPhotoUrl(Uint8List? bytes) =>
    bytes == null ? '' : 'data:image/jpeg;base64,${base64Encode(bytes)}';

ImageProvider<Object>? profileImage(String photo) {
  if (photo.isEmpty) return null;
  if (photo.startsWith('data:image/')) {
    try {
      return MemoryImage(base64Decode(photo.substring(photo.indexOf(',') + 1)));
    } on FormatException {
      return null;
    }
  }
  return null;
}
