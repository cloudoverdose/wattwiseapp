import '../core/defaults.dart';
import '../l10n/app_strings.dart';
import '../models/device.dart';
import '../models/device_type.dart';

abstract final class SampleData {
  static List<Device> devices(AppStrings strings) => [
        Device.create(
          type: DeviceType.ac,
          name: strings.deviceTypeLabel(DeviceType.ac),
          watt: sampleAcWatt,
          hoursPerDay: sampleAcHoursPerDay,
          daysPerMonth: sampleAcDaysPerMonth,
        ),
        Device.create(
          type: DeviceType.refrigerator,
          name: strings.deviceTypeLabel(DeviceType.refrigerator),
          watt: sampleRefrigeratorWatt,
          hoursPerDay: sampleRefrigeratorHoursPerDay,
          daysPerMonth: sampleRefrigeratorDaysPerMonth,
        ),
        Device.create(
          type: DeviceType.washingMachine,
          name: strings.deviceTypeLabel(DeviceType.washingMachine),
          watt: sampleWashingMachineWatt,
          hoursPerDay: sampleWashingMachineHoursPerDay,
          daysPerMonth: sampleWashingMachineDaysPerMonth,
        ),
        Device.create(
          type: DeviceType.fan,
          name: strings.deviceTypeLabel(DeviceType.fan),
          watt: sampleFanWatt,
          hoursPerDay: sampleFanHoursPerDay,
          daysPerMonth: sampleFanDaysPerMonth,
        ),
        Device.create(
          type: DeviceType.lamp,
          name: strings.deviceTypeLabel(DeviceType.lamp),
          watt: sampleLampWatt,
          hoursPerDay: sampleLampHoursPerDay,
          daysPerMonth: sampleLampDaysPerMonth,
        ),
      ];
}
