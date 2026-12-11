import 'package:flutter_test/flutter_test.dart';
import 'package:wattwise/core/defaults.dart';
import 'package:wattwise/exceptions/error_code.dart';
import 'package:wattwise/exceptions/invalid_data_error.dart';
import 'package:wattwise/repositories/in_memory_settings_repository.dart';
import 'package:wattwise/services/settings_service.dart';

void main() {
  group('SettingsService', () {
    test('returns default tariff when unset and saves valid tariff', () async {
      final repo = InMemorySettingsRepository();
      final service = SettingsService(repo);

      expect(await service.getTariff(), closeTo(defaultTariffPerKwh, 0.001));

      await service.setTariff(1699.53);
      expect(await service.getTariff(), closeTo(1699.53, 0.001));
    });

    test('rejects tariff <= 0 without modifying repository', () async {
      final repo = InMemorySettingsRepository();
      final service = SettingsService(repo);

      await service.setTariff(1352.0);

      expect(
        () => service.setTariff(0),
        throwsA(
          isA<InvalidDataError>()
              .having((e) => e.code, 'code', ErrorCode.invalidTariff),
        ),
      );
      expect(
        () => service.setTariff(-50),
        throwsA(
          isA<InvalidDataError>()
              .having((e) => e.code, 'code', ErrorCode.invalidTariff),
        ),
      );
      expect(await service.getTariff(), closeTo(1352.0, 0.001));
    });
  });
}
