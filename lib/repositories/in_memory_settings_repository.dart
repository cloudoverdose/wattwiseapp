import 'settings_repository.dart';

class InMemorySettingsRepository implements SettingsRepository {
  double? _tariff;

  @override
  Future<double?> getTariff() async => _tariff;

  @override
  Future<void> setTariff(double value) async {
    _tariff = value;
  }
}
