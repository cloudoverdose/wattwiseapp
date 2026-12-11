import 'package:material_ui/material_ui.dart';

import '../../l10n/app_strings.dart';
import '../theme.dart';

class ShareBar extends StatelessWidget {
  final String deviceName;
  final double share;
  final bool isWasteful;
  final AppStrings strings;

  const ShareBar({
    super.key,
    required this.deviceName,
    required this.share,
    required this.isWasteful,
    required this.strings,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final wattColors = Theme.of(context).extension<WattColors>()!;
    final textTheme = Theme.of(context).textTheme;

    final clamped = share.clamp(0.0, 1.0);
    final pct = (clamped * 100).round();
    final baseLabel = '$deviceName, ${strings.sharePercent(pct)}';
    final semanticLabel =
        isWasteful ? '$baseLabel, ${strings.badgeWasteful}' : baseLabel;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : wattBarDuration;

    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Row(
          children: [
            Expanded(
              child: Container(
                height: wattSpaceSm,
                decoration: BoxDecoration(
                  color: wattColors.barTrack,
                  borderRadius: BorderRadius.circular(wattRadiusPill),
                ),
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: clamped),
                  duration: duration,
                  curve: Curves.easeOut,
                  builder: (context, value, _) => Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: value,
                      child: Container(
                        decoration: BoxDecoration(
                          color:
                              isWasteful ? wattColors.warningBar : colors.primary,
                          borderRadius: BorderRadius.circular(wattRadiusPill),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: wattSpaceMd),
            Text(
              '$pct%',
              style: textTheme.labelLarge,
            ),
          ],
        ),
      ),
    );
  }
}
