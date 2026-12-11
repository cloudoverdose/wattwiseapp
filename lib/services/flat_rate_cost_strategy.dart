import '../core/defaults.dart';
import '../models/cost_method.dart';
import 'cost_strategy.dart';

class FlatRateCostStrategy extends CostStrategy {
  FlatRateCostStrategy([super.tariff = defaultTariffPerKwh]);

  @override
  CostMethod get method => CostMethod.flat;

  @override
  double cost(double kwh) {
    if (kwh <= 0) return 0.0;
    return kwh * tariff;
  }
}
