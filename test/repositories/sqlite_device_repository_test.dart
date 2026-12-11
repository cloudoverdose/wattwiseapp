import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:wattwise/data/app_database.dart';
import 'package:wattwise/exceptions/database_error.dart';
import 'package:wattwise/models/device.dart';
import 'package:wattwise/models/device_type.dart';
import 'package:wattwise/repositories/sqlite_device_repository.dart';
import 'package:wattwise/repositories/sqlite_user_repository.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('SqliteDeviceRepository', () {
    test('enforces foreign keys and supports CRUD in memory', () async {
      final db = AppDatabase.forTesting();
      addTearDown(db.close);

      final rawDb = await db.database;
      final fkRows = await rawDb.rawQuery('PRAGMA foreign_keys');
      expect(fkRows.first.values.first, 1);

      final users = SqliteUserRepository(db);
      final member = await users.create(
        name: 'Nina',
        email: 'nina@example.com',
        passwordHash: 'hash',
        salt: 'salt',
      );
      final repo = SqliteDeviceRepository(member.id, db);

      final added = await repo.add(
        Device.create(
          type: DeviceType.ac,
          name: 'AC Kamar',
          watt: 800,
          hoursPerDay: 9,
          daysPerMonth: 30,
        ),
      );
      expect(added.id, isNotNull);

      var list = await repo.getAll();
      expect(list.length, 1);
      expect(list.first.name, 'AC Kamar');

      added.hoursPerDay = 7;
      await repo.update(added);
      list = await repo.getAll();
      expect(list.first.hoursPerDay, closeTo(7, 0.001));

      await repo.delete(added.id!);
      expect(await repo.getAll(), isEmpty);

      await repo.add(
        Device.create(
          type: DeviceType.fan,
          name: 'Fan',
          watt: 50,
          hoursPerDay: 5,
          daysPerMonth: 30,
        ),
      );
      await repo.clear();
      expect(await repo.getAll(), isEmpty);
    });

    test('persists devices across database close and reopen', () async {
      final tempDir = await Directory.systemTemp.createTemp('wattwise_dev_');
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });
      final dbPath = p.join(tempDir.path, 'wattwise.db');

      final db1 = AppDatabase.forTesting(path: dbPath);
      final member = await SqliteUserRepository(db1).create(
        name: 'Nina',
        email: 'nina@example.com',
        passwordHash: 'hash',
        salt: 'salt',
      );
      await SqliteDeviceRepository(member.id, db1).add(
        Device.create(
          type: DeviceType.refrigerator,
          name: 'Kulkas',
          watt: 100,
          hoursPerDay: 24,
          daysPerMonth: 30,
        ),
      );
      await db1.close();

      final db2 = AppDatabase.forTesting(path: dbPath);
      addTearDown(db2.close);
      final devices = await SqliteDeviceRepository(member.id, db2).getAll();
      expect(devices.length, 1);
      expect(devices.first.type, DeviceType.refrigerator);
      expect(devices.first.name, 'Kulkas');
    });

    test('wraps sqlite errors into DatabaseError', () async {
      final db = AppDatabase.forTesting();
      addTearDown(db.close);

      final repo = SqliteDeviceRepository(999, db);
      expect(
        () => repo.add(
          Device.create(
            type: DeviceType.lamp,
            name: 'Lamp',
            watt: 10,
            hoursPerDay: 5,
            daysPerMonth: 30,
          ),
        ),
        throwsA(isA<DatabaseError>()),
      );

      final rawDb = await db.database;
      await rawDb.execute('DROP TABLE devices');
      expect(() => repo.getAll(), throwsA(isA<DatabaseError>()));
    });
  });
}
