import 'package:flutter_test/flutter_test.dart';
import 'package:wattwise/exceptions/error_code.dart';
import 'package:wattwise/exceptions/invalid_data_error.dart';
import 'package:wattwise/l10n/app_language.dart';
import 'package:wattwise/l10n/app_strings.dart';
import 'package:wattwise/models/device_type.dart';
import 'package:wattwise/repositories/in_memory_device_repository.dart';
import 'package:wattwise/services/device_service.dart';

void main() {
  group('DeviceService', () {
    test('saves valid device, updates, deletes, and rejects invalid data (F1)',
        () async {
      final repo = InMemoryDeviceRepository();
      final service = DeviceService(repo);

      expect(
        () => service.add(
          type: DeviceType.ac,
          name: 'Bad AC',
          watt: 0,
          hoursPerDay: 8,
          daysPerMonth: 30,
        ),
        throwsA(
          isA<InvalidDataError>()
              .having((e) => e.code, 'code', ErrorCode.invalidPower),
        ),
      );
      expect(await repo.getAll(), isEmpty);

      final added = await service.add(
        type: DeviceType.ac,
        name: 'AC',
        watt: 800,
        hoursPerDay: 9,
        daysPerMonth: 30,
      );
      expect(added.id, isNotNull);
      expect((await service.getAll()).length, 1);

      await service.update(
        id: added.id!,
        type: DeviceType.ac,
        name: 'AC Kamar',
        watt: 800,
        hoursPerDay: 7,
        daysPerMonth: 30,
      );
      final updated = (await service.getAll()).first;
      expect(updated.name, 'AC Kamar');
      expect(updated.hoursPerDay, closeTo(7, 0.001));

      await service.delete(added.id!);
      expect(await service.getAll(), isEmpty);
    });

    test('loadSample replaces existing devices with 5 sample devices', () async {
      final repo = InMemoryDeviceRepository();
      final service = DeviceService(repo);
      final en = AppStrings.of(AppLanguage.en);

      await service.add(
        type: DeviceType.other,
        name: 'Old TV',
        watt: 120,
        hoursPerDay: 4,
        daysPerMonth: 30,
      );

      await service.loadSample(en);
      final devices = await service.getAll();
      expect(devices.length, 5);
      expect(devices.any((d) => d.name == 'Old TV'), isFalse);
      expect(devices.first.name, 'Air Conditioner');
    });
  });
}
