import '../models/audit_report.dart';
import '../models/audit_snapshot.dart';
import 'audit_repository.dart';

class InMemoryAuditRepository implements AuditRepository {
  final List<AuditSnapshot> _snapshots = [];

  @override
  Future<void> save(AuditReport report) async {
    _snapshots.insert(
      0,
      AuditSnapshot(
        createdAt: DateTime.now(),
        totalKwh: report.totalKwh,
        totalCost: report.totalCost,
        tariffPerKwh: report.tariffPerKwh,
        costMethod: report.costMethod,
        wastefulDevices: report.findings
            .map((finding) => finding.device.name)
            .toList(),
      ),
    );
  }

  @override
  Future<List<AuditSnapshot>> history() async =>
      List<AuditSnapshot>.unmodifiable(_snapshots);
}
