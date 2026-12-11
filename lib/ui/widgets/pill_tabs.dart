import 'package:material_ui/material_ui.dart';

import '../theme.dart';

class PillTabs<T> extends StatelessWidget {
  final List<T> values;
  final T selected;
  final String Function(T value) labelBuilder;
  final ValueChanged<T> onChanged;

  const PillTabs({
    super.key,
    required this.values,
    required this.selected,
    required this.labelBuilder,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final labelStyle = Theme.of(context).textTheme.labelLarge!;

    return Container(
      padding: const EdgeInsets.all(wattSpaceXs),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(wattRadiusPill),
      ),
      child: Row(
        children: [
          for (final value in values)
            Expanded(
              child: _buildTab(
                context,
                value: value,
                isSelected: value == selected,
                colors: colors,
                labelStyle: labelStyle,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTab(
    BuildContext context, {
    required T value,
    required bool isSelected,
    required ColorScheme colors,
    required TextStyle labelStyle,
  }) {
    final label = labelBuilder(value);
    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: Material(
        color: isSelected ? colors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(wattRadiusPill),
        child: InkWell(
          borderRadius: BorderRadius.circular(wattRadiusPill),
          onTap: () => onChanged(value),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: wattMinTouchTarget),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: wattSpaceMd,
                vertical: wattSpaceSm,
              ),
              child: Center(
                child: AnimatedDefaultTextStyle(
                  duration: wattTabDuration,
                  curve: Curves.easeOut,
                  style: labelStyle.copyWith(
                    color: isSelected ? colors.onPrimary : colors.onSurface,
                  ),
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
