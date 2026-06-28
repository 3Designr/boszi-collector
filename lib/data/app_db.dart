import 'dart:io';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AppDb {
  AppDb._();
  static final AppDb instance = AppDb._();

  static const _dbName = 'boszi_collector.db';
  // ✅ 1. INCREMENT THE DATABASE VERSION
  static const _dbVersion = 6;

  Database? _database;

  Future<void> init() async {
    await db;
  }

  Future<Database> get db async {
    final existing = _database;
    if (existing != null) return existing;

    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, _dbName);

    final fileExists = File(path).existsSync();
    // ignore: avoid_print
    print('DB PATH => $path | exists=$fileExists');

    final database = await openDatabase(
      path,
      version: _dbVersion,
      onCreate: (db, version) async {
        // Create the 'people' table
        await db.execute('''
CREATE TABLE people (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  gender TEXT NOT NULL,
  active INTEGER NOT NULL DEFAULT 1,
  address TEXT,
  phone TEXT,
  mon_l INTEGER NOT NULL DEFAULT 0, mon_a INTEGER NOT NULL DEFAULT 0, mon_b INTEGER NOT NULL DEFAULT 0, mon_c INTEGER NOT NULL DEFAULT 0,
  tue_l INTEGER NOT NULL DEFAULT 0, tue_a INTEGER NOT NULL DEFAULT 0, tue_b INTEGER NOT NULL DEFAULT 0, tue_c INTEGER NOT NULL DEFAULT 0,
  wed_l INTEGER NOT NULL DEFAULT 0, wed_a INTEGER NOT NULL DEFAULT 0, wed_b INTEGER NOT NULL DEFAULT 0, wed_c INTEGER NOT NULL DEFAULT 0, wed_s INTEGER NOT NULL DEFAULT 0,
  thu_l INTEGER NOT NULL DEFAULT 0, thu_a INTEGER NOT NULL DEFAULT 0, thu_b INTEGER NOT NULL DEFAULT 0, thu_c INTEGER NOT NULL DEFAULT 0,
  fri_l INTEGER NOT NULL DEFAULT 0, fri_a INTEGER NOT NULL DEFAULT 0, fri_b INTEGER NOT NULL DEFAULT 0, fri_c INTEGER NOT NULL DEFAULT 0, fri_s INTEGER NOT NULL DEFAULT 0,
  mon_a_half INTEGER NOT NULL DEFAULT 0, mon_b_half INTEGER NOT NULL DEFAULT 0, mon_c_half INTEGER NOT NULL DEFAULT 0,
  tue_a_half INTEGER NOT NULL DEFAULT 0, tue_b_half INTEGER NOT NULL DEFAULT 0, tue_c_half INTEGER NOT NULL DEFAULT 0,
  wed_a_half INTEGER NOT NULL DEFAULT 0, wed_b_half INTEGER NOT NULL DEFAULT 0, wed_c_half INTEGER NOT NULL DEFAULT 0,
  thu_a_half INTEGER NOT NULL DEFAULT 0, thu_b_half INTEGER NOT NULL DEFAULT 0, thu_c_half INTEGER NOT NULL DEFAULT 0,
  fri_a_half INTEGER NOT NULL DEFAULT 0, fri_b_half INTEGER NOT NULL DEFAULT 0, fri_c_half INTEGER NOT NULL DEFAULT 0
  ,
  mon_a_full INTEGER NOT NULL DEFAULT 0, mon_a_half_qty INTEGER NOT NULL DEFAULT 0,
  mon_b_full INTEGER NOT NULL DEFAULT 0, mon_b_half_qty INTEGER NOT NULL DEFAULT 0,
  mon_c_full INTEGER NOT NULL DEFAULT 0, mon_c_half_qty INTEGER NOT NULL DEFAULT 0,
  tue_a_full INTEGER NOT NULL DEFAULT 0, tue_a_half_qty INTEGER NOT NULL DEFAULT 0,
  tue_b_full INTEGER NOT NULL DEFAULT 0, tue_b_half_qty INTEGER NOT NULL DEFAULT 0,
  tue_c_full INTEGER NOT NULL DEFAULT 0, tue_c_half_qty INTEGER NOT NULL DEFAULT 0,
  wed_a_full INTEGER NOT NULL DEFAULT 0, wed_a_half_qty INTEGER NOT NULL DEFAULT 0,
  wed_b_full INTEGER NOT NULL DEFAULT 0, wed_b_half_qty INTEGER NOT NULL DEFAULT 0,
  wed_c_full INTEGER NOT NULL DEFAULT 0, wed_c_half_qty INTEGER NOT NULL DEFAULT 0,
  thu_a_full INTEGER NOT NULL DEFAULT 0, thu_a_half_qty INTEGER NOT NULL DEFAULT 0,
  thu_b_full INTEGER NOT NULL DEFAULT 0, thu_b_half_qty INTEGER NOT NULL DEFAULT 0,
  thu_c_full INTEGER NOT NULL DEFAULT 0, thu_c_half_qty INTEGER NOT NULL DEFAULT 0,
  fri_a_full INTEGER NOT NULL DEFAULT 0, fri_a_half_qty INTEGER NOT NULL DEFAULT 0,
  fri_b_full INTEGER NOT NULL DEFAULT 0, fri_b_half_qty INTEGER NOT NULL DEFAULT 0,
  fri_c_full INTEGER NOT NULL DEFAULT 0, fri_c_half_qty INTEGER NOT NULL DEFAULT 0
);
''');
        // ✅ 2. CREATE THE 'menu' TABLE FOR NEW INSTALLS
        await db.execute('''
CREATE TABLE menu (
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL
);
''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        // v2: add half-columns
        if (oldVersion < 2) {
          // ... (existing v2 migration code remains the same)
          await _addColumnIfMissing(db, 'people', 'mon_a_half', 'INTEGER NOT NULL DEFAULT 0');
          await _addColumnIfMissing(db, 'people', 'mon_b_half', 'INTEGER NOT NULL DEFAULT 0');
          await _addColumnIfMissing(db, 'people', 'mon_c_half', 'INTEGER NOT NULL DEFAULT 0');
          await _addColumnIfMissing(db, 'people', 'tue_a_half', 'INTEGER NOT NULL DEFAULT 0');
          await _addColumnIfMissing(db, 'people', 'tue_b_half', 'INTEGER NOT NULL DEFAULT 0');
          await _addColumnIfMissing(db, 'people', 'tue_c_half', 'INTEGER NOT NULL DEFAULT 0');
          await _addColumnIfMissing(db, 'people', 'wed_a_half', 'INTEGER NOT NULL DEFAULT 0');
          await _addColumnIfMissing(db, 'people', 'wed_b_half', 'INTEGER NOT NULL DEFAULT 0');
          await _addColumnIfMissing(db, 'people', 'wed_c_half', 'INTEGER NOT NULL DEFAULT 0');
          await _addColumnIfMissing(db, 'people', 'thu_a_half', 'INTEGER NOT NULL DEFAULT 0');
          await _addColumnIfMissing(db, 'people', 'thu_b_half', 'INTEGER NOT NULL DEFAULT 0');
          await _addColumnIfMissing(db, 'people', 'thu_c_half', 'INTEGER NOT NULL DEFAULT 0');
          await _addColumnIfMissing(db, 'people', 'fri_a_half', 'INTEGER NOT NULL DEFAULT 0');
          await _addColumnIfMissing(db, 'people', 'fri_b_half', 'INTEGER NOT NULL DEFAULT 0');
          await _addColumnIfMissing(db, 'people', 'fri_c_half', 'INTEGER NOT NULL DEFAULT 0');
        }

        // v3: add address/phone
        if (oldVersion < 3) {
          // ... (existing v3 migration code remains the same)
          await _addColumnIfMissing(db, 'people', 'address', 'TEXT');
          await _addColumnIfMissing(db, 'people', 'phone', 'TEXT');
        }

        // ✅ 3. ADD MIGRATION FOR VERSION 4 (add the menu table)
        if (oldVersion < 4) {
          await db.execute('''
CREATE TABLE menu (
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL
);
''');
        }

        // v5: add sweets columns (only used on Wednesday/Friday)
        if (oldVersion < 5) {
          await _addColumnIfMissing(db, 'people', 'wed_s', 'INTEGER NOT NULL DEFAULT 0');
          await _addColumnIfMissing(db, 'people', 'fri_s', 'INTEGER NOT NULL DEFAULT 0');
        }

        // v6: split A/B/C portions into separate full + half quantities
        if (oldVersion < 6) {
          await _addSplitPortionColumns(db);
          await _migrateLegacyPortionData(db);
        }
      },
    );

    _database = database;
    return database;
  }

  // ... _addColumnIfMissing method remains the same ...
  Future<void> _addColumnIfMissing(Database db, String table, String column, String definition) async {
    final info = await db.rawQuery('PRAGMA table_info($table)');
    final exists = info.any((row) => row['name'] == column);
    if (exists) return;
    await db.execute('ALTER TABLE $table ADD COLUMN $column $definition;');
  }

  Future<void> _addSplitPortionColumns(Database db) async {
    const days = ['mon', 'tue', 'wed', 'thu', 'fri'];
    const menus = ['a', 'b', 'c'];

    for (final day in days) {
      for (final menu in menus) {
        await _addColumnIfMissing(
          db,
          'people',
          '${day}_${menu}_full',
          'INTEGER NOT NULL DEFAULT 0',
        );
        await _addColumnIfMissing(
          db,
          'people',
          '${day}_${menu}_half_qty',
          'INTEGER NOT NULL DEFAULT 0',
        );
      }
    }
  }

  Future<void> _migrateLegacyPortionData(Database db) async {
    const days = ['mon', 'tue', 'wed', 'thu', 'fri'];
    const menus = ['a', 'b', 'c'];

    for (final day in days) {
      for (final menu in menus) {
        final qtyCol = '${day}_${menu}';
        final halfFlagCol = '${day}_${menu}_half';
        final fullCol = '${day}_${menu}_full';
        final halfQtyCol = '${day}_${menu}_half_qty';

        await db.rawUpdate('''
UPDATE people
SET
  $fullCol = CASE WHEN $halfFlagCol = 1 THEN 0 ELSE $qtyCol END,
  $halfQtyCol = CASE WHEN $halfFlagCol = 1 THEN $qtyCol ELSE 0 END
WHERE $qtyCol > 0 AND $fullCol = 0 AND $halfQtyCol = 0
''');
      }
    }
  }

  // ✅ 4. ADD METHODS TO GET AND SET MENU ITEMS

  /// Fetches all menu items from the database and returns them as a Map.
  Future<Map<String, String>> getAllMenuItems() async {
    final database = await db;
    final List<Map<String, dynamic>> maps = await database.query('menu');
    return {for (var map in maps) map['key']: map['value']};
  }

  /// Saves or updates a single menu item in the database.
  Future<void> setMenuItem(String key, String value) async {
    final database = await db;
    await database.insert(
      'menu',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
