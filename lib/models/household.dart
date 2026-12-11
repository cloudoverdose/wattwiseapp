import 'device.dart';

class Household {
  final List<Device> _devices;

  Household([List<Device>? devices])
      : _devices = List<Device>.of(devices ?? const []);

  List<Device> get devices => List.unmodifiable(_devices);

  void add(Device device) => _devices.add(device);

  void remove(int id) => _devices.removeWhere((device) => device.id == id);

  Device? findById(int id) {
    for (final device in _devices) {
      if (device.id == id) return device;
    }
    return null;
  }

  double totalKwh() {
    var total = 0.0;
    for (final device in _devices) {
      total += device.monthlyKwh();
    }
    return total;
  }

  double shareOf(Device device) {
    final total = totalKwh();
    if (total == 0) return 0;
    return device.monthlyKwh() / total;
  }

  Household copy() =>
      Household(_devices.map((device) => device.copy()).toList());
}
