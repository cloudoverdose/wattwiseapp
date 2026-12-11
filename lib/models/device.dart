import '../core/defaults.dart';
import '../exceptions/error_code.dart';
import '../exceptions/invalid_data_error.dart';
import '../l10n/app_strings.dart';
import 'ac.dart';
import 'calculable.dart';
import 'device_type.dart';
import 'fan.dart';
import 'lamp.dart';
import 'other_device.dart';
import 'refrigerator.dart';
import 'washing_machine.dart';

abstract class Device implements Calculable {
  final int? id;
  String _name;
  double _watt;
  double _hoursPerDay;
  int _daysPerMonth;

  Device({
    this.id,
    required String name,
    required double watt,
    required double hoursPerDay,
    required int daysPerMonth,
  })  : _name = name,
        _watt = watt,
        _hoursPerDay = hoursPerDay,
        _daysPerMonth = daysPerMonth {
    this.name = name;
    this.watt = watt;
    this.hoursPerDay = hoursPerDay;
    this.daysPerMonth = daysPerMonth;
  }

  factory Device.create({
    int? id,
    required DeviceType type,
    required String name,
    required double watt,
    required double hoursPerDay,
    required int daysPerMonth,
  }) {
    switch (type) {
      case DeviceType.ac:
        return AC(
          id: id,
          name: name,
          watt: watt,
          hoursPerDay: hoursPerDay,
          daysPerMonth: daysPerMonth,
        );
      case DeviceType.refrigerator:
        return Refrigerator(
          id: id,
          name: name,
          watt: watt,
          hoursPerDay: hoursPerDay,
          daysPerMonth: daysPerMonth,
        );
      case DeviceType.washingMachine:
        return WashingMachine(
          id: id,
          name: name,
          watt: watt,
          hoursPerDay: hoursPerDay,
          daysPerMonth: daysPerMonth,
        );
      case DeviceType.fan:
        return Fan(
          id: id,
          name: name,
          watt: watt,
          hoursPerDay: hoursPerDay,
          daysPerMonth: daysPerMonth,
        );
      case DeviceType.lamp:
        return Lamp(
          id: id,
          name: name,
          watt: watt,
          hoursPerDay: hoursPerDay,
          daysPerMonth: daysPerMonth,
        );
      case DeviceType.other:
        return OtherDevice(
          id: id,
          name: name,
          watt: watt,
          hoursPerDay: hoursPerDay,
          daysPerMonth: daysPerMonth,
        );
    }
  }

  // Enkapsulasi konsisten dengan field lain.
  // ignore: unnecessary_getters_setters
  String get name => _name;
  set name(String value) => _name = value;

  double get watt => _watt;
  set watt(double value) {
    if (!(value > 0) || value.isInfinite) {
      throw const InvalidDataError(ErrorCode.invalidPower);
    }
    _watt = value;
  }

  double get hoursPerDay => _hoursPerDay;
  set hoursPerDay(double value) {
    if (value.isNaN || value < minHoursPerDay || value > maxHoursPerDay) {
      throw const InvalidDataError(ErrorCode.invalidHours);
    }
    _hoursPerDay = value;
  }

  int get daysPerMonth => _daysPerMonth;
  set daysPerMonth(int value) {
    if (value < minDaysPerMonth || value > maxDaysPerMonth) {
      throw const InvalidDataError(ErrorCode.invalidDays);
    }
    _daysPerMonth = value;
  }

  DeviceType get type;

  String recommendation(AppStrings s);

  @override
  double monthlyKwh() => watt * hoursPerDay * daysPerMonth / wattsPerKilowatt;

  Device copy() => Device.create(
        id: id,
        type: type,
        name: name,
        watt: watt,
        hoursPerDay: hoursPerDay,
        daysPerMonth: daysPerMonth,
      );
}
