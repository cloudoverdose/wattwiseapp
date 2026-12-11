import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:wattwise/app/app_container.dart';
import 'package:wattwise/app/app_state.dart';
import 'package:wattwise/data/app_database.dart';
import 'package:wattwise/main.dart';
import 'package:wattwise/ui/screens/login_register_screen.dart';
import 'package:wattwise/ui/screens/splash_screen.dart';
import 'package:wattwise/ui/theme.dart';
import 'package:wattwise/ui/widgets/app_logo.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('SplashScreen', () {
    testWidgets(
      'shows SplashScreen until initializer completes, then switches to LoginRegisterScreen',
      (tester) async {
        final completer = Completer<AppState>();
        final db = AppDatabase.forTesting();
        addTearDown(db.close);

        await tester.pumpWidget(
          WattWiseApp(initializeApp: () => completer.future),
        );

        expect(find.byType(SplashScreen), findsOneWidget);
        expect(find.byType(AppLogo), findsOneWidget);
        expect(find.text('WattWise'), findsOneWidget);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.byType(LoginRegisterScreen), findsNothing);

        final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
        final theme = Theme.of(tester.element(find.byType(Scaffold)));
        expect(scaffold.backgroundColor, isNull);
        expect(theme.scaffoldBackgroundColor, wattLightTheme.scaffoldBackgroundColor);

        completer.complete(
          AppState(
            authService: AppContainer.createAuthService(db),
            database: db,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(SplashScreen), findsNothing);
        expect(find.byType(LoginRegisterScreen), findsOneWidget);
        expect(find.byType(AppLogo), findsOneWidget);
      },
    );

    testWidgets(
      'follows system dark background on SplashScreen and prepares real AppDatabase',
      (tester) async {
        tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

        final db = AppDatabase.forTesting();
        addTearDown(db.close);

        await tester.pumpWidget(
          WattWiseApp(
            initializeApp: () async {
              await db.database;
              return AppState(
                authService: AppContainer.createAuthService(db),
                database: db,
              );
            },
          ),
        );

        expect(find.byType(SplashScreen), findsOneWidget);
        final theme = Theme.of(tester.element(find.byType(Scaffold)));
        expect(theme.scaffoldBackgroundColor, wattDarkTheme.scaffoldBackgroundColor);

        await tester.runAsync(() => db.database);
        await tester.pumpAndSettle();

        expect(find.byType(SplashScreen), findsNothing);
        expect(find.byType(LoginRegisterScreen), findsOneWidget);
      },
    );
  });
}
