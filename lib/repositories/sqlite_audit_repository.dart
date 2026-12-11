import '../data/app_database.dart';
import '../models/audit_report.dart';
import '../models/audit_snapshot.dart';
import '../models/cost_method.dart';
import 'audit_repository.dart';

class SqliteAuditRepository implements AuditRepository {
  final int userId;
  final AppDatabase _db;

  SqliteAuditRepository(this.userId, [AppDatabase? db])
      : _db = db ?? AppDatabase();

  @override
  Future<void> save(AuditReport report) async {
    final wastefulNames =
        report.findings.map((finding) => finding.device.name).join(',');
    await _db.insert('audit_records', {
      'user_id': userId,
      'created_at': DateTime.now().toIso8601String(),
      'total_kwh': report.totalKwh,
      'total_cost': report.totalCost,
      'tariff_per_kwh': report.tariffPerKwh,
      'cost_method': report.costMethod.name,
      'wasteful_devices': wastefulNames,
    });
  }

  @override
  Future<List<AuditSnapshot>> history() async {
    final rows = await _db.query(
      'audit_records',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC, id DESC',
    );
    return rows.map(_fromRow).toList();
  }

  AuditSnapshot _fromRow(Map<String, Object?> row) {
    final rawDevices = (row['wasteful_devices'] as String).trim();
    final wastefulDevices = rawDevices.isEmpty
        ? <String>[]
        : rawDevices
            .split(',')
            .map((name) => name.trim())
            .where((name) => name.isNotEmpty)
            .toList();

    return AuditSnapshot(
      createdAt: DateTime.parse(row['created_at'] as String),
      totalKwh: (row['total_kwh'] as num).toDouble(),
      totalCost: (row['total_cost'] as num).toDouble(),
      tariffPerKwh: (row['tariff_per_kwh'] as num).toDouble(),
      costMethod: CostMethod.values.byName(row['cost_method'] as String),
      wastefulDevices: wastefulDevices,
    );
  }
}
