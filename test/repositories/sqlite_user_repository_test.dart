import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:wattwise/data/app_database.dart';
import 'package:wattwise/exceptions/database_error.dart';
import 'package:wattwise/exceptions/email_already_registered_error.dart';
import 'package:wattwise/repositories/sqlite_user_repository.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('SqliteUserRepository', () {
    test('creates user, normalizes email, and rejects duplicate email',
        () async {
      final db = AppDatabase.forTesting();
      addTearDown(db.close);
      final repo = SqliteUserRepository(db);

      final member = await repo.create(
        name: 'Nina',
        email: 'Nina@Example.COM',
        passwordHash: 'hashed',
        salt: 'salt123',
      );
      expect(member.id, greaterThan(0));
      expect(member.email, 'nina@example.com');

      final found = await repo.findByEmail('  NINA@example.com ');
      expect(found, isNotNull);
      expect(found!.userId, member.id);
      expect(found.passwordHash, 'hashed');
      expect(found.salt, 'salt123');

      expect(
        () => repo.create(
          name: 'Other',
          email: 'nina@example.com',
          passwordHash: 'h',
          salt: 's',
        ),
        throwsA(isA<EmailAlreadyRegisteredError>()),
      );
    });

    test('persists user across database close and reopen', () async {
      final tempDir = await Directory.systemTemp.createTemp('wattwise_usr_');
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });
      final dbPath = p.join(tempDir.path, 'wattwise.db');

      final db1 = AppDatabase.forTesting(path: dbPath);
      await SqliteUserRepository(db1).create(
        name: 'Denis',
        email: 'denis@example.com',
        passwordHash: 'hash',
        salt: 'salt',
      );
      await db1.close();

      final db2 = AppDatabase.forTesting(path: dbPath);
      addTearDown(db2.close);
      final found =
          await SqliteUserRepository(db2).findByEmail('denis@example.com');
      expect(found, isNotNull);
      expect(found!.name, 'Denis');
    });

    test('wraps sqlite errors into DatabaseError', () async {
      final db = AppDatabase.forTesting();
      addTearDown(db.close);
      final repo = SqliteUserRepository(db);

      final rawDb = await db.database;
      await rawDb.execute('DROP TABLE users');

      expect(
        () => repo.findByEmail('x@example.com'),
        throwsA(isA<DatabaseError>()),
      );
    });
  });
}
