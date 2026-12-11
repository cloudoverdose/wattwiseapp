import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:wattwise/app/app_container.dart';
import 'package:wattwise/app/app_state.dart';
import 'package:wattwise/data/app_database.dart';
import 'package:wattwise/main.dart';
import 'package:wattwise/models/guest.dart';
import 'package:wattwise/models/member.dart';
import 'package:wattwise/ui/app_shell.dart';
import 'package:wattwise/ui/widgets/error_dialog.dart';
import 'package:wattwise/ui/widgets/hero_image.dart';

AppState _createTestState(AppDatabase db) => AppState(
      authService: AppContainer.createAuthService(db),
      database: db,
    );

Future<void> _tapAndWaitDb(
  WidgetTester tester,
  AppState state,
  Finder finder,
) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pump();
  for (var i = 0; i < 100 && state.isLoading; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('LoginRegisterScreen', () {
    testWidgets('validates empty fields and invalid email', (tester) async {
      final db = AppDatabase.forTesting();
      addTearDown(db.close);
      final state = _createTestState(db);
      await tester.pumpWidget(WattWiseApp(state: state));

      await tester.ensureVisible(
        find.widgetWithText(FilledButton, 'Sign in'),
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
      await tester.pump();

      expect(find.text('This field is required.'), findsNWidgets(2));

      await tester.enterText(
        find.byKey(const ValueKey('auth_email')),
        'not-an-email',
      );
      await tester.enterText(
        find.byKey(const ValueKey('auth_password')),
        'secret12',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
      await tester.pump();

      expect(find.text('Enter a valid email address.'), findsOneWidget);
    });

    testWidgets(
        'shows localized ErrorDialog for short password, duplicate email, and failed login',
        (tester) async {
      final db = AppDatabase.forTesting();
      addTearDown(db.close);
      final state = _createTestState(db);
      await tester.pumpWidget(WattWiseApp(state: state));

      // Switch to Register.
      await tester.tap(find.text('Register'));
      await tester.pumpAndSettle();
      expect(find.text('At least 8 characters.'), findsOneWidget);

      await tester.enterText(find.byKey(const ValueKey('auth_name')), 'Nina');
      await tester.enterText(
        find.byKey(const ValueKey('auth_email')),
        'nina@example.com',
      );
      await tester.enterText(
        find.byKey(const ValueKey('auth_password')),
        '1234567',
      );
      await tester.ensureVisible(
        find.widgetWithText(FilledButton, 'Create account'),
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.byType(ErrorDialog), findsOneWidget);
      expect(
        find.text('Password must be at least 8 characters.'),
        findsOneWidget,
      );
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      // Switch to Bahasa Indonesia and retry short password.
      await tester.ensureVisible(find.text('Bahasa Indonesia'));
      await tester.tap(find.text('Bahasa Indonesia'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.widgetWithText(FilledButton, 'Buat akun'),
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Buat akun'));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text('Kata sandi minimal 8 karakter.'), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      // Valid register succeeds and transitions to AppShell.
      await tester.enterText(
        find.byKey(const ValueKey('auth_password')),
        '12345678',
      );
      await _tapAndWaitDb(
        tester,
        state,
        find.widgetWithText(FilledButton, 'Buat akun'),
      );

      expect(state.currentUser, isA<Member>());
      expect(find.byType(AppShell), findsOneWidget);

      // Sign out and test duplicate email + failed login in English.
      await tester.tap(find.byIcon(Icons.logout_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Register'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('auth_name')), 'Nina2');
      await tester.enterText(
        find.byKey(const ValueKey('auth_email')),
        'nina@example.com',
      );
      await tester.enterText(
        find.byKey(const ValueKey('auth_password')),
        '12345678',
      );
      await _tapAndWaitDb(
        tester,
        state,
        find.widgetWithText(FilledButton, 'Create account'),
      );

      expect(find.text('This email is already registered.'), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      // Switch to Sign in and test wrong password.
      await tester.ensureVisible(find.text('Sign in').first);
      await tester.tap(find.text('Sign in').first);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('auth_email')),
        'nina@example.com',
      );
      await tester.enterText(
        find.byKey(const ValueKey('auth_password')),
        'wrongpass',
      );
      await _tapAndWaitDb(
        tester,
        state,
        find.widgetWithText(FilledButton, 'Sign in'),
      );

      expect(find.text('Incorrect email or password.'), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      // Correct password signs in.
      await tester.enterText(
        find.byKey(const ValueKey('auth_password')),
        '12345678',
      );
      await _tapAndWaitDb(
        tester,
        state,
        find.widgetWithText(FilledButton, 'Sign in'),
      );
      expect(state.currentUser, isA<Member>());
      expect(find.byType(AppShell), findsOneWidget);
    });

    testWidgets('continues as guest', (tester) async {
      final db = AppDatabase.forTesting();
      addTearDown(db.close);
      final state = _createTestState(db);
      await tester.pumpWidget(WattWiseApp(state: state));

      await tester.ensureVisible(find.text('Continue as guest'));
      await tester.tap(find.text('Continue as guest'));
      await tester.pumpAndSettle();

      expect(state.currentUser, isA<Guest>());
      expect(find.byType(AppShell), findsOneWidget);
    });

    testWidgets('HeroImage hides when keyboard opens or screen height < 640',
        (tester) async {
      final db = AppDatabase.forTesting();
      addTearDown(db.close);
      final state = _createTestState(db);
      tester.view.physicalSize = const Size(400, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(WattWiseApp(state: state));
      expect(
        find.descendant(
          of: find.byType(HeroImage),
          matching: find.byType(Image),
        ),
        findsOneWidget,
      );

      // Simulate open soft keyboard.
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pump();
      expect(
        find.descendant(
          of: find.byType(HeroImage),
          matching: find.byType(Image),
        ),
        findsNothing,
      );

      // Close keyboard and verify short viewport (< 640) also hides hero.
      tester.view.viewInsets = FakeViewPadding.zero;
      tester.view.physicalSize = const Size(400, 600);
      await tester.pump();
      expect(
        find.descendant(
          of: find.byType(HeroImage),
          matching: find.byType(Image),
        ),
        findsNothing,
      );
    });
  });
}
