import '../data/app_database.dart';
import 'settings_repository.dart';

class SqliteSettingsRepository implements SettingsRepository {
  final int userId;
  final AppDatabase _db;

  SqliteSettingsRepository(this.userId, [AppDatabase? db])
      : _db = db ?? AppDatabase();

  @override
  Future<double?> getTariff() async {
    final rows = await _db.query(
      'settings',
      columns: ['tariff_per_kwh'],
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return (rows.first['tariff_per_kwh'] as num).toDouble();
  }

  @override
  Future<void> setTariff(double value) async {
    await _db.insert(
      'settings',
      {
        'user_id': userId,
        'tariff_per_kwh': value,
      },
      replace: true,
    );
  }
}
