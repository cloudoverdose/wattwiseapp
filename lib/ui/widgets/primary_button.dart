import 'package:material_ui/material_ui.dart';

import '../theme.dart';

enum _PrimaryButtonKind {
  filled,
  outlined,
  text,
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool expand;
  final _PrimaryButtonKind _kind;

  const PrimaryButton.filled({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = true,
  }) : _kind = _PrimaryButtonKind.filled;

  const PrimaryButton.outlined({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = true,
  }) : _kind = _PrimaryButtonKind.outlined;

  const PrimaryButton.text({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = false,
  }) : _kind = _PrimaryButtonKind.text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textStyle = Theme.of(context).textTheme.labelLarge;
    final effectiveCallback = isLoading ? null : onPressed;

    final content = _buildContent(
      _kind == _PrimaryButtonKind.filled ? colors.onPrimary : colors.primary,
    );

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(wattRadiusMd),
    );
    final minSize = Size(
      expand ? double.infinity : wattMinTouchTarget,
      _kind == _PrimaryButtonKind.text ? wattMinTouchTarget : wattButtonHeight,
    );

    switch (_kind) {
      case _PrimaryButtonKind.filled:
        return FilledButton(
          onPressed: effectiveCallback,
          style: FilledButton.styleFrom(
            backgroundColor: colors.primary,
            foregroundColor: colors.onPrimary,
            minimumSize: minSize,
            shape: shape,
            textStyle: textStyle,
          ),
          child: content,
        );
      case _PrimaryButtonKind.outlined:
        return OutlinedButton(
          onPressed: effectiveCallback,
          style: OutlinedButton.styleFrom(
            foregroundColor: colors.primary,
            side: BorderSide(color: colors.outline),
            minimumSize: minSize,
            shape: shape,
            textStyle: textStyle,
          ),
          child: content,
        );
      case _PrimaryButtonKind.text:
        return TextButton(
          onPressed: effectiveCallback,
          style: TextButton.styleFrom(
            foregroundColor: colors.primary,
            minimumSize: minSize,
            shape: shape,
            textStyle: textStyle,
          ),
          child: content,
        );
    }
  }

  Widget _buildContent(Color indicatorColor) {
    if (isLoading) {
      return SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: indicatorColor,
        ),
      );
    }
    if (icon == null) {
      return Text(label, textAlign: TextAlign.center);
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: wattSpaceSm),
        Flexible(child: Text(label, textAlign: TextAlign.center)),
      ],
    );
  }
}
