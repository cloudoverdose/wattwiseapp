import '../l10n/app_strings.dart';
import 'device.dart';
import 'device_type.dart';

class Refrigerator extends Device {
  Refrigerator({
    super.id,
    required super.name,
    required super.watt,
    required super.hoursPerDay,
    required super.daysPerMonth,
  });

  @override
  DeviceType get type => DeviceType.refrigerator;

  @override
  String recommendation(AppStrings s) => s.adviceRefrigerator;
}
