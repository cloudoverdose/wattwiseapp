import '../core/defaults.dart';
import '../exceptions/error_code.dart';
import '../exceptions/invalid_data_error.dart';
import '../repositories/settings_repository.dart';

class SettingsService {
  final SettingsRepository _repository;

  const SettingsService(this._repository);

  Future<double> getTariff() async =>
      (await _repository.getTariff()) ?? defaultTariffPerKwh;

  Future<void> setTariff(double value) async {
    if (!(value > 0) || value.isInfinite) {
      throw const InvalidDataError(ErrorCode.invalidTariff);
    }
    await _repository.setTariff(value);
  }
}
