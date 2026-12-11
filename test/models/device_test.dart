import 'package:flutter_test/flutter_test.dart';
import 'package:wattwise/exceptions/error_code.dart';
import 'package:wattwise/exceptions/invalid_data_error.dart';
import 'package:wattwise/l10n/app_language.dart';
import 'package:wattwise/l10n/app_strings.dart';
import 'package:wattwise/models/ac.dart';
import 'package:wattwise/models/device.dart';
import 'package:wattwise/models/device_type.dart';
import 'package:wattwise/models/fan.dart';
import 'package:wattwise/models/lamp.dart';
import 'package:wattwise/models/other_device.dart';
import 'package:wattwise/models/refrigerator.dart';
import 'package:wattwise/models/schedulable.dart';
import 'package:wattwise/models/washing_machine.dart';

void main() {
  group('Device validation', () {
    test('rejects watt <= 0 in constructor and setter', () {
      expect(
        () => Device.create(
          type: DeviceType.ac,
          name: 'AC',
          watt: 0,
          hoursPerDay: 8,
          daysPerMonth: 30,
        ),
        throwsA(
          isA<InvalidDataError>()
              .having((e) => e.code, 'code', ErrorCode.invalidPower),
        ),
      );

      final device = Device.create(
        type: DeviceType.ac,
        name: 'AC',
        watt: 800,
        hoursPerDay: 8,
        daysPerMonth: 30,
      );
      expect(
        () => device.watt = -10,
        throwsA(
          isA<InvalidDataError>()
              .having((e) => e.code, 'code', ErrorCode.invalidPower),
        ),
      );
      expect(device.watt, closeTo(800, 0.001));
    });

    test('rejects hours < 0 or > 24 and accepts boundary values', () {
      expect(
        () => Device.create(
          type: DeviceType.fan,
          name: 'Fan',
          watt: 50,
          hoursPerDay: -0.5,
          daysPerMonth: 30,
        ),
        throwsA(
          isA<InvalidDataError>()
              .having((e) => e.code, 'code', ErrorCode.invalidHours),
        ),
      );

      final device = Device.create(
        type: DeviceType.refrigerator,
        name: 'Fridge',
        watt: 100,
        hoursPerDay: 24,
        daysPerMonth: 30,
      );
      expect(device.hoursPerDay, closeTo(24, 0.001));

      expect(
        () => device.hoursPerDay = 24.5,
        throwsA(
          isA<InvalidDataError>()
              .having((e) => e.code, 'code', ErrorCode.invalidHours),
        ),
      );

      device.hoursPerDay = 0;
      expect(device.hoursPerDay, closeTo(0, 0.001));
    });

    test('rejects days < 0 or > 31 and accepts boundary values', () {
      expect(
        () => Device.create(
          type: DeviceType.lamp,
          name: 'Lamp',
          watt: 10,
          hoursPerDay: 6,
          daysPerMonth: 32,
        ),
        throwsA(
          isA<InvalidDataError>()
              .having((e) => e.code, 'code', ErrorCode.invalidDays),
        ),
      );

      final device = Device.create(
        type: DeviceType.lamp,
        name: 'Lamp',
        watt: 10,
        hoursPerDay: 6,
        daysPerMonth: 31,
      );
      expect(device.daysPerMonth, 31);

      expect(
        () => device.daysPerMonth = -1,
        throwsA(
          isA<InvalidDataError>()
              .having((e) => e.code, 'code', ErrorCode.invalidDays),
        ),
      );

      device.daysPerMonth = 0;
      expect(device.daysPerMonth, 0);
    });
  });

  group('Device behavior and factory', () {
    test('calculates monthlyKwh using B1 formula', () {
      final ac = Device.create(
        type: DeviceType.ac,
        name: 'AC',
        watt: 800,
        hoursPerDay: 9,
        daysPerMonth: 30,
      );
      expect(ac.monthlyKwh(), closeTo(216.0, 0.001));

      final washer = Device.create(
        type: DeviceType.washingMachine,
        name: 'Washer',
        watt: 400,
        hoursPerDay: 1,
        daysPerMonth: 12,
      );
      expect(washer.monthlyKwh(), closeTo(4.8, 0.001));
    });

    test('Device.create returns expected subclass and defaultWatt', () {
      final created = {
        for (final type in DeviceType.values)
          type: Device.create(
            id: type.index + 1,
            type: type,
            name: type.name,
            watt: type.defaultWatt ?? 150,
            hoursPerDay: 5,
            daysPerMonth: 30,
          ),
      };

      expect(created[DeviceType.ac], isA<AC>());
      expect(created[DeviceType.refrigerator], isA<Refrigerator>());
      expect(created[DeviceType.washingMachine], isA<WashingMachine>());
      expect(created[DeviceType.fan], isA<Fan>());
      expect(created[DeviceType.lamp], isA<Lamp>());
      expect(created[DeviceType.other], isA<OtherDevice>());

      expect(DeviceType.ac.defaultWatt, closeTo(800, 0.001));
      expect(DeviceType.refrigerator.defaultWatt, closeTo(100, 0.001));
      expect(DeviceType.washingMachine.defaultWatt, closeTo(400, 0.001));
      expect(DeviceType.fan.defaultWatt, closeTo(50, 0.001));
      expect(DeviceType.lamp.defaultWatt, closeTo(10, 0.001));
      expect(DeviceType.other.defaultWatt, isNull);
    });

    test('recommendation differs for each device type in both languages', () {
      for (final lang in AppLanguage.values) {
        final strings = AppStrings.of(lang);
        final recommendations = DeviceType.values
            .map(
              (type) => Device.create(
                type: type,
                name: type.name,
                watt: 100,
                hoursPerDay: 5,
                daysPerMonth: 30,
              ).recommendation(strings),
            )
            .toSet();

        expect(recommendations.length, DeviceType.values.length);
        for (final text in recommendations) {
          expect(text.trim(), isNotEmpty);
        }
      }
    });

    test('only AC and WashingMachine implement Schedulable', () {
      final devices = {
        for (final type in DeviceType.values)
          type: Device.create(
            type: type,
            name: type.name,
            watt: 100,
            hoursPerDay: 5,
            daysPerMonth: 30,
          ),
      };

      expect(devices[DeviceType.ac], isA<Schedulable>());
      expect(devices[DeviceType.washingMachine], isA<Schedulable>());
      expect(devices[DeviceType.refrigerator], isNot(isA<Schedulable>()));
      expect(devices[DeviceType.fan], isNot(isA<Schedulable>()));
      expect(devices[DeviceType.lamp], isNot(isA<Schedulable>()));
      expect(devices[DeviceType.other], isNot(isA<Schedulable>()));

      final en = AppStrings.of(AppLanguage.en);
      final id = AppStrings.of(AppLanguage.id);
      for (final type in [DeviceType.ac, DeviceType.washingMachine]) {
        final schedulable = devices[type]! as Schedulable;
        expect(schedulable.suggestedTimeSlot(en), isNotEmpty);
        expect(schedulable.suggestedTimeSlot(id), isNotEmpty);
        expect(
          schedulable.suggestedTimeSlot(en),
          isNot(schedulable.suggestedTimeSlot(id)),
        );
      }
    });

    test('copy produces an independent instance', () {
      final original = Device.create(
        id: 7,
        type: DeviceType.ac,
        name: 'Bedroom AC',
        watt: 800,
        hoursPerDay: 9,
        daysPerMonth: 30,
      );

      final cloned = original.copy();
      cloned.hoursPerDay = 6;

      expect(cloned.id, 7);
      expect(cloned.type, DeviceType.ac);
      expect(original.hoursPerDay, closeTo(9, 0.001));
      expect(cloned.hoursPerDay, closeTo(6, 0.001));
    });
  });
}
