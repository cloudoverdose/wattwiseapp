import 'package:flutter_test/flutter_test.dart';
import 'package:wattwise/l10n/app_language.dart';
import 'package:wattwise/l10n/app_strings.dart';
import 'package:wattwise/models/device.dart';
import 'package:wattwise/models/device_type.dart';
import 'package:wattwise/models/household.dart';
import 'package:wattwise/services/sample_data.dart';
import 'package:wattwise/services/scheduler_service.dart';

void main() {
  const scheduler = SchedulerService();
  final en = AppStrings.of(AppLanguage.en);
  final id = AppStrings.of(AppLanguage.id);

  group('SchedulerService', () {
    test('returns suggestions only for AC and WashingMachine', () {
      final devices = [
        ...SampleData.devices(en),
        Device.create(
          type: DeviceType.other,
          name: 'TV',
          watt: 100,
          hoursPerDay: 4,
          daysPerMonth: 30,
        ),
      ];
      final household = Household(devices);

      final enSuggestions = scheduler.suggest(household, en);
      expect(
        enSuggestions.map((s) => s.device.type).toList(),
        [DeviceType.ac, DeviceType.washingMachine],
      );
      expect(enSuggestions[0].suggestion, en.scheduleAc);
      expect(enSuggestions[1].suggestion, en.scheduleWashingMachine);

      final idSuggestions = scheduler.suggest(household, id);
      expect(idSuggestions[0].suggestion, id.scheduleAc);
      expect(idSuggestions[1].suggestion, id.scheduleWashingMachine);
    });

    test('returns empty list when no schedulable devices exist', () {
      final household = Household([
        Device.create(
          type: DeviceType.refrigerator,
          name: 'Fridge',
          watt: 100,
          hoursPerDay: 24,
          daysPerMonth: 30,
        ),
        Device.create(
          type: DeviceType.fan,
          name: 'Fan',
          watt: 50,
          hoursPerDay: 8,
          daysPerMonth: 30,
        ),
      ]);

      expect(scheduler.suggest(household, en), isEmpty);
      expect(scheduler.suggest(Household(), en), isEmpty);
    });
  });
}
