import 'package:material_ui/material_ui.dart';

import '../../app/app_state.dart';
import '../../exceptions/app_exception.dart';
import '../../l10n/app_strings.dart';
import '../../models/device.dart';
import '../theme.dart';
import '../widgets/app_card.dart';
import '../widgets/device_form_sheet.dart';
import '../widgets/device_icon.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_dialog.dart';
import '../widgets/primary_button.dart';

class ManageDevicesScreen extends StatefulWidget {
  final AppState state;

  const ManageDevicesScreen({
    super.key,
    required this.state,
  });

  @override
  State<ManageDevicesScreen> createState() => _ManageDevicesScreenState();
}

class _ManageDevicesScreenState extends State<ManageDevicesScreen> {
  static const Duration _snackDuration = Duration(seconds: 3);

  String _formatMeasure(AppStrings strings, double value) =>
      strings.formatNumber(value, decimals: value % 1 == 0 ? 0 : 1);

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: _snackDuration,
        ),
      );
  }

  Future<void> _openForm({Device? initialDevice}) async {
    final strings = widget.state.strings;
    final saved = await DeviceFormSheet.show(
      context,
      strings: strings,
      initialDevice: initialDevice,
      onSave: ({
        required type,
        required name,
        required watt,
        required hoursPerDay,
        required daysPerMonth,
      }) async {
        if (initialDevice?.id != null) {
          await widget.state.updateDevice(
            id: initialDevice!.id!,
            type: type,
            name: name,
            watt: watt,
            hoursPerDay: hoursPerDay,
            daysPerMonth: daysPerMonth,
          );
        } else {
          await widget.state.addDevice(
            type: type,
            name: name,
            watt: watt,
            hoursPerDay: hoursPerDay,
            daysPerMonth: daysPerMonth,
          );
        }
      },
    );

    if (saved == true && mounted) {
      _showSnack(widget.state.strings.deviceSaved);
    }
  }

  Future<void> _confirmDelete(Device device) async {
    final strings = widget.state.strings;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.confirmDeleteTitle, style: textTheme.titleMedium),
        content: Text(
          strings.confirmDeleteBody(device.name),
          style: textTheme.bodyLarge,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            style: TextButton.styleFrom(
              minimumSize: const Size(wattMinTouchTarget, wattMinTouchTarget),
            ),
            child: Text(strings.buttonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: colors.error,
              minimumSize: const Size(wattMinTouchTarget, wattMinTouchTarget),
            ),
            child: Text(strings.buttonDelete),
          ),
        ],
      ),
    );

    if (confirmed != true || device.id == null) return;
    try {
      await widget.state.deleteDevice(device.id!);
      if (mounted) {
        _showSnack(widget.state.strings.deviceDeleted);
      }
    } on AppException catch (e) {
      if (mounted) {
        await ErrorDialog.show(
          context,
          strings: widget.state.strings,
          code: e.code,
        );
      }
    }
  }

  Future<void> _loadSample() async {
    final strings = widget.state.strings;
    final textTheme = Theme.of(context).textTheme;

    if (widget.state.devices.isNotEmpty) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(strings.confirmSampleTitle, style: textTheme.titleMedium),
          content: Text(strings.confirmSampleBody, style: textTheme.bodyLarge),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              style: TextButton.styleFrom(
                minimumSize: const Size(wattMinTouchTarget, wattMinTouchTarget),
              ),
              child: Text(strings.buttonCancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: TextButton.styleFrom(
                minimumSize: const Size(wattMinTouchTarget, wattMinTouchTarget),
              ),
              child: Text(strings.buttonLoadSample),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }

    try {
      await widget.state.loadSampleDevices();
      if (mounted) {
        _showSnack(widget.state.strings.sampleLoaded);
      }
    } on AppException catch (e) {
      if (mounted) {
        await ErrorDialog.show(
          context,
          strings: widget.state.strings,
          code: e.code,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final strings = state.strings;
    final devices = state.devices;
    final textTheme = Theme.of(context).textTheme;
    final padding = wattPagePadding(MediaQuery.sizeOf(context).width);

    return SizedBox.expand(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                padding,
                padding,
                padding,
                devices.isEmpty ? padding : wattBottomButtonClearance,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      spacing: wattSpaceMd,
                      runSpacing: wattSpaceSm,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          strings.titleManageDevices,
                          style: textTheme.headlineMedium,
                        ),
                        if (devices.isNotEmpty)
                          PrimaryButton.outlined(
                            label: strings.buttonLoadSample,
                            expand: false,
                            onPressed: _loadSample,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: wattSpaceLg),
                  if (devices.isEmpty)
                    EmptyState(
                      icon: Icons.devices_other_rounded,
                      title: strings.emptyDevicesTitle,
                      body: strings.emptyDevicesBody,
                      primaryAction: PrimaryButton.filled(
                        label: strings.buttonAddDevice,
                        icon: Icons.add_rounded,
                        expand: false,
                        onPressed: () => _openForm(),
                      ),
                      secondaryAction: PrimaryButton.outlined(
                        label: strings.buttonLoadSample,
                        expand: false,
                        onPressed: _loadSample,
                      ),
                    )
                  else
                    for (var i = 0; i < devices.length; i++) ...[
                      if (i > 0) const SizedBox(height: wattSpaceMd),
                      _buildDeviceCard(devices[i], strings, textTheme),
                    ],
                ],
              ),
            ),
          ),
          if (devices.isNotEmpty)
            Positioned(
              right: padding,
              bottom: wattSpaceLg,
              child: PrimaryButton.filled(
                label: strings.buttonAddDevice,
                icon: Icons.add_rounded,
                expand: false,
                onPressed: () => _openForm(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDeviceCard(
    Device device,
    AppStrings strings,
    TextTheme textTheme,
  ) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DeviceIcon(type: device.type),
              const SizedBox(width: wattSpaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      device.name,
                      style: textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: wattSpaceXs),
                    Text(
                      strings.deviceSummary(
                        _formatMeasure(strings, device.watt),
                        _formatMeasure(strings, device.hoursPerDay),
                        device.daysPerMonth.toString(),
                      ),
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: wattSpaceMd),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${strings.formatNumber(device.monthlyKwh())} ${strings.unitKwh}',
                    style: textTheme.titleMedium,
                  ),
                  Text(strings.perMonth, style: textTheme.bodySmall),
                ],
              ),
            ],
          ),
          const SizedBox(height: wattSpaceXs),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                constraints: const BoxConstraints(
                  minWidth: wattMinTouchTarget,
                  minHeight: wattMinTouchTarget,
                ),
                tooltip: strings.tooltipEdit,
                onPressed: () => _openForm(initialDevice: device),
                icon: const Icon(Icons.edit_rounded),
              ),
              const SizedBox(width: wattSpaceXs),
              IconButton(
                constraints: const BoxConstraints(
                  minWidth: wattMinTouchTarget,
                  minHeight: wattMinTouchTarget,
                ),
                tooltip: strings.tooltipDelete,
                onPressed: () => _confirmDelete(device),
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
