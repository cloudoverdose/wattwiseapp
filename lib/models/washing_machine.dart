import '../l10n/app_strings.dart';
import 'device.dart';
import 'device_type.dart';
import 'schedulable.dart';

class WashingMachine extends Device implements Schedulable {
  WashingMachine({
    super.id,
    required super.name,
    required super.watt,
    required super.hoursPerDay,
    required super.daysPerMonth,
  });

  @override
  DeviceType get type => DeviceType.washingMachine;

  @override
  String recommendation(AppStrings s) => s.adviceWashingMachine;

  @override
  String suggestedTimeSlot(AppStrings s) => s.scheduleWashingMachine;
}
