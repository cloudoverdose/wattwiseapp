import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:wattwise/app/app_container.dart';
import 'package:wattwise/app/app_state.dart';
import 'package:wattwise/data/app_database.dart';
import 'package:wattwise/l10n/app_language.dart';
import 'package:wattwise/l10n/app_strings.dart';
import 'package:wattwise/main.dart';
import 'package:wattwise/models/device_type.dart';
import 'package:wattwise/ui/theme.dart';

Future<void> _drainDb(
  WidgetTester tester,
  Future<void> Function() action,
) async {
  await tester.runAsync(action);
  await tester.pumpAndSettle();
}

void _configureViewport(
  WidgetTester tester, {
  required double width,
  double height = 844,
  double textScale = 1.3,
}) {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1.0;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
}

void _resetViewport(WidgetTester tester) {
  tester.view.resetPhysicalSize();
  tester.view.resetDevicePixelRatio();
  tester.platformDispatcher.clearTextScaleFactorTestValue();
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('Layout polish S6g', () {
    testWidgets(
      'pins Add device and Save audit above bottom navigation with bottom clearance',
      (tester) async {
        _configureViewport(tester, width: 390, textScale: 1.0);
        addTearDown(() => _resetViewport(tester));

        final db = AppDatabase.forTesting();
        addTearDown(db.close);
        final state = AppState(
          authService: AppContainer.createAuthService(db),
          database: db,
        );

        await _drainDb(
          tester,
          () => state.register(
            name: 'Alex',
            email: 'alex@example.com',
            password: 'password123',
          ),
        );
        // Only 1 device so the list is short and pinned positioning is obvious.
        await _drainDb(
          tester,
          () => state.addDevice(
            type: DeviceType.ac,
            name: 'AC Living Room',
            watt: 800,
            hoursPerDay: 9,
            daysPerMonth: 30,
          ),
        );

        await tester.pumpWidget(WattWiseApp(state: state));
        final navRect = tester.getRect(find.byType(NavigationBar));

        // 1. Manage Devices -> Add device pinned near bottom above NavigationBar.
        await tester.tap(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text('Devices'),
          ),
        );
        await tester.pumpAndSettle();

        final addBtnFinder = find.widgetWithText(FilledButton, 'Add device');
        expect(addBtnFinder, findsOneWidget);
        final addRectBefore = tester.getRect(addBtnFinder);
        expect(addRectBefore.bottom, greaterThan(navRect.top - 40));
        expect(addRectBefore.bottom, lessThanOrEqualTo(navRect.top));

        final devicesScroll = tester.widget<SingleChildScrollView>(
          find.byType(SingleChildScrollView),
        );
        expect(
          (devicesScroll.padding as EdgeInsets).bottom,
          greaterThanOrEqualTo(wattBottomButtonClearance),
        );

        await tester.drag(
          find.byType(SingleChildScrollView),
          const Offset(0, -150),
        );
        await tester.pumpAndSettle();
        expect(tester.getRect(addBtnFinder), addRectBefore);

        // 2. Audit Results -> Save audit pinned near bottom above NavigationBar.
        await tester.tap(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text('Audit'),
          ),
        );
        await tester.pumpAndSettle();

        final saveBtnFinder = find.widgetWithText(FilledButton, 'Save audit');
        expect(saveBtnFinder, findsOneWidget);
        final saveRectBefore = tester.getRect(saveBtnFinder);
        expect(saveRectBefore.bottom, greaterThan(navRect.top - 40));
        expect(saveRectBefore.bottom, lessThanOrEqualTo(navRect.top));

        final auditScroll = tester.widget<SingleChildScrollView>(
          find.byType(SingleChildScrollView),
        );
        expect(
          (auditScroll.padding as EdgeInsets).bottom,
          greaterThanOrEqualTo(wattBottomButtonClearance),
        );

        await tester.drag(
          find.byType(SingleChildScrollView),
          const Offset(0, -150),
        );
        await tester.pumpAndSettle();
        expect(tester.getRect(saveBtnFinder), saveRectBefore);
      },
    );

    testWidgets(
      'AppShell switches between NavigationBar (<720) and NavigationRail (>=720) with max 720 content width',
      (tester) async {
        addTearDown(() => _resetViewport(tester));

        final db = AppDatabase.forTesting();
        addTearDown(db.close);
        final state = AppState(
          authService: AppContainer.createAuthService(db),
          database: db,
        );
        await _drainDb(tester, state.continueAsGuest);
        await _drainDb(tester, state.loadSampleDevices);

        // Narrow width < 720 -> bottom NavigationBar
        _configureViewport(tester, width: 390, textScale: 1.0);
        await tester.pumpWidget(WattWiseApp(state: state));
        expect(find.byType(NavigationBar), findsOneWidget);
        expect(find.byType(NavigationRail), findsNothing);

        // Breakpoint width = 720 -> NavigationRail
        _configureViewport(tester, width: 720, textScale: 1.0);
        await tester.pumpAndSettle();
        expect(find.byType(NavigationRail), findsOneWidget);
        expect(find.byType(NavigationBar), findsNothing);

        // Wide width = 1024 -> NavigationRail and centered content <= 720
        _configureViewport(tester, width: 1024, textScale: 1.0);
        await tester.pumpAndSettle();
        expect(find.byType(NavigationRail), findsOneWidget);
        expect(find.byType(NavigationBar), findsNothing);

        final railRect = tester.getRect(find.byType(NavigationRail));
        final scrollRect =
            tester.getRect(find.byType(SingleChildScrollView).first);
        expect(scrollRect.width, lessThanOrEqualTo(wattMaxContentWidth));
        final areaWidth = 1024 - railRect.width;
        final leftMargin = scrollRect.left - railRect.right;
        expect(leftMargin, closeTo((areaWidth - scrollRect.width) / 2, 4));
      },
    );

    testWidgets(
      'LoginRegisterScreen renders without overflow at 390 and 1024, scale 1.3, light/dark, EN/ID',
      (tester) async {
        addTearDown(() => _resetViewport(tester));

        final db = AppDatabase.forTesting();
        addTearDown(db.close);
        final state = AppState(
          authService: AppContainer.createAuthService(db),
          database: db,
        );

        await tester.pumpWidget(WattWiseApp(state: state));

        for (final width in [390.0, 1024.0]) {
          _configureViewport(tester, width: width, textScale: 1.3);
          for (final lang in [AppLanguage.en, AppLanguage.id]) {
            state.setLanguage(lang);
            for (final brightness in [Brightness.light, Brightness.dark]) {
              state.toggleTheme(
                brightness == Brightness.dark
                    ? Brightness.light
                    : Brightness.dark,
              );
              await tester.pumpAndSettle();

              // Verify Sign In tab
              expect(tester.takeException(), isNull);
              // Switch to Register tab and verify
              await tester.tap(find.text(AppStrings.of(lang).tabRegister));
              await tester.pumpAndSettle();
              expect(tester.takeException(), isNull);
              // Switch back to Sign In tab
              await tester.tap(find.text(AppStrings.of(lang).tabSignIn));
              await tester.pumpAndSettle();
            }
          }
        }
      },
    );

    testWidgets(
      'All authenticated screens render without overflow at 390 and 1024, scale 1.3, light/dark, EN/ID',
      (tester) async {
        addTearDown(() => _resetViewport(tester));

        final db = AppDatabase.forTesting();
        addTearDown(db.close);
        final state = AppState(
          authService: AppContainer.createAuthService(db),
          database: db,
        );

        await _drainDb(
          tester,
          () => state.register(
            name: 'Alex',
            email: 'alex@example.com',
            password: 'password123',
          ),
        );
        await _drainDb(tester, state.loadSampleDevices);
        await _drainDb(tester, state.saveAudit);

        await tester.pumpWidget(WattWiseApp(state: state));

        for (final width in [390.0, 1024.0]) {
          _configureViewport(tester, width: width, textScale: 1.3);
          for (final lang in [AppLanguage.en, AppLanguage.id]) {
            state.setLanguage(lang);
            final strings = AppStrings.of(lang);
            for (final brightness in [Brightness.light, Brightness.dark]) {
              state.toggleTheme(
                brightness == Brightness.dark
                    ? Brightness.light
                    : Brightness.dark,
              );
              await tester.pumpAndSettle();

              final navType = width < 720 ? NavigationBar : NavigationRail;
              for (final navLabel in [
                strings.navDashboard,
                strings.navDevices,
                strings.navAudit,
                strings.navWhatIf,
              ]) {
                await tester.tap(
                  find.descendant(
                    of: find.byType(navType),
                    matching: find.text(navLabel),
                  ),
                );
                await tester.pumpAndSettle();
                expect(
                  tester.takeException(),
                  isNull,
                  reason: 'Overflow on $navLabel w=$width $lang $brightness',
                );
              }
            }
          }
        }
      },
    );

    testWidgets(
      'truncates long device names to single line with ellipsis across cards',
      (tester) async {
        _configureViewport(tester, width: 390, textScale: 1.3);
        addTearDown(() => _resetViewport(tester));

        const longName =
            'Super Ultra Mega Inverter Air Conditioner Living Room Upstairs';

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
            type: DeviceType.ac,
            name: longName,
            watt: 800,
            hoursPerDay: 9,
            daysPerMonth: 30,
          ),
        );

        await tester.pumpWidget(WattWiseApp(state: state));

        // 1. Dashboard (Top consumer card)
        final dashText = tester.widget<Text>(find.text(longName));
        expect(dashText.maxLines, 1);
        expect(dashText.overflow, TextOverflow.ellipsis);
        expect(tester.takeException(), isNull);

        // 2. Manage Devices card
        await tester.tap(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text('Devices'),
          ),
        );
        await tester.pumpAndSettle();
        final deviceCardText = tester.widget<Text>(find.text(longName));
        expect(deviceCardText.maxLines, 1);
        expect(deviceCardText.overflow, TextOverflow.ellipsis);
        expect(tester.takeException(), isNull);

        // 3. Audit Results (device breakdown card + smart schedule card)
        await tester.tap(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text('Audit'),
          ),
        );
        await tester.pumpAndSettle();
        final auditTexts = tester.widgetList<Text>(find.text(longName)).toList();
        expect(auditTexts.length, greaterThanOrEqualTo(2));
        for (final t in auditTexts) {
          expect(t.maxLines, 1);
          expect(t.overflow, TextOverflow.ellipsis);
        }
        expect(tester.takeException(), isNull);
      },
    );
  });
}
