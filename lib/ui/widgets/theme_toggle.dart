import 'package:material_ui/material_ui.dart';

import '../../l10n/app_strings.dart';
import '../theme.dart';

class ThemeToggle extends StatelessWidget {
  final AppStrings strings;
  final ValueChanged<Brightness> onToggle;

  const ThemeToggle({
    super.key,
    required this.strings,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return IconButton(
      constraints: const BoxConstraints(
        minWidth: wattMinTouchTarget,
        minHeight: wattMinTouchTarget,
      ),
      tooltip: isDark ? strings.tooltipToLight : strings.tooltipToDark,
      onPressed: () => onToggle(brightness),
      icon: Icon(
        isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
      ),
    );
  }
}
