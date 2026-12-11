import '../models/device.dart';
import 'device_repository.dart';

class InMemoryDeviceRepository implements DeviceRepository {
  final List<Device> _devices = [];
  int _nextId = 1;

  @override
  Future<List<Device>> getAll() async =>
      _devices.map((device) => device.copy()).toList();

  @override
  Future<Device> add(Device device) async {
    final stored = Device.create(
      id: _nextId++,
      type: device.type,
      name: device.name,
      watt: device.watt,
      hoursPerDay: device.hoursPerDay,
      daysPerMonth: device.daysPerMonth,
    );
    _devices.add(stored);
    return stored.copy();
  }

  @override
  Future<void> update(Device device) async {
    final id = device.id;
    if (id == null) return;
    final index = _devices.indexWhere((item) => item.id == id);
    if (index == -1) return;
    _devices[index] = device.copy();
  }

  @override
  Future<void> delete(int id) async {
    _devices.removeWhere((device) => device.id == id);
  }

  @override
  Future<void> clear() async {
    _devices.clear();
  }
}
