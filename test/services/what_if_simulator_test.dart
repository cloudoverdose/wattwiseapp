import 'package:flutter_test/flutter_test.dart';
import 'package:wattwise/exceptions/error_code.dart';
import 'package:wattwise/exceptions/invalid_data_error.dart';
import 'package:wattwise/l10n/app_language.dart';
import 'package:wattwise/l10n/app_strings.dart';
import 'package:wattwise/models/device.dart';
import 'package:wattwise/models/device_type.dart';
import 'package:wattwise/models/household.dart';
import 'package:wattwise/services/electricity_calculator.dart';
import 'package:wattwise/services/flat_rate_cost_strategy.dart';
import 'package:wattwise/services/sample_data.dart';
import 'package:wattwise/services/scenario.dart';
import 'package:wattwise/services/what_if_simulator.dart';

Household _sampleHouseholdWithIds() {
  final en = AppStrings.of(AppLanguage.en);
  final raw = SampleData.devices(en);
  return Household([
    for (var i = 0; i < raw.length; i++)
      Device.create(
        id: i + 1,
        type: raw[i].type,
        name: raw[i].name,
        watt: raw[i].watt,
        hoursPerDay: raw[i].hoursPerDay,
        daysPerMonth: raw[i].daysPerMonth,
      ),
  ]);
}

void main() {
  final simulator = WhatIfSimulator(
    ElectricityCalculator(FlatRateCostStrategy()),
  );

  group('WhatIfSimulator', () {
    test('scenarios 1-3 match PRD 7.7 and leave original household unchanged',
        () {
      final household = _sampleHouseholdWithIds();
      final ac = household.devices.firstWhere((d) => d.type == DeviceType.ac);
      final fan = household.devices.firstWhere((d) => d.type == DeviceType.fan);
      final washer = household.devices
          .firstWhere((d) => d.type == DeviceType.washingMachine);

      // Scenario 1: AC 9h -> 7h
      final s1 = simulator.simulate(
        household,
        Scenario(deviceId: ac.id!, newHoursPerDay: 7),
      );
      expect(s1.kwhBefore, closeTo(312.0, 0.001));
      expect(s1.kwhAfter, closeTo(264.0, 0.001));
      expect(s1.kwhSaved, closeTo(48.0, 0.001));
      expect(s1.costBefore, closeTo(450746, 1));
      expect(s1.costAfter, closeTo(381401, 1));
      expect(s1.costSaved, closeTo(69346, 1));

      // Scenario 2: Fan 8h -> 4h
      final s2 = simulator.simulate(
        household,
        Scenario(deviceId: fan.id!, newHoursPerDay: 4),
      );
      expect(s2.kwhSaved, closeTo(6.0, 0.001));
      expect(s2.costSaved, closeTo(8668, 1));

      // Scenario 3: Washing Machine 12d -> 6d
      final s3 = simulator.simulate(
        household,
        Scenario(deviceId: washer.id!, newDaysPerMonth: 6),
      );
      expect(s3.kwhSaved, closeTo(2.4, 0.001));
      expect(s3.costSaved, closeTo(3467, 1));

      // Original household unchanged (B6)
      expect(household.totalKwh(), closeTo(312.0, 0.001));
      expect(ac.hoursPerDay, closeTo(9.0, 0.001));
      expect(fan.hoursPerDay, closeTo(8.0, 0.001));
      expect(washer.daysPerMonth, 12);
    });

    test('increasing usage yields negative savings', () {
      final household = _sampleHouseholdWithIds();
      final ac = household.devices.firstWhere((d) => d.type == DeviceType.ac);

      final result = simulator.simulate(
        household,
        Scenario(deviceId: ac.id!, newHoursPerDay: 11),
      );
      expect(result.kwhAfter, greaterThan(result.kwhBefore));
      expect(result.kwhSaved, closeTo(-48.0, 0.001));
      expect(result.costSaved, lessThan(0));
    });

    test('throws ArgumentError when deviceId is not found', () {
      final household = _sampleHouseholdWithIds();

      expect(
        () => simulator.simulate(
          household,
          const Scenario(deviceId: 999, newHoursPerDay: 5),
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('propagates InvalidDataError on invalid scenario values', () {
      final household = _sampleHouseholdWithIds();
      final ac = household.devices.firstWhere((d) => d.type == DeviceType.ac);

      expect(
        () => simulator.simulate(
          household,
          Scenario(deviceId: ac.id!, newHoursPerDay: 25),
        ),
        throwsA(
          isA<InvalidDataError>()
              .having((e) => e.code, 'code', ErrorCode.invalidHours),
        ),
      );
      expect(ac.hoursPerDay, closeTo(9.0, 0.001));
    });
  });
}
