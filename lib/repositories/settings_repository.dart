abstract class SettingsRepository {
  Future<double?> getTariff();
  Future<void> setTariff(double value);
}
