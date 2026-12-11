import '../models/household.dart';
import 'electricity_calculator.dart';
import 'scenario.dart';
import 'what_if_result.dart';

class WhatIfSimulator {
  final ElectricityCalculator _calculator;

  const WhatIfSimulator(this._calculator);

  WhatIfResult simulate(Household household, Scenario scenario) {
    final simulated = household.copy();
    final target = simulated.findById(scenario.deviceId);
    if (target == null) {
      throw ArgumentError.value(
        scenario.deviceId,
        'deviceId',
        'Device not found in household',
      );
    }

    if (scenario.newHoursPerDay != null) {
      target.hoursPerDay = scenario.newHoursPerDay!;
    }
    if (scenario.newDaysPerMonth != null) {
      target.daysPerMonth = scenario.newDaysPerMonth!;
    }

    return WhatIfResult(
      kwhBefore: household.totalKwh(),
      kwhAfter: simulated.totalKwh(),
      costBefore: _calculator.totalCost(household),
      costAfter: _calculator.totalCost(simulated),
    );
  }
}
