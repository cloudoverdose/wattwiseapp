import '../models/cost_method.dart';
import '../models/energy_usage.dart';
import '../models/household.dart';
import 'cost_strategy.dart';

class ElectricityCalculator {
  final CostStrategy _strategy;

  const ElectricityCalculator(this._strategy);

  CostMethod get method => _strategy.method;
  double get tariff => _strategy.tariff;

  double totalCost(Household household) =>
      _strategy.cost(household.totalKwh());

  List<EnergyUsage> usagesOf(Household household) {
    final totalKwh = household.totalKwh();
    final total = _strategy.cost(totalKwh);
    return household.devices.map((device) {
      final kwh = device.monthlyKwh();
      final share = totalKwh == 0 ? 0.0 : kwh / totalKwh;
      return EnergyUsage(
        device: device,
        kwh: kwh,
        cost: total * share,
        share: share,
      );
    }).toList();
  }
}
