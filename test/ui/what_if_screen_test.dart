import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:wattwise/app/app_container.dart';
import 'package:wattwise/app/app_state.dart';
import 'package:wattwise/data/app_database.dart';
import 'package:wattwise/l10n/app_language.dart';
import 'package:wattwise/main.dart';
import 'package:wattwise/models/device_type.dart';
import 'package:wattwise/ui/widgets/empty_state.dart';

Future<void> _drainDb(
  WidgetTester tester,
  Future<void> Function() action,
) async {
  await tester.runAsync(action);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('WhatIfScreen', () {
    testWidgets('shows empty state when no devices exist', (tester) async {
      final db = AppDatabase.forTesting();
      addTearDown(db.close);
      final state = AppState(
        authService: AppContainer.createAuthService(db),
        database: db,
      );

      await _drainDb(tester, state.continueAsGuest);
      await tester.pumpWidget(WattWiseApp(state: state));

      await tester.tap(find.text('What-If'));
      await tester.pumpAndSettle();

      expect(find.byType(EmptyState), findsOneWidget);
      expect(find.text('No devices yet'), findsOneWidget);
    });

    testWidgets(
        'selects most wasteful device, simulates AC 9->7 and 9->10, resets, and keeps devices unchanged',
        (tester) async {
      final db = AppDatabase.forTesting();
      addTearDown(db.close);
      final state = AppState(
        authService: AppContainer.createAuthService(db),
        database: db,
      );

      await _drainDb(tester, state.continueAsGuest);
      await _drainDb(tester, state.loadSampleDevices);
      await tester.pumpWidget(WattWiseApp(state: state));

      await tester.tap(find.text('What-If'));
      await tester.pumpAndSettle();

      // Initial state: Air Conditioner selected, unchanged hint.
      expect(find.text('Air Conditioner'), findsOneWidget);
      expect(find.text('Current: 9'), findsOneWidget);
      expect(find.text('Current: 30'), findsOneWidget);
      expect(find.text('Change a value to see the savings.'), findsOneWidget);
      expect(find.text('312.0 kWh'), findsNWidgets(2));
      expect(find.text('Rp450,746'), findsNWidgets(2));

      // Step AC hours down from 9 to 7 (4 taps by 0.5).
      final hoursMinus = find.descendant(
        of: find.byKey(const ValueKey('whatif_hours_stepper')),
        matching: find.byIcon(Icons.remove_rounded),
      );
      await tester.ensureVisible(hoursMinus);
      for (var i = 0; i < 4; i++) {
        await tester.tap(hoursMinus);
      }
      await tester.pumpAndSettle();

      expect(find.text('7'), findsOneWidget);
      expect(find.text('312.0 kWh'), findsOneWidget);
      expect(find.text('264.0 kWh'), findsOneWidget);
      expect(find.text('Rp450,746'), findsOneWidget);
      expect(find.text('Rp381,401'), findsOneWidget);
      expect(
        find.text('You would save about 48.0 kWh and Rp69,346 per month.'),
        findsOneWidget,
      );

      // Step AC hours up from 7 to 10 (6 taps by 0.5) -> "more" banner.
      final hoursPlus = find.descendant(
        of: find.byKey(const ValueKey('whatif_hours_stepper')),
        matching: find.byIcon(Icons.add_rounded),
      );
      for (var i = 0; i < 6; i++) {
        await tester.tap(hoursPlus);
      }
      await tester.pumpAndSettle();

      expect(find.text('10'), findsOneWidget);
      expect(
        find.text('This would use about 24.0 kWh and Rp34,673 more per month.'),
        findsOneWidget,
      );

      // Translate to Indonesian.
      state.setLanguage(AppLanguage.id);
      await tester.pumpAndSettle();
      expect(find.text('Simulasi What-If'), findsOneWidget);
      expect(find.text('Saat ini: 9'), findsOneWidget);
      expect(
        find.text(
          'Ini akan memakai sekitar 24,0 kWh dan Rp34.673 lebih banyak per bulan.',
        ),
        findsOneWidget,
      );

      // Reset returns to 9h / 30d.
      await tester.ensureVisible(find.text('Atur ulang'));
      await tester.tap(find.text('Atur ulang'));
      await tester.pumpAndSettle();
      expect(
        find.text('Ubah salah satu nilai untuk melihat penghematan.'),
        findsOneWidget,
      );

      // Original devices remain unchanged (B6).
      final ac = state.devices.firstWhere((d) => d.type == DeviceType.ac);
      expect(ac.hoursPerDay, closeTo(9.0, 0.001));
      expect(ac.daysPerMonth, 30);
    });

    testWidgets(
        'selects largest consumer when none wasteful and disables steppers at bounds',
        (tester) async {
      final db = AppDatabase.forTesting();
      addTearDown(db.close);
      final state = AppState(
        authService: AppContainer.createAuthService(db),
        database: db,
      );

      await _drainDb(tester, state.continueAsGuest);
      await _drainDb(
        tester,
        () => state.addDevice(
          type: DeviceType.lamp,
          name: 'Lamp',
          watt: 10,
          hoursPerDay: 1,
          daysPerMonth: 31,
        ),
      );
      await _drainDb(
        tester,
        () => state.addDevice(
          type: DeviceType.refrigerator,
          name: 'Big Fridge',
          watt: 100,
          hoursPerDay: 24,
          daysPerMonth: 31,
        ),
      );

      await tester.pumpWidget(WattWiseApp(state: state));
      await tester.tap(find.text('What-If'));
      await tester.pumpAndSettle();

      // Big Fridge (74.4 kWh) selected as largest consumer (neither is wasteful).
      expect(find.text('Big Fridge'), findsOneWidget);

      // Hours is 24 -> increment disabled; days is 31 -> increment disabled.
      final hoursPlusBtn = tester.widget<IconButton>(
        find.descendant(
          of: find.byKey(const ValueKey('whatif_hours_stepper')),
          matching: find.byType(IconButton),
        ).last,
      );
      final daysPlusBtn = tester.widget<IconButton>(
        find.descendant(
          of: find.byKey(const ValueKey('whatif_days_stepper')),
          matching: find.byType(IconButton),
        ).last,
      );
      expect(hoursPlusBtn.onPressed, isNull);
      expect(daysPlusBtn.onPressed, isNull);

      // Switch to Lamp (1h, 31d) and step hours down to 0 -> decrement disabled.
      await tester.tap(find.byKey(ValueKey('whatif_device_${state.devices.last.id}')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lamp').last);
      await tester.pumpAndSettle();

      final hoursMinus = find.descendant(
        of: find.byKey(const ValueKey('whatif_hours_stepper')),
        matching: find.byIcon(Icons.remove_rounded),
      );
      await tester.ensureVisible(hoursMinus);
      await tester.tap(hoursMinus);
      await tester.tap(hoursMinus);
      await tester.pumpAndSettle();

      final hoursMinusBtn = tester.widget<IconButton>(
        find.descendant(
          of: find.byKey(const ValueKey('whatif_hours_stepper')),
          matching: find.byType(IconButton),
        ).first,
      );
      expect(hoursMinusBtn.onPressed, isNull);
    });
  });
}
