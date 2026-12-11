import '../models/device.dart';

abstract class DeviceRepository {
  Future<List<Device>> getAll();
  Future<Device> add(Device device);
  Future<void> update(Device device);
  Future<void> delete(int id);
  Future<void> clear();
}
