import 'package:flutter_test/flutter_test.dart';
import 'package:wattwise/l10n/app_language.dart';
import 'package:wattwise/l10n/app_strings.dart';
import 'package:wattwise/models/device.dart';
import 'package:wattwise/models/device_type.dart';
import 'package:wattwise/models/household.dart';
import 'package:wattwise/models/waste_finding.dart';
import 'package:wattwise/services/sample_data.dart';
import 'package:wattwise/services/waste_detector.dart';

void main() {
  final en = AppStrings.of(AppLanguage.en);
  const detector = WasteDetector();

  group('WasteDetector', () {
    test('sample data flags only AC and leaves Refrigerator unflagged (PRD 7.6)',
        () {
      final household = Household(SampleData.devices(en));
      final findings = detector.detect(household);

      expect(findings.length, 1);
      expect(findings.first.device.type, DeviceType.ac);
      expect(
        findings.first.reasons,
        {WasteReason.highShare, WasteReason.overHours},
      );
      expect(
        household.shareOf(findings.first.device),
        closeTo(216.0 / 312.0, 0.001),
      );
      final fridge = household.devices
          .firstWhere((d) => d.type == DeviceType.refrigerator);
      expect(household.shareOf(fridge), closeTo(72.0 / 312.0, 0.001));
    });

    test('disables share rule when fewer than 3 devices exist', () {
      final ac = Device.create(
        type: DeviceType.ac,
        name: 'AC',
        watt: 800,
        hoursPerDay: 8,
        daysPerMonth: 30,
      );
      final lamp = Device.create(
        type: DeviceType.lamp,
        name: 'Lamp',
        watt: 10,
        hoursPerDay: 6,
        daysPerMonth: 30,
      );
      final twoDevices = Household([ac, lamp]);

      expect(twoDevices.shareOf(ac), greaterThan(0.9));
      expect(detector.detect(twoDevices), isEmpty);

      // Hour rule still applies even with < 3 devices.
      ac.hoursPerDay = 9;
      final findings = detector.detect(twoDevices);
      expect(findings.length, 1);
      expect(findings.first.reasons, {WasteReason.overHours});
    });

    test('checks exact 30% share and exact hour limit boundaries', () {
      final d1 = Device.create(
        type: DeviceType.ac,
        name: 'AC',
        watt: 100,
        hoursPerDay: 8,
        daysPerMonth: 30,
      ); // 24 kWh -> 30%
      final d2 = Device.create(
        type: DeviceType.washingMachine,
        name: 'Washer',
        watt: 400,
        hoursPerDay: 2,
        daysPerMonth: 30,
      ); // 24 kWh -> 30%
      final d3Exact = Device.create(
        type: DeviceType.refrigerator,
        name: 'Fridge',
        watt: 100,
        hoursPerDay: 16,
        daysPerMonth: 20,
      ); // 32 kWh -> total 80 kWh -> d1 and d2 are exactly 30%, d3Exact is 40%

      // Verify exact hours at limits (AC 8h, Washer 2h) are NOT flagged overHours,
      // while exact 30% share IS flagged highShare.
      final exactHousehold = Household([d1, d2, d3Exact]);
      expect(exactHousehold.totalKwh(), closeTo(80.0, 0.001));
      expect(exactHousehold.shareOf(d1), closeTo(0.30, 0.0001));
      expect(exactHousehold.shareOf(d2), closeTo(0.30, 0.0001));

      final findings = detector.detect(exactHousehold);
      expect(findings.length, 3);
      for (final finding in findings) {
        expect(finding.reasons, {WasteReason.highShare});
      }

      // Fan at exact 12h with < 30% share is not flagged.
      final fanLowShare = Device.create(
        type: DeviceType.fan,
        name: 'Fan',
        watt: 10,
        hoursPerDay: 12,
        daysPerMonth: 10,
      ); // 1.2 kWh
      final otherLowShare = Device.create(
        type: DeviceType.other,
        name: 'Router',
        watt: 10,
        hoursPerDay: 12,
        daysPerMonth: 10,
      ); // 1.2 kWh
      final bigFridge = Device.create(
        type: DeviceType.refrigerator,
        name: 'Fridge',
        watt: 100,
        hoursPerDay: 24,
        daysPerMonth: 30,
      ); // 72 kWh, no hour limit!
      final h = Household([fanLowShare, otherLowShare, bigFridge]);
      final hFindings = detector.detect(h);
      expect(hFindings.length, 1);
      expect(hFindings.first.device.type, DeviceType.refrigerator);
      expect(hFindings.first.reasons, {WasteReason.highShare});
    });

    test('Refrigerator ignores hour rule even at 24h while other types flag > limit',
        () {
      final fridge = Device.create(
        type: DeviceType.refrigerator,
        name: 'Fridge',
        watt: 100,
        hoursPerDay: 24,
        daysPerMonth: 30,
      );
      expect(detector.detect(Household([fridge])), isEmpty);

      final washerOver = Device.create(
        type: DeviceType.washingMachine,
        name: 'Washer',
        watt: 400,
        hoursPerDay: 2.5,
        daysPerMonth: 10,
      );
      final findings = detector.detect(Household([washerOver]));
      expect(findings.length, 1);
      expect(findings.first.reasons, {WasteReason.overHours});
    });
  });
}
