import '../models/device_type.dart';
import 'defaults.dart' as defaults;

class WasteRules {
  final double shareThreshold;
  final int minDevicesForShareRule;
  final Map<DeviceType, double?> maxHoursByType;

  const WasteRules({
    this.shareThreshold = defaults.wasteShareThreshold,
    this.minDevicesForShareRule = defaults.minDevicesForShareRule,
    this.maxHoursByType = const {
      DeviceType.ac: defaults.maxAcHoursPerDay,
      DeviceType.refrigerator: null,
      DeviceType.washingMachine: defaults.maxWashingMachineHoursPerDay,
      DeviceType.fan: defaults.maxFanHoursPerDay,
      DeviceType.lamp: defaults.maxLampHoursPerDay,
      DeviceType.other: defaults.maxOtherHoursPerDay,
    },
  });
}
