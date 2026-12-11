import '../core/defaults.dart';
import '../models/cost_method.dart';
import 'cost_strategy.dart';

class BlockRateCostStrategy extends CostStrategy {
  final double blockLimitKwh;
  final double overLimitMultiplier;

  BlockRateCostStrategy([
    super.tariff = defaultTariffPerKwh,
    this.blockLimitKwh = progressiveBlockLimitKwh,
    this.overLimitMultiplier = progressiveOverLimitMultiplier,
  ]);

  @override
  CostMethod get method => CostMethod.progressive;

  @override
  double cost(double kwh) {
    if (kwh <= 0) return 0.0;
    if (kwh <= blockLimitKwh) return kwh * tariff;
    final overLimitKwh = kwh - blockLimitKwh;
    return (blockLimitKwh * tariff) +
        (overLimitKwh * tariff * overLimitMultiplier);
  }
}
