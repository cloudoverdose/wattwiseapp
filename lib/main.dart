import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'app/app_state.dart';
import 'ui/app_shell.dart';
import 'ui/theme.dart';
import 'ui/widgets/app_card.dart';
import 'ui/widgets/language_switcher.dart';
import 'ui/widgets/section_header.dart';
import 'ui/widgets/theme_toggle.dart';

void main() {
  if (!kIsWeb &&
      (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  runApp(WattWiseApp());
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
        final titles = [
          strings.navDashboard,
          strings.titleManageDevices,
          strings.titleAuditResults,
          strings.titleWhatIf,
        ];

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
          home: AppShell(
            selectedIndex: _tabIndex,
            onDestinationSelected: (index) =>
                setState(() => _tabIndex = index),
            strings: strings,
            body: Builder(
              builder: (innerContext) {
                final padding =
                    wattPagePadding(MediaQuery.sizeOf(innerContext).width);
                return SingleChildScrollView(
                  padding: EdgeInsets.all(padding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              titles[_tabIndex],
                              style: Theme.of(innerContext)
                                  .textTheme
                                  .headlineMedium,
                            ),
                          ),
                          LanguageSwitcher.menu(
                            current: _state.language,
                            strings: strings,
                            onChanged: _state.setLanguage,
                          ),
                          ThemeToggle(
                            strings: strings,
                            onToggle: _state.toggleTheme,
                          ),
                        ],
                      ),
                      const SizedBox(height: wattSpaceLg),
                      AppCard(
                        highlight: true,
                        child: SectionHeader(title: strings.appName),
                      ),
                      const SizedBox(height: wattSpaceLg),
                      LanguageSwitcher.segmented(
                        current: _state.language,
                        onChanged: _state.setLanguage,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
