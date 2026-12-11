import '../exceptions/error_code.dart';
import '../models/cost_method.dart';
import '../models/device_type.dart';
import '../models/waste_finding.dart';
import 'app_strings.dart';

class EnglishStrings extends AppStrings {
  const EnglishStrings();

  @override
  String get thousandsSeparator => ',';

  @override
  String get decimalSeparator => '.';

  @override
  String deviceTypeLabel(DeviceType type) {
    switch (type) {
      case DeviceType.ac:
        return 'Air Conditioner';
      case DeviceType.refrigerator:
        return 'Refrigerator';
      case DeviceType.washingMachine:
        return 'Washing Machine';
      case DeviceType.fan:
        return 'Fan';
      case DeviceType.lamp:
        return 'Lamp';
      case DeviceType.other:
        return 'Other';
    }
  }

  @override
  String costMethodLabel(CostMethod method) {
    switch (method) {
      case CostMethod.flat:
        return 'Flat rate';
      case CostMethod.progressive:
        return 'Progressive blocks';
    }
  }

  @override
  String wasteReasonLabel(WasteReason reason) {
    switch (reason) {
      case WasteReason.highShare:
        return 'High share of total usage';
      case WasteReason.overHours:
        return 'Used longer than the recommended hours';
    }
  }

  @override
  String errorMessage(ErrorCode code) {
    switch (code) {
      case ErrorCode.invalidPower:
        return 'Power must be greater than 0 watts.';
      case ErrorCode.invalidHours:
        return 'Hours per day must be between 0 and 24.';
      case ErrorCode.invalidDays:
        return 'Days per month must be between 0 and 31.';
      case ErrorCode.invalidTariff:
        return 'Tariff must be greater than 0.';
      case ErrorCode.invalidPassword:
        return 'Password must be at least 8 characters.';
      case ErrorCode.emailAlreadyRegistered:
        return 'This email is already registered.';
      case ErrorCode.loginFailed:
        return 'Incorrect email or password.';
      case ErrorCode.databaseFailed:
        return 'Could not access the database. Please try again.';
    }
  }

  @override
  String get adviceAc =>
      'Set the temperature to 24-26 °C and reduce usage hours. '
      'Clean the filter regularly.';

  @override
  String get adviceRefrigerator =>
      'Check the door seal and avoid overfilling. '
      'Do not store hot food inside.';

  @override
  String get adviceWashingMachine =>
      'Run it with a full load and avoid washing too often.';

  @override
  String get adviceFan => 'Turn it off when the room is empty.';

  @override
  String get adviceLamp =>
      'Switch to LED bulbs and turn them off when not in use.';

  @override
  String get adviceOther => 'Unplug it when not in use.';

  @override
  String get scheduleAc =>
      'Use it in the evening or at night when the room is cooler, '
      'and avoid the hottest hours of the day.';

  @override
  String get scheduleWashingMachine =>
      'Wash during the day or on weekends in one batch '
      'instead of spreading loads across the week.';

  @override
  String get appName => 'WattWise';

  @override
  String get buttonOk => 'OK';

  @override
  String get dialogErrorTitle => 'Error';

  @override
  String get tooltipLanguage => 'Language';

  @override
  String get tooltipToDark => 'Switch to dark mode';

  @override
  String get tooltipToLight => 'Switch to light mode';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navDevices => 'Devices';

  @override
  String get navAudit => 'Audit';

  @override
  String get navWhatIf => 'What-If';

  @override
  String get titleManageDevices => 'Manage Devices';

  @override
  String get titleAuditResults => 'Audit Results';

  @override
  String get titleWhatIf => 'What-If Simulator';

  @override
  String get tagline => 'Know where your electricity goes.';

  @override
  String get requiredField => 'This field is required.';

  @override
  String get invalidEmail => 'Enter a valid email address.';

  @override
  String get tabSignIn => 'Sign in';

  @override
  String get tabRegister => 'Register';

  @override
  String get fieldName => 'Name';

  @override
  String get fieldEmail => 'Email';

  @override
  String get fieldPassword => 'Password';

  @override
  String get buttonSignIn => 'Sign in';

  @override
  String get buttonCreateAccount => 'Create account';

  @override
  String get buttonContinueGuest => 'Continue as guest';

  @override
  String get dividerOr => 'or';

  @override
  String get guestNote => 'Guest data is not saved after you close the app.';

