import 'package:flutter_test/flutter_test.dart';
import 'package:wattwise/models/device.dart';
import 'package:wattwise/models/device_type.dart';
import 'package:wattwise/models/household.dart';

void main() {
  group('Household', () {
    test('totalKwh and shareOf handle populated and empty households', () {
      final empty = Household();
      final phantom = Device.create(
        type: DeviceType.fan,
        name: 'Fan',
        watt: 50,
        hoursPerDay: 8,
        daysPerMonth: 30,
      );
      expect(empty.totalKwh(), closeTo(0, 0.001));
      expect(empty.shareOf(phantom), closeTo(0, 0.001));

      final ac = Device.create(
        id: 1,
        type: DeviceType.ac,
        name: 'AC',
        watt: 800,
        hoursPerDay: 9,
        daysPerMonth: 30,
      );
      final fridge = Device.create(
        id: 2,
        type: DeviceType.refrigerator,
        name: 'Fridge',
        watt: 100,
        hoursPerDay: 24,
        daysPerMonth: 30,
      );
      final fan = Device.create(
        id: 3,
        type: DeviceType.fan,
        name: 'Fan',
        watt: 50,
        hoursPerDay: 8,
        daysPerMonth: 30,
      );

      final household = Household([ac, fridge]);
      household.add(fan);

      expect(household.totalKwh(), closeTo(300.0, 0.001));
      expect(household.shareOf(ac), closeTo(216.0 / 300.0, 0.0001));
      expect(household.shareOf(fridge), closeTo(72.0 / 300.0, 0.0001));
      expect(household.shareOf(fan), closeTo(12.0 / 300.0, 0.0001));
    });

    test('findById and remove manage devices by id', () {
      final ac = Device.create(
        id: 10,
        type: DeviceType.ac,
        name: 'AC',
        watt: 800,
        hoursPerDay: 8,
        daysPerMonth: 30,
      );
      final household = Household([ac]);

      expect(household.findById(10), same(ac));
      expect(household.findById(99), isNull);

      household.remove(10);
      expect(household.devices, isEmpty);
      expect(household.findById(10), isNull);
    });

    test('copy creates a deep copy that does not share device objects', () {
      final ac = Device.create(
        id: 1,
        type: DeviceType.ac,
        name: 'AC',
        watt: 800,
        hoursPerDay: 9,
        daysPerMonth: 30,
      );
      final original = Household([ac]);

      final cloned = original.copy();
      final clonedAc = cloned.findById(1)!;
      clonedAc.hoursPerDay = 5;

      expect(clonedAc, isNot(same(ac)));
      expect(ac.hoursPerDay, closeTo(9, 0.001));
      expect(original.totalKwh(), closeTo(216.0, 0.001));
      expect(cloned.totalKwh(), closeTo(120.0, 0.001));
    });
  });
}
