import 'package:flutter_test/flutter_test.dart';
import 'package:wattwise/exceptions/error_code.dart';
import 'package:wattwise/l10n/app_language.dart';
import 'package:wattwise/l10n/app_strings.dart';
import 'package:wattwise/models/cost_method.dart';
import 'package:wattwise/models/device_type.dart';
import 'package:wattwise/models/waste_finding.dart';

void main() {
  final en = AppStrings.of(AppLanguage.en);
  final id = AppStrings.of(AppLanguage.id);

  group('AppStrings translations', () {
    test('every ErrorCode has non-empty distinct EN and ID text', () {
      for (final code in ErrorCode.values) {
        final enText = en.errorMessage(code);
        final idText = id.errorMessage(code);
        expect(enText.trim(), isNotEmpty);
        expect(idText.trim(), isNotEmpty);
        expect(enText, isNot(idText));
      }
    });

    test('every DeviceType has non-empty distinct EN and ID label', () {
      for (final type in DeviceType.values) {
        final enText = en.deviceTypeLabel(type);
        final idText = id.deviceTypeLabel(type);
        expect(enText.trim(), isNotEmpty);
        expect(idText.trim(), isNotEmpty);
        expect(enText, isNot(idText));
      }
    });

    test('every CostMethod has non-empty distinct EN and ID label', () {
      for (final method in CostMethod.values) {
        final enText = en.costMethodLabel(method);
        final idText = id.costMethodLabel(method);
        expect(enText.trim(), isNotEmpty);
        expect(idText.trim(), isNotEmpty);
        expect(enText, isNot(idText));
      }
    });

    test('every WasteReason has non-empty distinct EN and ID label', () {
      for (final reason in WasteReason.values) {
        final enText = en.wasteReasonLabel(reason);
        final idText = id.wasteReasonLabel(reason);
        expect(enText.trim(), isNotEmpty);
        expect(idText.trim(), isNotEmpty);
        expect(enText, isNot(idText));
      }
    });
  });

  group('AppStrings formatting and parsing', () {
    test('formatMoney formats EN and ID separators accurately', () {
      expect(en.formatMoney(1444.70, decimals: 2), 'Rp1,444.70');
      expect(id.formatMoney(1444.70, decimals: 2), 'Rp1.444,70');

      expect(en.formatMoney(450746.4), 'Rp450,746');
      expect(id.formatMoney(450746.4), 'Rp450.746');
    });

    test('formatNumber formats decimals with locale separator', () {
      expect(en.formatNumber(312.0), '312.0');
      expect(id.formatNumber(312.0), '312,0');
    });

    test('formatMeasure and formatInputNumber omit trailing .0 for whole values',
        () {
      expect(en.formatMeasure(1200.0), '1,200');
      expect(id.formatMeasure(1200.0), '1.200');
      expect(en.formatMeasure(7.5), '7.5');
      expect(id.formatMeasure(7.5), '7,5');
      expect(en.formatInputNumber(1200.0), '1200');
      expect(id.formatInputNumber(7.5), '7.5');
    });

    test('parseNumber accepts dot or comma decimal and rejects thousands', () {
      expect(en.parseNumber('1,5'), closeTo(1.5, 0.0001));
      expect(en.parseNumber('1.5'), closeTo(1.5, 0.0001));
      expect(id.parseNumber('1,5'), closeTo(1.5, 0.0001));
      expect(id.parseNumber('1.5'), closeTo(1.5, 0.0001));

      expect(en.parseNumber('abc'), isNull);
      expect(en.parseNumber('1.444,70'), isNull);
      expect(id.parseNumber('1,444.70'), isNull);
      expect(en.parseNumber(''), isNull);
    });

    test('formatDateTime formats yyyy-MM-dd HH:mm in both languages', () {
      final date = DateTime(2026, 12, 10, 14, 30);
      expect(en.formatDateTime(date), '2026-12-10 14:30');
      expect(id.formatDateTime(date), '2026-12-10 14:30');
    });
  });

  group('DESIGN 9 completeness', () {
    test('every UI key exists and ID differs from EN unless identical in spec',
        () {
      const identicalInSpec = {
        'appName',
        'buttonOk',
        'unitKwh',
        'navDashboard',
        'navAudit',
        'navWhatIf',
        'fieldEmail',
        'guestName',
      };

      final pairs = <String, (String, String)>{
        'appName': (en.appName, id.appName),
        'tagline': (en.tagline, id.tagline),
        'buttonCancel': (en.buttonCancel, id.buttonCancel),
        'buttonSave': (en.buttonSave, id.buttonSave),
        'buttonDelete': (en.buttonDelete, id.buttonDelete),
        'buttonOk': (en.buttonOk, id.buttonOk),
        'dialogErrorTitle': (en.dialogErrorTitle, id.dialogErrorTitle),
        'requiredField': (en.requiredField, id.requiredField),
        'invalidNumber': (en.invalidNumber, id.invalidNumber),
        'invalidEmail': (en.invalidEmail, id.invalidEmail),
        'tooltipLanguage': (en.tooltipLanguage, id.tooltipLanguage),
        'tooltipToDark': (en.tooltipToDark, id.tooltipToDark),
        'tooltipToLight': (en.tooltipToLight, id.tooltipToLight),
        'buttonAddDevice': (en.buttonAddDevice, id.buttonAddDevice),
        'buttonLoadSample': (en.buttonLoadSample, id.buttonLoadSample),
        'emptyDevicesTitle': (en.emptyDevicesTitle, id.emptyDevicesTitle),
        'emptyDevicesBody': (en.emptyDevicesBody, id.emptyDevicesBody),
        'unitKwh': (en.unitKwh, id.unitKwh),
        'perMonth': (en.perMonth, id.perMonth),
        'navDashboard': (en.navDashboard, id.navDashboard),
        'navDevices': (en.navDevices, id.navDevices),
        'navAudit': (en.navAudit, id.navAudit),
        'navWhatIf': (en.navWhatIf, id.navWhatIf),
        'titleManageDevices': (en.titleManageDevices, id.titleManageDevices),
        'titleAuditResults': (en.titleAuditResults, id.titleAuditResults),
        'titleWhatIf': (en.titleWhatIf, id.titleWhatIf),
        'tabSignIn': (en.tabSignIn, id.tabSignIn),
        'tabRegister': (en.tabRegister, id.tabRegister),
        'fieldName': (en.fieldName, id.fieldName),
        'fieldEmail': (en.fieldEmail, id.fieldEmail),
        'fieldPassword': (en.fieldPassword, id.fieldPassword),
        'buttonSignIn': (en.buttonSignIn, id.buttonSignIn),
        'buttonCreateAccount':
            (en.buttonCreateAccount, id.buttonCreateAccount),
        'buttonContinueGuest':
            (en.buttonContinueGuest, id.buttonContinueGuest),
        'dividerOr': (en.dividerOr, id.dividerOr),
        'guestNote': (en.guestNote, id.guestNote),
        'passwordHint': (en.passwordHint, id.passwordHint),
        'tooltipShowPassword':
            (en.tooltipShowPassword, id.tooltipShowPassword),
        'tooltipHidePassword':
            (en.tooltipHidePassword, id.tooltipHidePassword),
        'guestName': (en.guestName, id.guestName),
        'tooltipSignOut': (en.tooltipSignOut, id.tooltipSignOut),
        'confirmSignOutTitle':
            (en.confirmSignOutTitle, id.confirmSignOutTitle),
        'confirmSignOutGuestBody':
            (en.confirmSignOutGuestBody, id.confirmSignOutGuestBody),
        'thisMonth': (en.thisMonth, id.thisMonth),
        'statDevices': (en.statDevices, id.statDevices),
        'statWasteful': (en.statWasteful, id.statWasteful),
        'topConsumer': (en.topConsumer, id.topConsumer),
        'noWastefulDevices': (en.noWastefulDevices, id.noWastefulDevices),
        'costSettings': (en.costSettings, id.costSettings),
        'fieldTariff': (en.fieldTariff, id.fieldTariff),
        'fieldCostMethod': (en.fieldCostMethod, id.fieldCostMethod),
        'buttonUpdateTariff': (en.buttonUpdateTariff, id.buttonUpdateTariff),
        'tariffUpdated': (en.tariffUpdated, id.tariffUpdated),
        'lastSavedAudit': (en.lastSavedAudit, id.lastSavedAudit),
        'noSavedAudit': (en.noSavedAudit, id.noSavedAudit),
        'wastefulDevicesLabel':
            (en.wastefulDevicesLabel, id.wastefulDevicesLabel),
        'noneLabel': (en.noneLabel, id.noneLabel),
        'dialogAddDevice': (en.dialogAddDevice, id.dialogAddDevice),
        'dialogEditDevice': (en.dialogEditDevice, id.dialogEditDevice),
        'fieldDeviceType': (en.fieldDeviceType, id.fieldDeviceType),
        'fieldDeviceName': (en.fieldDeviceName, id.fieldDeviceName),
        'fieldWatt': (en.fieldWatt, id.fieldWatt),
        'fieldHours': (en.fieldHours, id.fieldHours),
        'fieldDays': (en.fieldDays, id.fieldDays),
        'tooltipEdit': (en.tooltipEdit, id.tooltipEdit),
        'tooltipDelete': (en.tooltipDelete, id.tooltipDelete),
        'confirmDeleteTitle': (en.confirmDeleteTitle, id.confirmDeleteTitle),
        'confirmSampleTitle': (en.confirmSampleTitle, id.confirmSampleTitle),
        'confirmSampleBody': (en.confirmSampleBody, id.confirmSampleBody),
        'deviceSaved': (en.deviceSaved, id.deviceSaved),
        'deviceDeleted': (en.deviceDeleted, id.deviceDeleted),
        'sampleLoaded': (en.sampleLoaded, id.sampleLoaded),
        'badgeWasteful': (en.badgeWasteful, id.badgeWasteful),
        'tipsTitle': (en.tipsTitle, id.tipsTitle),
        'scheduleTitle': (en.scheduleTitle, id.scheduleTitle),
        'scheduleSubtitle': (en.scheduleSubtitle, id.scheduleSubtitle),
        'buttonSaveAudit': (en.buttonSaveAudit, id.buttonSaveAudit),
        'auditSaved': (en.auditSaved, id.auditSaved),
        'chooseDevice': (en.chooseDevice, id.chooseDevice),
        'buttonReset': (en.buttonReset, id.buttonReset),
        'resultBefore': (en.resultBefore, id.resultBefore),
        'resultAfter': (en.resultAfter, id.resultAfter),
        'whatIfHint': (en.whatIfHint, id.whatIfHint),
        'simulationNote': (en.simulationNote, id.simulationNote),
        'sharePercent': (en.sharePercent(69), id.sharePercent(69)),
        'greeting': (en.greeting('Alex'), id.greeting('Alex')),
        'deviceSummary': (
          en.deviceSummary('800', '9', '30'),
          id.deviceSummary('800', '9', '30'),
        ),
        'confirmDeleteBody': (
          en.confirmDeleteBody('AC'),
          id.confirmDeleteBody('AC'),
        ),
        'tariffLine': (
          en.tariffLine('Rp1,444.70', 'Flat rate'),
          id.tariffLine('Rp1,444.70', 'Flat rate'),
        ),
        'currentValue': (en.currentValue('9'), id.currentValue('9')),
        'saveSentence': (
          en.saveSentence('48.0', 'Rp69,346'),
          id.saveSentence('48.0', 'Rp69,346'),
        ),
        'extraSentence': (
          en.extraSentence('24.0', 'Rp34,673'),
          id.extraSentence('24.0', 'Rp34,673'),
        ),
      };

      for (final entry in pairs.entries) {
        final (enText, idText) = entry.value;
        expect(enText.trim(), isNotEmpty, reason: '${entry.key} EN empty');
        expect(idText.trim(), isNotEmpty, reason: '${entry.key} ID empty');
        if (identicalInSpec.contains(entry.key)) {
          expect(idText, enText, reason: '${entry.key} should match EN');
        } else {
          expect(idText, isNot(enText), reason: '${entry.key} ID == EN');
        }
      }
    });
  });
}
