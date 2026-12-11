import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'app/app_state.dart';
import 'ui/app_shell.dart';
import 'ui/screens/audit_results_screen.dart';
import 'ui/screens/dashboard_screen.dart';
import 'ui/screens/login_register_screen.dart';
import 'ui/screens/manage_devices_screen.dart';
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

  const WattWiseApp({super.key, this.state});

  @override
  State<WattWiseApp> createState() => _WattWiseAppState();
}

class _WattWiseAppState extends State<WattWiseApp> {
  late final AppState _state = widget.state ?? AppState();
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _state,
      builder: (context, _) {
        final strings = _state.strings;
        final user = _state.currentUser;

        return MaterialApp(
          title: strings.appName,
          theme: wattLightTheme,
          darkTheme: wattDarkTheme,
          themeMode: _state.themeMode,
          locale: _state.locale,
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          supportedLocales: const [
            Locale('en'),
            Locale('id'),
          ],
          home: user == null
              ? LoginRegisterScreen(state: _state)
              : AppShell(
                  selectedIndex: _tabIndex,
                  onDestinationSelected: (index) =>
                      setState(() => _tabIndex = index),
                  strings: strings,
                  body: switch (_tabIndex) {
                    0 => DashboardScreen(
                        state: _state,
                        onSignedOut: () => setState(() => _tabIndex = 0),
                      ),
                    1 => ManageDevicesScreen(state: _state),
                    2 => AuditResultsScreen(state: _state),
                    _ => WhatIfScreen(state: _state),
                  },
                ),
        );
      },
    );
  }
}
