import 'package:material_ui/material_ui.dart';

import '../theme.dart';

class AppCard extends StatelessWidget {
  final Widget child;
  final bool highlight;
  final EdgeInsetsGeometry? padding;

  const AppCard({
    super.key,
    required this.child,
    this.highlight = false,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final wattColors = Theme.of(context).extension<WattColors>()!;

    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(wattSpaceLg),
      decoration: BoxDecoration(
        color: highlight ? null : colors.surface,
        gradient: highlight
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  colors.primaryContainer,
                  wattColors.heroGradientEnd,
                ],
              )
            : null,
        borderRadius: BorderRadius.circular(wattRadiusLg),
        border: highlight
            ? null
            : Border.all(color: colors.outlineVariant),
        boxShadow: highlight ? null : wattColors.cardShadow,
      ),
      child: child,
    );
  }
}
