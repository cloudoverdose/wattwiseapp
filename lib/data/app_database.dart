import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../exceptions/database_error.dart';

class AppDatabase {
  static final AppDatabase _instance = AppDatabase._internal();

  final String? _overridePath;
  Database? _database;

  factory AppDatabase() => _instance;

  AppDatabase._internal() : _overridePath = null;

  AppDatabase.forTesting({String? path})
      : _overridePath = path ?? inMemoryDatabasePath;

  Future<Database> get database async {
    final existing = _database;
    if (existing != null && existing.isOpen) {
      return existing;
    }
    final opened = await _open();
    _database = opened;
    return opened;
  }

  Future<Database> _open() async {
    try {
      final path = _overridePath ?? await _defaultPath();
      return await openDatabase(
        path,
        version: 1,
        singleInstance: _overridePath == null,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: _createTables,
      );
    } on DatabaseException {
      throw const DatabaseError();
    }
  }

  Future<String> _defaultPath() async {
    final directory = await getApplicationSupportDirectory();
    return p.join(directory.path, 'wattwise.db');
  }

  Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id            INTEGER PRIMARY KEY AUTOINCREMENT,
        name          TEXT    NOT NULL,
        email         TEXT    NOT NULL UNIQUE,
        password_hash TEXT    NOT NULL,
        salt          TEXT    NOT NULL,
        created_at    TEXT    NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE devices (
        id             INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id        INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
        type           TEXT    NOT NULL,
        name           TEXT    NOT NULL,
        watt           REAL    NOT NULL CHECK (watt > 0),
        hours_per_day  REAL    NOT NULL CHECK (hours_per_day BETWEEN 0 AND 24),
        days_per_month INTEGER NOT NULL CHECK (days_per_month BETWEEN 0 AND 31),
        created_at     TEXT    NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE audit_records (
        id                INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id           INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
        created_at        TEXT    NOT NULL,
        total_kwh         REAL    NOT NULL,
        total_cost        REAL    NOT NULL,
        tariff_per_kwh    REAL    NOT NULL,
        cost_method       TEXT    NOT NULL,
        wasteful_devices  TEXT    NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE settings (
        user_id        INTEGER PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
        tariff_per_kwh REAL    NOT NULL CHECK (tariff_per_kwh > 0)
      )
    ''');
  }

  Future<int> insert(
    String table,
    Map<String, Object?> values, {
    bool replace = false,
  }) async {
    try {
      final db = await database;
      return await db.insert(
        table,
        values,
        conflictAlgorithm: replace ? ConflictAlgorithm.replace : null,
      );
    } on DatabaseException {
      throw const DatabaseError();
    }
  }

  Future<List<Map<String, Object?>>> query(
    String table, {
    List<String>? columns,
    String? where,
    List<Object?>? whereArgs,
    String? orderBy,
    int? limit,
  }) async {
    try {
      final db = await database;
      return await db.query(
        table,
        columns: columns,
        where: where,
        whereArgs: whereArgs,
        orderBy: orderBy,
        limit: limit,
      );
    } on DatabaseException {
      throw const DatabaseError();
    }
  }

  Future<int> update(
    String table,
    Map<String, Object?> values, {
    String? where,
    List<Object?>? whereArgs,
  }) async {
    try {
      final db = await database;
      return await db.update(
        table,
        values,
        where: where,
        whereArgs: whereArgs,
      );
    } on DatabaseException {
      throw const DatabaseError();
    }
  }

  Future<int> delete(
    String table, {
    String? where,
    List<Object?>? whereArgs,
  }) async {
    try {
      final db = await database;
      return await db.delete(
        table,
        where: where,
        whereArgs: whereArgs,
      );
    } on DatabaseException {
      throw const DatabaseError();
    }
  }

  Future<void> close() async {
    final existing = _database;
    if (existing != null && existing.isOpen) {
      await existing.close();
    }
    _database = null;
  }
}
