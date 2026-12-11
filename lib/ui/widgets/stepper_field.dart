import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'app_card.dart';

class StepperField extends StatelessWidget {
  final String label;
  final String displayValue;
  final String currentLabel;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;

  const StepperField({
    super.key,
    required this.label,
    required this.displayValue,
    required this.currentLabel,
    required this.onDecrement,
    required this.onIncrement,
  });

  Widget _buildStepperButton({
    required IconData icon,
    required String semanticLabel,
    required VoidCallback? onPressed,
    required ColorScheme colors,
  }) {
    final enabled = onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel,
      child: IconButton.outlined(
        constraints: const BoxConstraints(
          minWidth: wattMinTouchTarget,
          minHeight: wattMinTouchTarget,
        ),
        onPressed: onPressed,
        style: IconButton.styleFrom(
          foregroundColor: colors.primary,
          disabledForegroundColor: colors.outlineVariant,
          side: BorderSide(
            color: enabled ? colors.outline : colors.outlineVariant,
          ),
        ),
        icon: Icon(icon),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: textTheme.titleMedium),
          const SizedBox(height: wattSpaceMd),
          Row(
            children: [
              _buildStepperButton(
                icon: Icons.remove_rounded,
                semanticLabel: '$label -',
                onPressed: onDecrement,
                colors: colors,
              ),
              Expanded(
                child: Text(
                  displayValue,
                  style: textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
              ),
              _buildStepperButton(
                icon: Icons.add_rounded,
                semanticLabel: '$label +',
                onPressed: onIncrement,
                colors: colors,
              ),
            ],
          ),
          const SizedBox(height: wattSpaceSm),
          Text(
            currentLabel,
            style: textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
