import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import 'theme.dart';

class AppShell extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final AppStrings strings;
  final Widget body;

  const AppShell({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.strings,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= wattWideBreakpoint;
        final constrainedBody = SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: wattMaxContentWidth),
              child: body,
            ),
          ),
        );

        if (isWide) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: selectedIndex,
                  onDestinationSelected: onDestinationSelected,
                  labelType: NavigationRailLabelType.all,
                  destinations: [
                    NavigationRailDestination(
                      icon: const Icon(Icons.space_dashboard_rounded),
                      label: Text(strings.navDashboard),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.devices_other_rounded),
                      label: Text(strings.navDevices),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.fact_check_rounded),
                      label: Text(strings.navAudit),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.trending_down_rounded),
                      label: Text(strings.navWhatIf),
                    ),
                  ],
                ),
                VerticalDivider(
                  width: 1,
                  thickness: 1,
                  color: colors.outlineVariant,
                ),
                Expanded(child: constrainedBody),
              ],
            ),
          );
        }

        return Scaffold(
          body: constrainedBody,
          bottomNavigationBar: NavigationBar(
            selectedIndex: selectedIndex,
            onDestinationSelected: onDestinationSelected,
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.space_dashboard_rounded),
                label: strings.navDashboard,
              ),
              NavigationDestination(
                icon: const Icon(Icons.devices_other_rounded),
                label: strings.navDevices,
              ),
              NavigationDestination(
                icon: const Icon(Icons.fact_check_rounded),
                label: strings.navAudit,
              ),
              NavigationDestination(
                icon: const Icon(Icons.trending_down_rounded),
                label: strings.navWhatIf,
              ),
            ],
          ),
        );
      },
    );
  }
}
