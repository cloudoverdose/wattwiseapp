import 'package:flutter_test/flutter_test.dart';
import 'package:wattwise/core/defaults.dart';
import 'package:wattwise/exceptions/error_code.dart';
import 'package:wattwise/exceptions/invalid_data_error.dart';
import 'package:wattwise/l10n/app_language.dart';
import 'package:wattwise/l10n/app_strings.dart';
import 'package:wattwise/models/cost_method.dart';
import 'package:wattwise/models/device.dart';
import 'package:wattwise/models/device_type.dart';
import 'package:wattwise/models/household.dart';
import 'package:wattwise/services/block_rate_cost_strategy.dart';
import 'package:wattwise/services/electricity_calculator.dart';
import 'package:wattwise/services/flat_rate_cost_strategy.dart';
import 'package:wattwise/services/sample_data.dart';

void main() {
  final en = AppStrings.of(AppLanguage.en);
  final id = AppStrings.of(AppLanguage.id);

  group('SampleData', () {
    test('builds 5 sample devices totaling 312 kWh in both languages', () {
      final enHousehold = Household(SampleData.devices(en));
      final idHousehold = Household(SampleData.devices(id));

      expect(enHousehold.devices.length, 5);
      expect(idHousehold.devices.length, 5);
      expect(enHousehold.devices.first.name, 'Air Conditioner');
      expect(idHousehold.devices.first.name, 'AC');
      expect(enHousehold.totalKwh(), closeTo(312.0, 0.001));
      expect(idHousehold.totalKwh(), closeTo(312.0, 0.001));
    });
  });

  group('ElectricityCalculator', () {
    test('calculates flat rate cost for sample data (PRD 7.6)', () {
      final household = Household(SampleData.devices(en));
      final calculator = ElectricityCalculator(FlatRateCostStrategy());

      expect(calculator.method, CostMethod.flat);
      expect(calculator.tariff, closeTo(defaultTariffPerKwh, 0.001));
      expect(calculator.totalCost(household), closeTo(450746, 1));

      final usages = calculator.usagesOf(household);
      final acUsage =
          usages.firstWhere((u) => u.device.type == DeviceType.ac);
      expect(acUsage.kwh, closeTo(216.0, 0.001));
      expect(acUsage.cost, closeTo(312055, 1));
      expect(acUsage.share, closeTo(216.0 / 312.0, 0.0001));
    });

    test('switches to progressive block strategy without modifying calculator',
        () {
      final household = Household(SampleData.devices(en));
      final calculator = ElectricityCalculator(BlockRateCostStrategy());

      expect(calculator.method, CostMethod.progressive);
      expect(calculator.totalCost(household), closeTo(491198, 1));

      final usages = calculator.usagesOf(household);
      final summedUsageCost =
          usages.fold<double>(0, (sum, usage) => sum + usage.cost);
      expect(summedUsageCost, closeTo(491198, 1));
    });

    test('progressive strategy uses flat rate when total <= block limit', () {
      final household = Household([
        Device.create(
          type: DeviceType.refrigerator,
          name: 'Fridge',
          watt: 100,
          hoursPerDay: 24,
          daysPerMonth: 30,
        ),
      ]);
      final flat = ElectricityCalculator(FlatRateCostStrategy());
      final progressive = ElectricityCalculator(BlockRateCostStrategy());

      expect(household.totalKwh(), closeTo(72.0, 0.001));
      expect(
        progressive.totalCost(household),
        closeTo(flat.totalCost(household), 0.001),
      );
    });

    test('handles empty household and custom tariff', () {
      final empty = Household();
      final calculator = ElectricityCalculator(FlatRateCostStrategy(1352.0));

      expect(calculator.totalCost(empty), closeTo(0, 0.001));
      expect(calculator.usagesOf(empty), isEmpty);

      final oneDevice = Household([
        Device.create(
          type: DeviceType.lamp,
          name: 'Lamp',
          watt: 100,
          hoursPerDay: 10,
          daysPerMonth: 10,
        ),
      ]);
      expect(calculator.totalCost(oneDevice), closeTo(13520, 1));
    });

    test('strategies reject tariff <= 0', () {
      expect(
        () => FlatRateCostStrategy(0),
        throwsA(
          isA<InvalidDataError>()
              .having((e) => e.code, 'code', ErrorCode.invalidTariff),
        ),
      );
      expect(
        () => BlockRateCostStrategy(-100),
        throwsA(
          isA<InvalidDataError>()
              .having((e) => e.code, 'code', ErrorCode.invalidTariff),
        ),
      );
    });
  });
}
