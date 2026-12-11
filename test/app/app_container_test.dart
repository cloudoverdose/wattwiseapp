import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:wattwise/app/app_container.dart';
import 'package:wattwise/app/app_state.dart';
import 'package:wattwise/core/defaults.dart';
import 'package:wattwise/data/app_database.dart';
import 'package:wattwise/exceptions/error_code.dart';
import 'package:wattwise/exceptions/invalid_data_error.dart';
import 'package:wattwise/l10n/app_language.dart';
import 'package:wattwise/l10n/app_strings.dart';
import 'package:wattwise/models/cost_method.dart';
import 'package:wattwise/models/guest.dart';
import 'package:wattwise/repositories/in_memory_user_repository.dart';
import 'package:wattwise/services/auth_service.dart';
import 'package:wattwise/services/sha256_password_hasher.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('AppContainer', () {
    test('reconfigure changes tariff and cost method without changing code',
        () async {
      final en = AppStrings.of(AppLanguage.en);
      final container = AppContainer.forUser(const Guest());
      await container.deviceService.loadSample(en);

      var report = await container.auditService.buildReport();
      expect(report.totalKwh, closeTo(312.0, 0.001));
      expect(report.totalCost, closeTo(450746, 1));
      expect(report.costMethod, CostMethod.flat);

      // Change tariff.
      container.reconfigure(1352.0, CostMethod.flat);
      report = await container.auditService.buildReport();
      expect(report.totalCost, closeTo(312.0 * 1352.0, 1));

      // Switch to progressive blocks with default tariff.
      container.reconfigure(defaultTariffPerKwh, CostMethod.progressive);
      report = await container.auditService.buildReport();
      expect(report.costMethod, CostMethod.progressive);
      expect(report.totalCost, closeTo(491198, 1));
    });

    test('Guest has null AuditRepository while Member persists to SQLite',
        () async {
      final en = AppStrings.of(AppLanguage.en);
      final guestContainer = AppContainer.forUser(const Guest());
      await guestContainer.deviceService.loadSample(en);
      final guestReport = await guestContainer.auditService.buildReport();
      await guestContainer.auditService.saveReport(guestReport);
      expect(await guestContainer.auditService.lastSnapshot(), isNull);

      final db = AppDatabase.forTesting();
      addTearDown(db.close);
      final auth = AppContainer.createAuthService(db);
      final member = await auth.register(
        name: 'Febby',
        email: 'febby@example.com',
        password: 'password',
      );
      final memberContainer = AppContainer.forUser(member, database: db);
      await memberContainer.deviceService.loadSample(en);
      final memberReport = await memberContainer.auditService.buildReport();
      await memberContainer.auditService.saveReport(memberReport);

      final snapshot = await memberContainer.auditService.lastSnapshot();
      expect(snapshot, isNotNull);
      expect(snapshot!.totalKwh, closeTo(312.0, 0.001));
    });
  });

  group('AppState', () {
    test('switches language and theme and keeps them across signOut', () async {
      final auth = AuthService(
        InMemoryUserRepository(),
        Sha256PasswordHasher(),
      );
      final state = AppState(authService: auth);

      expect(state.language, AppLanguage.en);
      expect(state.themeMode, ThemeMode.system);

      state.setLanguage(AppLanguage.id);
      expect(state.language, AppLanguage.id);
      expect(state.strings.navDevices, 'Perangkat');

      state.toggleTheme(Brightness.light);
      expect(state.themeMode, ThemeMode.dark);
      state.toggleTheme(Brightness.dark);
      expect(state.themeMode, ThemeMode.light);

      await state.continueAsGuest();
      expect(state.currentUser, isA<Guest>());

      await expectLater(
        () => state.setTariff(0),
        throwsA(
          isA<InvalidDataError>()
              .having((e) => e.code, 'code', ErrorCode.invalidTariff),
        ),
      );
      expect(state.tariff, closeTo(defaultTariffPerKwh, 0.001));

      await state.setTariff(1500.0);
      await state.setCostMethod(CostMethod.progressive);
      expect(state.tariff, closeTo(1500.0, 0.001));
      expect(state.costMethod, CostMethod.progressive);

      state.signOut();
      expect(state.currentUser, isNull);
      expect(state.language, AppLanguage.id);
      expect(state.themeMode, ThemeMode.light);
      expect(state.costMethod, CostMethod.flat);
      expect(state.tariff, closeTo(defaultTariffPerKwh, 0.001));
    });
  });
}
