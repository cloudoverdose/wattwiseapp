import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:wattwise/data/app_database.dart';
import 'package:wattwise/exceptions/database_error.dart';
import 'package:wattwise/repositories/sqlite_settings_repository.dart';
import 'package:wattwise/repositories/sqlite_user_repository.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('SqliteSettingsRepository', () {
    test('returns null before set and updates existing tariff', () async {
      final db = AppDatabase.forTesting();
      addTearDown(db.close);

      final member = await SqliteUserRepository(db).create(
        name: 'Nina',
        email: 'nina@example.com',
        passwordHash: 'hash',
        salt: 'salt',
      );
      final repo = SqliteSettingsRepository(member.id, db);

      expect(await repo.getTariff(), isNull);

      await repo.setTariff(1352.0);
      expect(await repo.getTariff(), closeTo(1352.0, 0.001));

      await repo.setTariff(1699.53);
      expect(await repo.getTariff(), closeTo(1699.53, 0.001));
    });

    test('persists tariff across database close and reopen', () async {
      final tempDir = await Directory.systemTemp.createTemp('wattwise_set_');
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
      await SqliteSettingsRepository(member.id, db1).setTariff(1699.53);
      await db1.close();

      final db2 = AppDatabase.forTesting(path: dbPath);
      addTearDown(db2.close);
      final tariff = await SqliteSettingsRepository(member.id, db2).getTariff();
      expect(tariff, closeTo(1699.53, 0.001));
    });

    test('wraps sqlite errors into DatabaseError', () async {
      final db = AppDatabase.forTesting();
      addTearDown(db.close);
      final repo = SqliteSettingsRepository(1, db);

      final rawDb = await db.database;
      await rawDb.execute('DROP TABLE settings');
      expect(() => repo.getTariff(), throwsA(isA<DatabaseError>()));
    });
  });
}
