import 'package:material_ui/material_ui.dart';

import '../../l10n/app_strings.dart';
import '../theme.dart';

class WasteBadge extends StatelessWidget {
  final AppStrings strings;

  const WasteBadge({
    super.key,
    required this.strings,
  });

  @override
  Widget build(BuildContext context) {
    final wattColors = Theme.of(context).extension<WattColors>()!;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: wattSpaceMd,
        vertical: wattSpaceXs,
      ),
      decoration: BoxDecoration(
        color: wattColors.warningContainer,
        borderRadius: BorderRadius.circular(wattRadiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.warning_amber_rounded,
            size: 16,
            color: wattColors.warning,
          ),
          const SizedBox(width: wattSpaceXs),
          Text(
            strings.badgeWasteful,
            style: textTheme.labelLarge!.copyWith(color: wattColors.warning),
          ),
        ],
      ),
    );
  }
}
