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
}
