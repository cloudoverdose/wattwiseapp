import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:wattwise/app/app_container.dart';
import 'package:wattwise/app/app_state.dart';
import 'package:wattwise/data/app_database.dart';
import 'package:wattwise/l10n/app_language.dart';
import 'package:wattwise/main.dart';
import 'package:wattwise/models/device_type.dart';
import 'package:wattwise/ui/screens/login_register_screen.dart';
import 'package:wattwise/ui/widgets/empty_state.dart';
import 'package:wattwise/ui/widgets/error_dialog.dart';
import 'package:wattwise/ui/widgets/stat_tile.dart';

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

  group('DashboardScreen', () {
    testWidgets(
        'Guest sees empty state with Cost settings, no Last saved audit, and sign out confirm',
        (tester) async {
      final db = AppDatabase.forTesting();
      addTearDown(db.close);
      final state = AppState(
        authService: AppContainer.createAuthService(db),
        database: db,
      );

      await tester.pumpWidget(WattWiseApp(state: state));
      await tester.ensureVisible(find.text('Continue as guest'));
      await tester.tap(find.text('Continue as guest'));
      await _drainLoading(tester, state);

      expect(find.text('Hello, Guest'), findsOneWidget);
      expect(find.byType(EmptyState), findsOneWidget);
      expect(find.byType(StatTile), findsNothing);
      expect(find.text('Cost settings'), findsOneWidget);
      expect(find.text('Last saved audit'), findsNothing);

      await tester.tap(find.byIcon(Icons.logout_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Sign out?'), findsOneWidget);
      expect(
        find.text('Guest data is not saved and will be lost.'),
        findsOneWidget,
      );
      await tester.tap(find.widgetWithText(TextButton, 'Sign out'));
      await tester.pumpAndSettle();

      expect(find.byType(LoginRegisterScreen), findsOneWidget);
    });

    testWidgets(
        'displays sample summary, updates tariff & cost method, and handles invalid tariff',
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

      expect(find.text('312.0 kWh'), findsOneWidget);
      expect(find.text('Rp450,746'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('Air Conditioner'), findsOneWidget);
      expect(find.text('216.0 kWh · Rp312,055'), findsOneWidget);

      // Switch Cost method to Progressive blocks.
      final methodDropdown = find.byKey(
        const ValueKey('dashboard_cost_method_flat'),
      );
      await tester.ensureVisible(methodDropdown);
      await tester.tap(methodDropdown);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Progressive blocks').last);
      await tester.pumpAndSettle();

      expect(find.text('Rp491,198'), findsOneWidget);

      // Switch back to Flat rate and update tariff to 1352.
      await tester.tap(
        find.byKey(const ValueKey('dashboard_cost_method_progressive')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Flat rate').last);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('dashboard_tariff')),
        '1352',
      );
      await tester.ensureVisible(find.text('Update tariff'));
      await tester.tap(find.text('Update tariff'));
      await tester.pumpAndSettle();

      expect(find.text('Tariff updated.'), findsOneWidget);
      expect(find.text('Rp421,824'), findsOneWidget);

      // Invalid tariff <= 0 shows ErrorDialog and reverts field to active value.
      await tester.enterText(
        find.byKey(const ValueKey('dashboard_tariff')),
        '-10',
      );
      await tester.tap(find.text('Update tariff'));
      await tester.pumpAndSettle();

      expect(find.byType(ErrorDialog), findsOneWidget);
      expect(find.text('Tariff must be greater than 0.'), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      final tariffField = tester.widget<TextFormField>(
        find.byKey(const ValueKey('dashboard_tariff')),
      );
      expect(tariffField.controller?.text, '1352.00');
    });

    testWidgets(
        'shows no wasteful devices message when none are wasteful, and translates to ID',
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
          type: DeviceType.refrigerator,
          name: 'Fridge',
          watt: 100,
          hoursPerDay: 24,
          daysPerMonth: 30,
        ),
      );

      await tester.pumpWidget(WattWiseApp(state: state));
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
      expect(find.text('No wasteful devices found.'), findsOneWidget);

      state.setLanguage(AppLanguage.id);
      await tester.pumpAndSettle();

      expect(find.text('Halo, Guest'), findsOneWidget);
      expect(find.text('Tidak ada perangkat boros.'), findsOneWidget);
      expect(find.text('Pengaturan biaya'), findsOneWidget);
    });

    testWidgets(
        'Member sees Last saved audit, persists tariff, and signs out directly',
        (tester) async {
      final db = AppDatabase.forTesting();
      addTearDown(db.close);
      final state = AppState(
        authService: AppContainer.createAuthService(db),
        database: db,
      );

      await _drainDb(
        tester,
        () => state.register(
          name: 'Nadin',
          email: 'nadin@example.com',
          password: 'password',
        ),
      );
      await _drainDb(tester, state.loadSampleDevices);

      await tester.pumpWidget(WattWiseApp(state: state));

      expect(find.text('Hello, Nadin'), findsOneWidget);
      expect(find.text('Last saved audit'), findsOneWidget);
      expect(
        find.text('No saved audit yet. Save one from Audit Results.'),
        findsOneWidget,
      );

      // Save audit and verify Dashboard displays snapshot.
      await _drainDb(tester, state.saveAudit);
      await tester.ensureVisible(find.text('Wasteful devices: Air Conditioner'));
      expect(find.text('Wasteful devices: Air Conditioner'), findsOneWidget);

      // Update tariff for Member.
      await tester.ensureVisible(
        find.byKey(const ValueKey('dashboard_tariff')),
      );
      await tester.enterText(
        find.byKey(const ValueKey('dashboard_tariff')),
        '1500',
      );
      await tester.ensureVisible(find.text('Update tariff'));
      await tester.tap(find.text('Update tariff'));
      await tester.pump();
      for (var i = 0;
          i < 100 &&
              find.byType(CircularProgressIndicator).evaluate().isNotEmpty;
          i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump();
      }
      await tester.pumpAndSettle();

      // Member signs out directly without dialog.
      await tester.ensureVisible(find.byIcon(Icons.logout_rounded));
      await tester.tap(find.byIcon(Icons.logout_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Sign out?'), findsNothing);
      expect(find.byType(LoginRegisterScreen), findsOneWidget);

      // Re-login and verify tariff persisted.
      await _drainDb(
        tester,
        () => state.login(email: 'nadin@example.com', password: 'password'),
      );
      expect(state.tariff, closeTo(1500, 0.001));
    });
  });
}
