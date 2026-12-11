import 'cost_method.dart';

class AuditSnapshot {
  final DateTime createdAt;
  final double totalKwh;
  final double totalCost;
  final double tariffPerKwh;
  final CostMethod costMethod;
  final List<String> wastefulDevices;

  AuditSnapshot({
    required this.createdAt,
    required this.totalKwh,
    required this.totalCost,
    required this.tariffPerKwh,
    required this.costMethod,
    required List<String> wastefulDevices,
  }) : wastefulDevices = List.unmodifiable(wastefulDevices);
}
