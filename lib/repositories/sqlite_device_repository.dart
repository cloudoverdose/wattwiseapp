import '../data/app_database.dart';
import '../models/device.dart';
import '../models/device_type.dart';
import 'device_repository.dart';

class SqliteDeviceRepository implements DeviceRepository {
  final int userId;
  final AppDatabase _db;

  SqliteDeviceRepository(this.userId, [AppDatabase? db])
      : _db = db ?? AppDatabase();

  @override
  Future<List<Device>> getAll() async {
    final rows = await _db.query(
      'devices',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'id ASC',
    );
    return rows.map(_fromRow).toList();
  }

  @override
  Future<Device> add(Device device) async {
    final id = await _db.insert('devices', {
      'user_id': userId,
      'type': device.type.name,
      'name': device.name,
      'watt': device.watt,
      'hours_per_day': device.hoursPerDay,
      'days_per_month': device.daysPerMonth,
      'created_at': DateTime.now().toIso8601String(),
    });
    return Device.create(
      id: id,
      type: device.type,
      name: device.name,
      watt: device.watt,
      hoursPerDay: device.hoursPerDay,
      daysPerMonth: device.daysPerMonth,
    );
  }

  @override
  Future<void> update(Device device) async {
    final id = device.id;
    if (id == null) return;
    await _db.update(
      'devices',
      {
        'type': device.type.name,
        'name': device.name,
        'watt': device.watt,
        'hours_per_day': device.hoursPerDay,
        'days_per_month': device.daysPerMonth,
      },
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
    );
  }

  @override
  Future<void> delete(int id) async {
    await _db.delete(
      'devices',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
    );
  }

  @override
  Future<void> clear() async {
    await _db.delete(
      'devices',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }

  Device _fromRow(Map<String, Object?> row) => Device.create(
        id: row['id'] as int,
        type: DeviceType.values.byName(row['type'] as String),
        name: row['name'] as String,
        watt: (row['watt'] as num).toDouble(),
        hoursPerDay: (row['hours_per_day'] as num).toDouble(),
        daysPerMonth: (row['days_per_month'] as num).toInt(),
      );
}
