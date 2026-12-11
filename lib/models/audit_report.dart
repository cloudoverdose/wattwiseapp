import 'cost_method.dart';
import 'energy_usage.dart';
import 'waste_finding.dart';

class AuditReport {
  final List<EnergyUsage> usages;
  final List<WasteFinding> findings;
  final double totalKwh;
  final double totalCost;
  final double tariffPerKwh;
  final CostMethod costMethod;
  final EnergyUsage? mostWasteful;

  AuditReport({
    required List<EnergyUsage> usages,
    required List<WasteFinding> findings,
    required this.totalKwh,
    required this.totalCost,
    required this.tariffPerKwh,
    required this.costMethod,
    this.mostWasteful,
  })  : usages = List.unmodifiable(usages),
        findings = List.unmodifiable(findings);
}
