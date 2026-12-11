import '../l10n/app_strings.dart';
import 'device.dart';
import 'device_type.dart';

class Lamp extends Device {
  Lamp({
    super.id,
    required super.name,
    required super.watt,
    required super.hoursPerDay,
    required super.daysPerMonth,
  });

  @override
  DeviceType get type => DeviceType.lamp;

  @override
  String recommendation(AppStrings s) => s.adviceLamp;
}
