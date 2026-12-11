import '../models/audit_report.dart';
import '../models/audit_snapshot.dart';
import '../models/energy_usage.dart';
import '../models/household.dart';
import '../repositories/audit_repository.dart';
import '../repositories/device_repository.dart';
import 'electricity_calculator.dart';
import 'waste_detector.dart';

class AuditService {
  final ElectricityCalculator _calculator;
  final WasteDetector _detector;
  final DeviceRepository _devices;
  final AuditRepository? _audits;

  const AuditService(
    this._calculator,
    this._detector,
    this._devices,
    this._audits,
  );

  Future<AuditReport> buildReport() async {
    final devices = await _devices.getAll();
    final household = Household(devices);
    final usages = _calculator.usagesOf(household);
    final findings = _detector.detect(household);

    final wastefulDevices = findings.map((f) => f.device).toSet();
    EnergyUsage? mostWasteful;
    for (final usage in usages) {
      if (!wastefulDevices.contains(usage.device)) continue;
      if (mostWasteful == null || usage.share > mostWasteful.share) {
        mostWasteful = usage;
      }
    }

    return AuditReport(
      usages: usages,
      findings: findings,
      totalKwh: household.totalKwh(),
      totalCost: _calculator.totalCost(household),
      tariffPerKwh: _calculator.tariff,
      costMethod: _calculator.method,
      mostWasteful: mostWasteful,
    );
  }

  Future<void> saveReport(AuditReport report) async {
    final audits = _audits;
    if (audits == null) return;
    await audits.save(report);
  }

  Future<AuditSnapshot?> lastSnapshot() async {
    final audits = _audits;
    if (audits == null) return null;
    final snapshots = await audits.history();
    if (snapshots.isEmpty) return null;
    return snapshots.first;
  }
}
