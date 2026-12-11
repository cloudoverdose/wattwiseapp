import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'app/app_container.dart';
import 'app/app_state.dart';
import 'data/app_database.dart';
import 'l10n/app_language.dart';
import 'l10n/app_strings.dart';
import 'ui/app_shell.dart';
import 'ui/screens/audit_results_screen.dart';
import 'ui/screens/dashboard_screen.dart';
import 'ui/screens/login_register_screen.dart';
import 'ui/screens/manage_devices_screen.dart';
import 'ui/screens/splash_screen.dart';
import 'ui/screens/what_if_screen.dart';
import 'ui/theme.dart';

void main() {
  if (!kIsWeb &&
      (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  runApp(const WattWiseApp());
}

class WattWiseApp extends StatefulWidget {
  final AppState? state;
  final Future<AppState> Function()? initializeApp;

  const WattWiseApp({
    super.key,
    this.state,
    this.initializeApp,
  });

  @override
  State<WattWiseApp> createState() => _WattWiseAppState();
}

class _WattWiseAppState extends State<WattWiseApp> {
  AppState? _state;
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    _state = widget.state;
    if (_state == null) {
      _prepareApp();
    }
  }

  Future<void> _prepareApp() async {
    final prepare = widget.initializeApp ?? _defaultInitialize;
    final readyState = await prepare();
    if (!mounted) return;
    setState(() {
      _state = readyState;
    });
  }

  static Future<AppState> _defaultInitialize() async {
    final database = AppDatabase();
    await database.database;
    return AppState(
      authService: AppContainer.createAuthService(database),
      database: database,
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeState = _state;
    if (activeState == null) {
      final strings = AppStrings.of(AppLanguage.en);
      return _buildMaterialApp(
        strings: strings,
        themeMode: ThemeMode.system,
        locale: Locale(AppLanguage.en.name),
        home: SplashScreen(strings: strings),
      );
    }

    return ListenableBuilder(
      listenable: activeState,
      builder: (context, _) {
        final strings = activeState.strings;
        final user = activeState.currentUser;

        return _buildMaterialApp(
          strings: strings,
          themeMode: activeState.themeMode,
          locale: activeState.locale,
          home: user == null
              ? LoginRegisterScreen(state: activeState)
              : AppShell(
                  selectedIndex: _tabIndex,
                  onDestinationSelected: (index) =>
                      setState(() => _tabIndex = index),
                  strings: strings,
                  body: switch (_tabIndex) {
                    0 => DashboardScreen(
                        state: activeState,
                        onSignedOut: () => setState(() => _tabIndex = 0),
                      ),
                    1 => ManageDevicesScreen(state: activeState),
                    2 => AuditResultsScreen(state: activeState),
                    _ => WhatIfScreen(state: activeState),
                  },
                ),
        );
      },
    );
  }

  Widget _buildMaterialApp({
    required AppStrings strings,
    required ThemeMode themeMode,
    required Locale locale,
    required Widget home,
  }) {
    return MaterialApp(
      title: strings.appName,
      theme: wattLightTheme,
      darkTheme: wattDarkTheme,
      themeMode: themeMode,
      locale: locale,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [
        Locale('en'),
        Locale('id'),
      ],
      home: home,
    );
  }
}
