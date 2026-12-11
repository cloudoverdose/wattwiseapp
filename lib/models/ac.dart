import '../l10n/app_strings.dart';
import 'device.dart';
import 'device_type.dart';
import 'schedulable.dart';

class AC extends Device implements Schedulable {
  AC({
    super.id,
    required super.name,
    required super.watt,
    required super.hoursPerDay,
    required super.daysPerMonth,
  });

  @override
  DeviceType get type => DeviceType.ac;

  @override
  String recommendation(AppStrings s) => s.adviceAc;

  @override
  String suggestedTimeSlot(AppStrings s) => s.scheduleAc;
}
