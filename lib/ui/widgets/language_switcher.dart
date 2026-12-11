import 'package:material_ui/material_ui.dart';

import '../../l10n/app_language.dart';
import '../../l10n/app_strings.dart';
import '../theme.dart';
import 'pill_tabs.dart';

class LanguageSwitcher extends StatelessWidget {
  final AppLanguage current;
  final AppStrings? strings;
  final ValueChanged<AppLanguage> onChanged;
  final bool _segmented;

  const LanguageSwitcher.segmented({
    super.key,
    required this.current,
    required this.onChanged,
  })  : strings = null,
        _segmented = true;

  const LanguageSwitcher.menu({
    super.key,
    required this.current,
    required AppStrings this.strings,
    required this.onChanged,
  }) : _segmented = false;

  @override
  Widget build(BuildContext context) {
    if (_segmented) {
      return PillTabs<AppLanguage>(
        values: AppLanguage.values,
        selected: current,
        labelBuilder: (lang) => lang.nativeName,
        onChanged: onChanged,
      );
    }

    final colors = Theme.of(context).colorScheme;
    final labelStyle = Theme.of(context).textTheme.labelLarge!;
    final tooltip = strings!.tooltipLanguage;

    return Semantics(
      button: true,
      label: tooltip,
      child: PopupMenuButton<AppLanguage>(
        tooltip: tooltip,
        initialValue: current,
        onSelected: onChanged,
        itemBuilder: (_) => [
          for (final lang in AppLanguage.values)
            PopupMenuItem<AppLanguage>(
              value: lang,
              child: Text(lang.nativeName),
            ),
        ],
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: wattMinTouchTarget,
            minHeight: wattMinTouchTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: wattSpaceSm),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.translate_rounded,
                  size: 20,
                  color: colors.onSurface,
                ),
                const SizedBox(width: wattSpaceXs),
                Text(
                  current.name.toUpperCase(),
                  style: labelStyle,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
