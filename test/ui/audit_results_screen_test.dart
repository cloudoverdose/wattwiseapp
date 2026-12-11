import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:wattwise/app/app_container.dart';
import 'package:wattwise/app/app_state.dart';
import 'package:wattwise/data/app_database.dart';
import 'package:wattwise/l10n/app_language.dart';
import 'package:wattwise/main.dart';
import 'package:wattwise/ui/widgets/empty_state.dart';
import 'package:wattwise/ui/widgets/waste_badge.dart';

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

  group('AuditResultsScreen', () {
    testWidgets('shows empty state and loads sample data for Guest without Save audit',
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

      await tester.tap(find.text('Audit'));
      await tester.pumpAndSettle();

      expect(find.byType(EmptyState), findsOneWidget);
      expect(find.text('Save audit'), findsNothing);

      // Load sample data from empty state.
      await tester.tap(find.text('Load sample data'));
      await tester.pumpAndSettle();

      // Summary card values.
      expect(find.text('312.0 kWh'), findsOneWidget);
      expect(find.text('Rp450,746'), findsOneWidget);
      expect(find.text('Tariff Rp1,444.70/kWh · Flat rate'), findsOneWidget);

      // Sorted kWh descending: AC before Refrigerator before Fan.
      final acY = tester.getTopLeft(find.text('Air Conditioner').first).dy;
      final fridgeY = tester.getTopLeft(find.text('Refrigerator')).dy;
      final fanY = tester.getTopLeft(find.text('Fan')).dy;
      expect(acY, lessThan(fridgeY));
      expect(fridgeY, lessThan(fanY));

      // Only AC is wasteful with WasteBadge and both waste reasons.
      expect(find.byType(WasteBadge), findsOneWidget);
      expect(find.text('High share of total usage'), findsOneWidget);
      expect(
        find.text('Used longer than the recommended hours'),
        findsOneWidget,
      );

      // AC saving tips expanded by default; Refrigerator collapsed until tapped.
      expect(
        find.text(
          'Set the temperature to 24-26 °C and reduce usage hours. '
          'Clean the filter regularly.',
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          'Check the door seal and avoid overfilling. '
          'Do not store hot food inside.',
        ),
        findsNothing,
      );

      final fridgeTipsToggle = find.text('Saving tips').at(1);
      await tester.ensureVisible(fridgeTipsToggle);
      await tester.tap(fridgeTipsToggle);
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Check the door seal and avoid overfilling. '
          'Do not store hot food inside.',
        ),
        findsOneWidget,
      );

      // ShareBar Semantics label includes name, percentage, and wasteful status.
      expect(
        find.bySemanticsLabel('Air Conditioner, 69% of total, Wasteful'),
        findsOneWidget,
      );

      // Smart schedule shows only AC and Washing Machine.
      expect(find.text('Smart schedule'), findsOneWidget);
      expect(
        find.text(
          'Use it in the evening or at night when the room is cooler, '
          'and avoid the hottest hours of the day.',
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          'Wash during the day or on weekends in one batch '
          'instead of spreading loads across the week.',
        ),
        findsOneWidget,
      );

      // Guest still does not see Save audit button.
      expect(find.text('Save audit'), findsNothing);
    });

    testWidgets(
        'Member does not auto-save on view, saves only on Save audit, and translates to ID',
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
      await tester.tap(find.text('Audit'));
      await tester.pumpAndSettle();

      // Viewing AuditResultsScreen does not save anything.
      expect(state.lastSnapshot, isNull);
      expect(find.text('Save audit'), findsOneWidget);

      await tester.tap(find.text('Save audit'));
      await tester.pump();
      for (var i = 0; i < 100 && state.lastSnapshot == null; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump();
      }
      await tester.pumpAndSettle();

      expect(state.lastSnapshot, isNotNull);
      expect(state.lastSnapshot!.wastefulDevices, ['Air Conditioner']);
      expect(find.text('Audit saved.'), findsOneWidget);

      // Switch to Indonesian and verify translations.
      state.setLanguage(AppLanguage.id);
      await tester.pumpAndSettle();

      expect(find.text('Hasil Audit'), findsOneWidget);
      expect(find.text('312,0 kWh'), findsOneWidget);
      expect(find.text('Rp450.746'), findsOneWidget);
      expect(find.text('Jadwal pintar'), findsOneWidget);
      expect(find.text('Simpan audit'), findsOneWidget);
    });
  });
}
