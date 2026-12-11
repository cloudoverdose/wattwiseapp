import '../core/defaults.dart';

enum DeviceType {
  ac,
  refrigerator,
  washingMachine,
  fan,
  lamp,
  other;

  double? get defaultWatt {
    switch (this) {
      case DeviceType.ac:
        return defaultAcWatt;
      case DeviceType.refrigerator:
        return defaultRefrigeratorWatt;
      case DeviceType.washingMachine:
        return defaultWashingMachineWatt;
      case DeviceType.fan:
        return defaultFanWatt;
      case DeviceType.lamp:
        return defaultLampWatt;
      case DeviceType.other:
        return null;
    }
  }
}