  @override
  String get passwordHint => 'At least 8 characters.';

  @override
  String get tooltipShowPassword => 'Show password';

  @override
  String get tooltipHidePassword => 'Hide password';

  @override
  String get tooltipSignOut => 'Sign out';

  @override
  String get buttonCancel => 'Cancel';

  @override
  String get buttonSave => 'Save';

  @override
  String get buttonDelete => 'Delete';

  @override
  String get invalidNumber => 'Enter a valid number.';

  @override
  String get buttonAddDevice => 'Add device';

  @override
  String get buttonLoadSample => 'Load sample data';

  @override
  String get emptyDevicesTitle => 'No devices yet';

  @override
  String get emptyDevicesBody =>
      'Add your first device or load sample data to see how it works.';

  @override
  String get unitKwh => 'kWh';

  @override
  String get perMonth => 'per month';

  @override
  String get dialogAddDevice => 'Add device';

  @override
  String get dialogEditDevice => 'Edit device';

  @override
  String get fieldDeviceType => 'Device type';

  @override
  String get fieldDeviceName => 'Device name';

  @override
  String get fieldWatt => 'Power (watts)';

  @override
  String get fieldHours => 'Hours per day';

  @override
  String get fieldDays => 'Days per month';

  @override
  String deviceSummary(String watt, String hours, String days) =>
      '$watt W · $hours h/day · $days days/month';

  @override
  String get tooltipEdit => 'Edit';

  @override
  String get tooltipDelete => 'Delete';

  @override
  String get confirmDeleteTitle => 'Delete device?';

  @override
  String confirmDeleteBody(String name) => '"$name" will be removed.';

  @override
  String get confirmSampleTitle => 'Load sample data?';

  @override
  String get confirmSampleBody => 'This replaces all current devices.';

  @override
  String get deviceSaved => 'Device saved.';

  @override
  String get deviceDeleted => 'Device deleted.';

  @override
  String get sampleLoaded => 'Sample data loaded.';

  @override
  String sharePercent(int pct) => '$pct% of total';

  @override
  String get statWasteful => 'Wasteful';

  @override
  String tariffLine(String tariff, String method) =>
      'Tariff $tariff/kWh · $method';

  @override
  String get badgeWasteful => 'Wasteful';

  @override
  String get tipsTitle => 'Saving tips';

  @override
  String get scheduleTitle => 'Smart schedule';

  @override
  String get scheduleSubtitle =>
      'Suggested usage times for devices you can shift.';

  @override
  String get buttonSaveAudit => 'Save audit';

  @override
  String get auditSaved => 'Audit saved.';

  @override
  String greeting(String name) => 'Hello, $name';

  @override
  String get guestName => 'Guest';

  @override
  String get confirmSignOutTitle => 'Sign out?';

  @override
  String get confirmSignOutGuestBody =>
      'Guest data is not saved and will be lost.';

  @override
  String get thisMonth => 'This month';

  @override
  String get statDevices => 'Devices';

  @override
  String get topConsumer => 'Top consumer';

  @override
  String get noWastefulDevices => 'No wasteful devices found.';

  @override
  String get costSettings => 'Cost settings';

  @override
  String get fieldTariff => 'Tariff (Rp per kWh)';

  @override
  String get fieldCostMethod => 'Cost method';

  @override
  String get buttonUpdateTariff => 'Update tariff';

  @override
  String get tariffUpdated => 'Tariff updated.';

  @override
  String get lastSavedAudit => 'Last saved audit';

  @override
  String get noSavedAudit => 'No saved audit yet. Save one from Audit Results.';

  @override
  String get wastefulDevicesLabel => 'Wasteful devices';

  @override
  String get noneLabel => 'None';

  @override
  String get chooseDevice => 'Choose a device';

  @override
  String currentValue(String value) => 'Current: $value';

  @override
  String get buttonReset => 'Reset';

  @override
  String get resultBefore => 'Before';

  @override
  String get resultAfter => 'After';

  @override
  String saveSentence(String kwh, String money) =>
      'You would save about $kwh kWh and $money per month.';

  @override
  String extraSentence(String kwh, String money) =>
      'This would use about $kwh kWh and $money more per month.';

  @override
  String get whatIfHint => 'Change a value to see the savings.';

  @override
  String get simulationNote =>
      'This is only a simulation. Your devices stay unchanged.';
}
