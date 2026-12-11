import '../l10n/app_strings.dart';
import '../models/device.dart';
import '../models/device_type.dart';
import '../repositories/device_repository.dart';
import 'sample_data.dart';

class DeviceService {
  final DeviceRepository _repository;

  const DeviceService(this._repository);

  Future<List<Device>> getAll() => _repository.getAll();

  Future<Device> add({
    required DeviceType type,
    required String name,
    required double watt,
    required double hoursPerDay,
    required int daysPerMonth,
  }) {
    final device = Device.create(
      type: type,
      name: name,
      watt: watt,
      hoursPerDay: hoursPerDay,
      daysPerMonth: daysPerMonth,
    );
    return _repository.add(device);
  }

  Future<void> update({
    required int id,
    required DeviceType type,
    required String name,
    required double watt,
    required double hoursPerDay,
    required int daysPerMonth,
  }) {
    final device = Device.create(
      id: id,
      type: type,
      name: name,
      watt: watt,
      hoursPerDay: hoursPerDay,
      daysPerMonth: daysPerMonth,
    );
    return _repository.update(device);
  }

  Future<void> delete(int id) => _repository.delete(id);

  Future<void> loadSample(AppStrings strings) async {
    await _repository.clear();
    for (final device in SampleData.devices(strings)) {
      await _repository.add(device);
    }
  }
}
