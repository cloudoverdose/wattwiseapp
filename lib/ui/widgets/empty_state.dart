import 'package:material_ui/material_ui.dart';

import '../theme.dart';

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final Widget? primaryAction;
  final Widget? secondaryAction;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.primaryAction,
    this.secondaryAction,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: wattSpaceXl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(wattSpaceLg),
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 48,
              color: colors.primary,
            ),
          ),
          const SizedBox(height: wattSpaceLg),
          Text(
            title,
            style: textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: wattSpaceSm),
          Text(
            body,
            style: textTheme.bodyLarge!.copyWith(color: colors.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
          if (primaryAction != null || secondaryAction != null) ...[
            const SizedBox(height: wattSpaceXl),
            Wrap(
              spacing: wattSpaceMd,
              runSpacing: wattSpaceSm,
              alignment: WrapAlignment.center,
              children: [
                ?primaryAction,
                ?secondaryAction,
              ],
            ),
          ],
        ],
      ),
    );
  }
}
