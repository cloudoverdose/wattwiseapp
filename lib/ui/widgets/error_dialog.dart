import 'package:material_ui/material_ui.dart';

import '../../exceptions/error_code.dart';
import '../../l10n/app_strings.dart';
import '../theme.dart';

class ErrorDialog extends StatelessWidget {
  final AppStrings strings;
  final ErrorCode code;

  const ErrorDialog({
    super.key,
    required this.strings,
    required this.code,
  });

  static Future<void> show(
    BuildContext context, {
    required AppStrings strings,
    required ErrorCode code,
  }) =>
      showDialog<void>(
        context: context,
        builder: (_) => ErrorDialog(strings: strings, code: code),
      );

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return AlertDialog(
      icon: Icon(
        Icons.error_outline_rounded,
        color: colors.error,
        size: 32,
      ),
      title: Text(
        strings.dialogErrorTitle,
        style: textTheme.titleMedium,
      ),
      content: Text(
        strings.errorMessage(code),
        style: textTheme.bodyLarge,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          style: TextButton.styleFrom(
            minimumSize: const Size(wattMinTouchTarget, wattMinTouchTarget),
            textStyle: textTheme.labelLarge,
          ),
          child: Text(strings.buttonOk),
        ),
      ],
    );
  }
}
