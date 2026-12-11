import 'package:material_ui/material_ui.dart';

import '../theme.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ExcludeSemantics(
      child: Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          color: colors.primary,
          borderRadius: BorderRadius.circular(wattRadiusLg),
        ),
        child: Icon(
          Icons.bolt_rounded,
          color: colors.onPrimary,
          size: 40,
        ),
      ),
    );
  }
}
