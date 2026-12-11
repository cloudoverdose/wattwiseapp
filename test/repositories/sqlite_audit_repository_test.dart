import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:wattwise/data/app_database.dart';
import 'package:wattwise/exceptions/database_error.dart';
import 'package:wattwise/models/audit_report.dart';
import 'package:wattwise/models/cost_method.dart';
import 'package:wattwise/models/device.dart';
import 'package:wattwise/models/device_type.dart';
import 'package:wattwise/models/waste_finding.dart';
import 'package:wattwise/repositories/sqlite_audit_repository.dart';
import 'package:wattwise/repositories/sqlite_user_repository.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  AuditReport sampleReport(CostMethod method, {bool withFinding = true}) {
    final ac = Device.create(
      id: 1,
      type: DeviceType.ac,
      name: 'Air Conditioner',
      watt: 800,
      hoursPerDay: 9,
      daysPerMonth: 30,
    );
    return AuditReport(
      usages: const [],
      findings: withFinding
          ? [
              WasteFinding(
                device: ac,
                reasons: {WasteReason.highShare, WasteReason.overHours},
              ),
            ]
          : const [],
      totalKwh: 312.0,
      totalCost: method == CostMethod.flat ? 450746.4 : 491198.0,
      tariffPerKwh: 1444.70,
      costMethod: method,
    );
  }

  group('SqliteAuditRepository', () {
    test('saves and reads audit snapshots including cost_method', () async {
      final db = AppDatabase.forTesting();
      addTearDown(db.close);

      final member = await SqliteUserRepository(db).create(
        name: 'Nadin',
        email: 'nadin@example.com',
        passwordHash: 'hash',
        salt: 'salt',
      );
      final repo = SqliteAuditRepository(member.id, db);

      await repo.save(sampleReport(CostMethod.flat, withFinding: false));
      await repo.save(sampleReport(CostMethod.progressive));

      final snapshots = await repo.history();
      expect(snapshots.length, 2);
      expect(snapshots.first.costMethod, CostMethod.progressive);
      expect(snapshots.first.totalKwh, closeTo(312.0, 0.001));
      expect(snapshots.first.totalCost, closeTo(491198.0, 1));
      expect(snapshots.first.wastefulDevices, ['Air Conditioner']);

      expect(snapshots.last.costMethod, CostMethod.flat);
      expect(snapshots.last.wastefulDevices, isEmpty);
    });

    test('persists snapshots across database close and reopen', () async {
      final tempDir = await Directory.systemTemp.createTemp('wattwise_aud_');
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });
      final dbPath = p.join(tempDir.path, 'wattwise.db');

      final db1 = AppDatabase.forTesting(path: dbPath);
      final member = await SqliteUserRepository(db1).create(
        name: 'Nadin',
        email: 'nadin@example.com',
        passwordHash: 'hash',
        salt: 'salt',
      );
      await SqliteAuditRepository(member.id, db1)
          .save(sampleReport(CostMethod.flat));
      await db1.close();

      final db2 = AppDatabase.forTesting(path: dbPath);
      addTearDown(db2.close);
      final snapshots = await SqliteAuditRepository(member.id, db2).history();
      expect(snapshots.length, 1);
      expect(snapshots.first.costMethod, CostMethod.flat);
      expect(snapshots.first.wastefulDevices, ['Air Conditioner']);
    });

    test('wraps sqlite errors into DatabaseError', () async {
      final db = AppDatabase.forTesting();
      addTearDown(db.close);
      final repo = SqliteAuditRepository(1, db);

      final rawDb = await db.database;
      await rawDb.execute('DROP TABLE audit_records');
      expect(() => repo.history(), throwsA(isA<DatabaseError>()));
    });
  });
}
