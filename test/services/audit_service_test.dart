import 'package:flutter_test/flutter_test.dart';
import 'package:wattwise/l10n/app_language.dart';
import 'package:wattwise/l10n/app_strings.dart';
import 'package:wattwise/models/cost_method.dart';
import 'package:wattwise/models/device.dart';
import 'package:wattwise/models/device_type.dart';
import 'package:wattwise/repositories/in_memory_audit_repository.dart';
import 'package:wattwise/repositories/in_memory_device_repository.dart';
import 'package:wattwise/services/audit_service.dart';
import 'package:wattwise/services/electricity_calculator.dart';
import 'package:wattwise/services/flat_rate_cost_strategy.dart';
import 'package:wattwise/services/sample_data.dart';
import 'package:wattwise/services/waste_detector.dart';

void main() {
  final en = AppStrings.of(AppLanguage.en);

  group('AuditService', () {
    test('Guest buildReport and saveReport never write and lastSnapshot is null',
        () async {
      final devices = InMemoryDeviceRepository();
      for (final d in SampleData.devices(en)) {
        await devices.add(d);
      }
      final service = AuditService(
        ElectricityCalculator(FlatRateCostStrategy()),
        const WasteDetector(),
        devices,
        null,
      );

      final report = await service.buildReport();
      expect(report.totalKwh, closeTo(312.0, 0.001));
      expect(report.totalCost, closeTo(450746, 1));
      expect(report.costMethod, CostMethod.flat);
      expect(report.findings.length, 1);
      expect(report.mostWasteful?.device.type, DeviceType.ac);

      await service.saveReport(report);
      expect(await service.lastSnapshot(), isNull);
    });

    test('Member buildReport does not save; saveReport persists snapshot',
        () async {
      final devices = InMemoryDeviceRepository();
      final audits = InMemoryAuditRepository();
      for (final d in SampleData.devices(en)) {
        await devices.add(d);
      }
      final service = AuditService(
        ElectricityCalculator(FlatRateCostStrategy()),
        const WasteDetector(),
        devices,
        audits,
      );

      final report = await service.buildReport();
      expect(await audits.history(), isEmpty);
      expect(await service.lastSnapshot(), isNull);

      await service.saveReport(report);
      final snapshot = await service.lastSnapshot();
      expect(snapshot, isNotNull);
      expect(snapshot!.totalKwh, closeTo(312.0, 0.001));
      expect(snapshot.totalCost, closeTo(450746, 1));
      expect(snapshot.costMethod, CostMethod.flat);
      expect(snapshot.wastefulDevices, ['Air Conditioner']);
    });

    test('mostWasteful picks highest-share wasteful device or null if none',
        () async {
      final devices = InMemoryDeviceRepository();
      final audits = InMemoryAuditRepository();
      final service = AuditService(
        ElectricityCalculator(FlatRateCostStrategy()),
        const WasteDetector(),
        devices,
        audits,
      );

      await devices.add(
        Device.create(
          type: DeviceType.refrigerator,
          name: 'Fridge',
          watt: 100,
          hoursPerDay: 24,
          daysPerMonth: 30,
        ),
      );
      var report = await service.buildReport();
      expect(report.findings, isEmpty);
      expect(report.mostWasteful, isNull);

      await devices.add(
        Device.create(
          type: DeviceType.washingMachine,
          name: 'Washer',
          watt: 400,
          hoursPerDay: 3, // overHours (1.2 * 30 = 36 kWh)
          daysPerMonth: 30,
        ),
      );
      await devices.add(
        Device.create(
          type: DeviceType.ac,
          name: 'AC',
          watt: 800,
          hoursPerDay: 9, // overHours + highShare (216 kWh)
          daysPerMonth: 30,
        ),
      );

      report = await service.buildReport();
      expect(report.findings.length, 2);
      expect(report.mostWasteful?.device.type, DeviceType.ac);
    });
  });
}
