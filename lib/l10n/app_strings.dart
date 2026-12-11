import '../exceptions/error_code.dart';
import '../models/cost_method.dart';
import '../models/device_type.dart';
import '../models/waste_finding.dart';
import 'app_language.dart';
import 'english_strings.dart';
import 'indonesian_strings.dart';

abstract class AppStrings {
  const AppStrings();

  factory AppStrings.of(AppLanguage language) {
    switch (language) {
      case AppLanguage.en:
        return const EnglishStrings();
      case AppLanguage.id:
        return const IndonesianStrings();
    }
  }

  String get thousandsSeparator;
  String get decimalSeparator;

  String deviceTypeLabel(DeviceType type);
  String costMethodLabel(CostMethod method);
  String wasteReasonLabel(WasteReason reason);
  String errorMessage(ErrorCode code);

  String get adviceAc;
  String get adviceRefrigerator;
  String get adviceWashingMachine;
  String get adviceFan;
  String get adviceLamp;
  String get adviceOther;

  String get scheduleAc;
  String get scheduleWashingMachine;

  // UI strings used by S6a shell and basic widgets (DESIGN section 9).
  String get appName;
  String get buttonOk;
  String get dialogErrorTitle;
  String get tooltipLanguage;
  String get tooltipToDark;
  String get tooltipToLight;
  String get navDashboard;
  String get navDevices;
  String get navAudit;
  String get navWhatIf;
  String get titleManageDevices;
  String get titleAuditResults;
  String get titleWhatIf;

  // UI strings used by S6b Login & Register (DESIGN section 9).
  String get tagline;
  String get requiredField;
  String get invalidEmail;
  String get tabSignIn;
  String get tabRegister;
  String get fieldName;
  String get fieldEmail;
  String get fieldPassword;
  String get buttonSignIn;
  String get buttonCreateAccount;
  String get buttonContinueGuest;
  String get dividerOr;
  String get guestNote;
  String get passwordHint;
  String get tooltipShowPassword;
  String get tooltipHidePassword;
  String get tooltipSignOut;

  // UI strings used by S6c Manage Devices (DESIGN section 9).
  String get buttonCancel;
  String get buttonSave;
  String get buttonDelete;
  String get invalidNumber;
  String get buttonAddDevice;
  String get buttonLoadSample;
  String get emptyDevicesTitle;
  String get emptyDevicesBody;
  String get unitKwh;
  String get perMonth;
  String get dialogAddDevice;
  String get dialogEditDevice;
  String get fieldDeviceType;
  String get fieldDeviceName;
  String get fieldWatt;
  String get fieldHours;
  String get fieldDays;
  String deviceSummary(String watt, String hours, String days);
  String get tooltipEdit;
  String get tooltipDelete;
  String get confirmDeleteTitle;
  String confirmDeleteBody(String name);
  String get confirmSampleTitle;
  String get confirmSampleBody;
  String get deviceSaved;
  String get deviceDeleted;
  String get sampleLoaded;

  // UI strings used by S6d Audit Results (DESIGN section 9).
  String sharePercent(int pct);
  String get statWasteful;
  String tariffLine(String tariff, String method);
  String get badgeWasteful;
  String get tipsTitle;
  String get scheduleTitle;
  String get scheduleSubtitle;
  String get buttonSaveAudit;
  String get auditSaved;

  // UI strings used by S6e Dashboard (DESIGN section 9).
  String greeting(String name);
  String get guestName;
  String get confirmSignOutTitle;
  String get confirmSignOutGuestBody;
  String get thisMonth;
  String get statDevices;
  String get topConsumer;
  String get noWastefulDevices;
  String get costSettings;
  String get fieldTariff;
  String get fieldCostMethod;
  String get buttonUpdateTariff;
  String get tariffUpdated;
  String get lastSavedAudit;
  String get noSavedAudit;
  String get wastefulDevicesLabel;
  String get noneLabel;

  // UI strings used by S6f What-If Simulator (DESIGN section 9).
  String get chooseDevice;
  String currentValue(String value);
  String get buttonReset;
  String get resultBefore;
  String get resultAfter;
  String saveSentence(String kwh, String money);
  String extraSentence(String kwh, String money);
  String get whatIfHint;
  String get simulationNote;

  String formatNumber(double value, {int decimals = 1}) {
    final fixed = value.abs().toStringAsFixed(decimals);
    final parts = fixed.split('.');
    final intPart = _groupThousands(parts[0], thousandsSeparator);
    final isZero = double.parse(fixed) == 0;
    final sign = value < 0 && !isZero ? '-' : '';
    if (parts.length == 1) {
      return '$sign$intPart';
    }
    return '$sign$intPart$decimalSeparator${parts[1]}';
  }

  String formatMoney(double value, {int decimals = 0}) {
    final formatted = formatNumber(value, decimals: decimals);
    if (formatted.startsWith('-')) {
      return '-Rp${formatted.substring(1)}';
    }
    return 'Rp$formatted';
  }

  String formatMeasure(double value) =>
      formatNumber(value, decimals: _compactDecimals(value));

  String formatInputNumber(double value) =>
      value.toStringAsFixed(_compactDecimals(value));

  int _compactDecimals(double value) => value % 1 == 0 ? 0 : 1;

  double? parseNumber(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    if (!RegExp(r'^[+-]?(\d+([.,]\d+)?|[.,]\d+)$').hasMatch(trimmed)) {
      return null;
    }
    return double.tryParse(trimmed.replaceAll(',', '.'));
  }

  String formatDateTime(DateTime value) {
    String two(int n) => n.toString().padLeft(2, '0');
    final y = value.year.toString().padLeft(4, '0');
    return '$y-${two(value.month)}-${two(value.day)} '
        '${two(value.hour)}:${two(value.minute)}';
  }

  static String _groupThousands(String digits, String separator) {
    if (digits.length <= 3) return digits;
    final buffer = StringBuffer();
    final remainder = digits.length % 3;
    if (remainder > 0) {
      buffer.write(digits.substring(0, remainder));
      buffer.write(separator);
    }
    for (var i = remainder; i < digits.length; i += 3) {
      if (i > remainder) buffer.write(separator);
      buffer.write(digits.substring(i, i + 3));
    }
    return buffer.toString();
  }
}
