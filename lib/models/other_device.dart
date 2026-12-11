import '../l10n/app_strings.dart';
import 'device.dart';
import 'device_type.dart';

class OtherDevice extends Device {
  OtherDevice({
    super.id,
    required super.name,
    required super.watt,
    required super.hoursPerDay,
    required super.daysPerMonth,
  });

  @override
  DeviceType get type => DeviceType.other;

  @override
  String recommendation(AppStrings s) => s.adviceOther;
}
