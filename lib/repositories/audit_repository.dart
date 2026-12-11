import '../models/audit_report.dart';
import '../models/audit_snapshot.dart';

abstract class AuditRepository {
  Future<void> save(AuditReport report);
  Future<List<AuditSnapshot>> history();
}
