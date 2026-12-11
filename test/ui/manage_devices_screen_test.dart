import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:wattwise/app/app_container.dart';
import 'package:wattwise/app/app_state.dart';
import 'package:wattwise/data/app_database.dart';
import 'package:wattwise/l10n/app_language.dart';
import 'package:wattwise/main.dart';
import 'package:wattwise/models/device_type.dart';
import 'package:wattwise/ui/widgets/device_form_sheet.dart';
import 'package:wattwise/ui/widgets/empty_state.dart';
import 'package:wattwise/ui/widgets/error_dialog.dart';

Future<void> _drainLoading(WidgetTester tester, AppState state) async {
  await tester.pump();
  for (var i = 0; i < 100 && state.isLoading; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

Future<void> _openDevicesAsGuest(WidgetTester tester, AppState state) async {
  await tester.pumpWidget(WattWiseApp(state: state));
  await tester.ensureVisible(find.text('Continue as guest'));
  await tester.tap(find.text('Continue as guest'));
  await _drainLoading(tester, state);
  await tester.tap(find.text('Devices'));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('ManageDevicesScreen', () {
    testWidgets(
        'shows empty state, loads sample data with confirm when populated, and uses active language',
        (tester) async {
      final db = AppDatabase.forTesting();
      addTearDown(db.close);
      final state = AppState(
        authService: AppContainer.createAuthService(db),
        database: db,
      );

      await _openDevicesAsGuest(tester, state);
      expect(find.byType(EmptyState), findsOneWidget);
      expect(find.text('No devices yet'), findsOneWidget);

      // Load sample data directly when empty.
      await tester.tap(find.text('Load sample data'));
      await tester.pumpAndSettle();
      expect(state.devices.length, 5);
      expect(find.text('Air Conditioner'), findsOneWidget);
      expect(find.text('216.0 kWh'), findsOneWidget);
      expect(find.text('800 W · 9 h/day · 30 days/month'), findsOneWidget);

      // Switch to Indonesian and reload sample data -> asks confirmation.
      state.setLanguage(AppLanguage.id);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Muat data contoh'));
      await tester.pumpAndSettle();

      expect(find.text('Muat data contoh?'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Muat data contoh'));
      await tester.pumpAndSettle();

      expect(state.devices.length, 5);
      expect(find.text('AC'), findsOneWidget);
      expect(find.text('Kulkas'), findsOneWidget);
    });

    testWidgets(
        'validates invalid power and hours via ErrorDialog, supports decimal comma, edits, and deletes',
        (tester) async {
      final db = AppDatabase.forTesting();
      addTearDown(db.close);
      final state = AppState(
        authService: AppContainer.createAuthService(db),
        database: db,
      );

      // Wide viewport (>= 720) opens Dialog for form.
      tester.view.physicalSize = const Size(900, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await _openDevicesAsGuest(tester, state);
      await tester.tap(find.text('Add device'));
      await tester.pumpAndSettle();

      expect(find.byType(Dialog), findsOneWidget);
      expect(find.byType(DeviceFormSheet), findsOneWidget);

      // Default AC prefill: name Air Conditioner, watt 800.
      await tester.enterText(find.byKey(const ValueKey('device_watt')), '-50');
      await tester.enterText(find.byKey(const ValueKey('device_hours')), '1,5');
      await tester.enterText(find.byKey(const ValueKey('device_days')), '30');
      await tester.ensureVisible(find.widgetWithText(FilledButton, 'Save'));
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      expect(find.byType(ErrorDialog), findsOneWidget);
      expect(find.text('Power must be greater than 0 watts.'), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.byType(DeviceFormSheet), findsOneWidget);

      // Hours > 24 shows ErrorDialog and keeps form open.
      await tester.enterText(find.byKey(const ValueKey('device_watt')), '800');
      await tester.enterText(find.byKey(const ValueKey('device_hours')), '25');
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      expect(find.text('Hours per day must be between 0 and 24.'), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      // Valid comma decimal saves.
      await tester.enterText(find.byKey(const ValueKey('device_hours')), '1,5');
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      expect(find.byType(DeviceFormSheet), findsNothing);
      expect(state.devices.length, 1);
      expect(state.devices.first.hoursPerDay, closeTo(1.5, 0.001));

      // Edit device; changing type in edit mode keeps existing name and watt.
      await tester.tap(find.byIcon(Icons.edit_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('device_type')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Fan').last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('device_hours')), '2');
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await tester.pumpAndSettle();

      expect(state.devices.first.type, DeviceType.fan);
      expect(state.devices.first.name, 'Air Conditioner');
      expect(state.devices.first.hoursPerDay, closeTo(2, 0.001));

      // Delete with confirmation.
      await tester.tap(find.byIcon(Icons.delete_outline_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Delete device?'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Delete'));
      await tester.pumpAndSettle();

      expect(state.devices, isEmpty);
    });

    testWidgets('narrow viewport opens BottomSheet and prefills/clears Other watt',
        (tester) async {
      final db = AppDatabase.forTesting();
      addTearDown(db.close);
      final state = AppState(
        authService: AppContainer.createAuthService(db),
        database: db,
      );

      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await _openDevicesAsGuest(tester, state);
      await tester.tap(find.text('Add device'));
      await tester.pumpAndSettle();

      expect(find.byType(BottomSheet), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('device_type')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Other').last);
      await tester.pumpAndSettle();

      final wattField = tester.widget<TextFormField>(
        find.byKey(const ValueKey('device_watt')),
      );
      expect(wattField.controller?.text, isEmpty);
    });

    test('Member devices persist across signOut and login while Guest data resets',
        () async {
      final db = AppDatabase.forTesting();
      addTearDown(db.close);
      final auth = AppContainer.createAuthService(db);
      final state = AppState(authService: auth, database: db);

      await state.register(
        name: 'Nina',
        email: 'nina@example.com',
        password: 'password',
      );
      await state.addDevice(
        type: DeviceType.ac,
        name: 'AC',
        watt: 800,
        hoursPerDay: 9,
        daysPerMonth: 30,
      );
      expect(state.devices.length, 1);

      state.signOut();
      await state.login(email: 'nina@example.com', password: 'password');
      expect(state.devices.length, 1);
      expect(state.devices.first.name, 'AC');

      state.signOut();
      await state.continueAsGuest();
      await state.addDevice(
        type: DeviceType.fan,
        name: 'Guest Fan',
        watt: 50,
        hoursPerDay: 8,
        daysPerMonth: 30,
      );
      expect(state.devices.length, 1);

      state.signOut();
      await state.continueAsGuest();
      expect(state.devices, isEmpty);
    });
  });
}
