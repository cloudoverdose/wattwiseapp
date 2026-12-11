import 'package:material_ui/material_ui.dart';

import '../theme.dart';

class StatTile extends StatelessWidget {
  final String value;
  final String label;

  const StatTile({
    super.key,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(wattSpaceLg),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(wattRadiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: textTheme.headlineMedium),
          const SizedBox(height: wattSpaceXs),
          Text(label, style: textTheme.bodySmall),
        ],
      ),
    );
  }
}
