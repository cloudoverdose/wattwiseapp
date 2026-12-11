import 'package:material_ui/material_ui.dart';

import '../../app/app_state.dart';
import '../../core/defaults.dart';
import '../../exceptions/app_exception.dart';
import '../../l10n/app_strings.dart';
import '../../models/audit_report.dart';
import '../../models/device.dart';
import '../../services/scenario.dart';
import '../../services/what_if_result.dart';
import '../theme.dart';
import '../widgets/app_card.dart';
import '../widgets/device_form_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_dialog.dart';
import '../widgets/primary_button.dart';
import '../widgets/stepper_field.dart';

class WhatIfScreen extends StatefulWidget {
  final AppState state;

  const WhatIfScreen({
    super.key,
    required this.state,
  });

  @override
  State<WhatIfScreen> createState() => _WhatIfScreenState();
}

class _WhatIfScreenState extends State<WhatIfScreen> {
  static const Duration _snackDuration = Duration(seconds: 3);
  static const double _unchangedEpsilon = 0.0001;

  int? _selectedDeviceId;
  double _hours = minHoursPerDay;
  int _days = minDaysPerMonth;
  double? _baseHours;
  int? _baseDays;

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

  Device _pickDefaultDevice(List<Device> devices, AuditReport? report) {
    final mostWasteful = report?.mostWasteful?.device;
    if (mostWasteful != null && devices.any((d) => d.id == mostWasteful.id)) {
      return devices.firstWhere((d) => d.id == mostWasteful.id);
    }
    if (report != null && report.usages.isNotEmpty) {
      var top = report.usages.first;
      for (final usage in report.usages) {
        if (usage.kwh > top.kwh) top = usage;
      }
      final match = devices.where((d) => d.id == top.device.id);
      if (match.isNotEmpty) return match.first;
    }
    return devices.first;
  }

  Device _syncSelection(List<Device> devices, AuditReport? report) {
    final existing = devices.where((d) => d.id == _selectedDeviceId);
    if (existing.isEmpty) {
      final picked = _pickDefaultDevice(devices, report);
      _selectedDeviceId = picked.id;
      _hours = picked.hoursPerDay;
      _days = picked.daysPerMonth;
      _baseHours = picked.hoursPerDay;
      _baseDays = picked.daysPerMonth;
      return picked;
    }

    final selected = existing.first;
    if (_baseHours != selected.hoursPerDay || _baseDays != selected.daysPerMonth) {
      _hours = selected.hoursPerDay;
      _days = selected.daysPerMonth;
      _baseHours = selected.hoursPerDay;
      _baseDays = selected.daysPerMonth;
    }
    return selected;
  }

  String _formatMeasure(AppStrings strings, double value) =>
      strings.formatNumber(value, decimals: value % 1 == 0 ? 0 : 1);

  Future<void> _openAddDevice() async {
    final saved = await DeviceFormSheet.show(
      context,
      strings: widget.state.strings,
      onSave: ({
        required type,
        required name,
        required watt,
        required hoursPerDay,
        required daysPerMonth,
      }) =>
          widget.state.addDevice(
        type: type,
        name: name,
        watt: watt,
        hoursPerDay: hoursPerDay,
        daysPerMonth: daysPerMonth,
      ),
    );
    if (saved == true && mounted) {
      _showSnack(widget.state.strings.deviceSaved);
    }
  }

  Future<void> _loadSample() async {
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

    if (devices.isEmpty) {
      return SingleChildScrollView(
        padding: EdgeInsets.all(padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(strings.titleWhatIf, style: textTheme.headlineMedium),
            const SizedBox(height: wattSpaceLg),
            EmptyState(
              icon: Icons.trending_down_rounded,
              title: strings.emptyDevicesTitle,
              body: strings.emptyDevicesBody,
              primaryAction: PrimaryButton.filled(
                label: strings.buttonAddDevice,
                icon: Icons.add_rounded,
                expand: false,
                onPressed: _openAddDevice,
              ),
              secondaryAction: PrimaryButton.outlined(
                label: strings.buttonLoadSample,
                expand: false,
                onPressed: _loadSample,
              ),
            ),
          ],
        ),
      );
    }

    final selected = _syncSelection(devices, state.lastReport);
    final result = state.simulate(
      Scenario(
        deviceId: selected.id!,
        newHoursPerDay: _hours,
        newDaysPerMonth: _days,
      ),
    )!;

    return SingleChildScrollView(
      padding: EdgeInsets.all(padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(strings.titleWhatIf, style: textTheme.headlineMedium),
          const SizedBox(height: wattSpaceLg),
          DropdownButtonFormField<int>(
            key: ValueKey('whatif_device_${selected.id}'),
            initialValue: selected.id,
            isExpanded: true,
            decoration: InputDecoration(labelText: strings.chooseDevice),
            items: [
              for (final device in devices)
                DropdownMenuItem<int>(
                  value: device.id,
                  child: Text(
                    device.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (id) {
              if (id == null) return;
              final next = devices.firstWhere((d) => d.id == id);
              setState(() {
                _selectedDeviceId = id;
                _hours = next.hoursPerDay;
                _days = next.daysPerMonth;
                _baseHours = next.hoursPerDay;
                _baseDays = next.daysPerMonth;
              });
            },
          ),
          const SizedBox(height: wattSpaceMd),
          StepperField(
            key: const ValueKey('whatif_hours_stepper'),
            label: strings.fieldHours,
            displayValue: _formatMeasure(strings, _hours),
            currentLabel: strings.currentValue(
              _formatMeasure(strings, selected.hoursPerDay),
            ),
            onDecrement: _hours > minHoursPerDay
                ? () => setState(() {
                      _hours = (_hours - whatIfHoursStep)
                          .clamp(minHoursPerDay, maxHoursPerDay);
                    })
                : null,
            onIncrement: _hours < maxHoursPerDay
                ? () => setState(() {
                      _hours = (_hours + whatIfHoursStep)
                          .clamp(minHoursPerDay, maxHoursPerDay);
                    })
                : null,
          ),
          const SizedBox(height: wattSpaceMd),
          StepperField(
            key: const ValueKey('whatif_days_stepper'),
            label: strings.fieldDays,
            displayValue: _days.toString(),
            currentLabel: strings.currentValue(selected.daysPerMonth.toString()),
            onDecrement: _days > minDaysPerMonth
                ? () => setState(() {
                      _days = (_days - whatIfDaysStep)
                          .clamp(minDaysPerMonth, maxDaysPerMonth);
                    })
                : null,
            onIncrement: _days < maxDaysPerMonth
                ? () => setState(() {
                      _days = (_days + whatIfDaysStep)
                          .clamp(minDaysPerMonth, maxDaysPerMonth);
                    })
                : null,
          ),
          const SizedBox(height: wattSpaceSm),
          Align(
            alignment: Alignment.center,
            child: PrimaryButton.text(
              label: strings.buttonReset,
              onPressed: () => setState(() {
                _hours = selected.hoursPerDay;
                _days = selected.daysPerMonth;
              }),
            ),
          ),
          const SizedBox(height: wattSpaceMd),
          _buildResultCard(context, result, strings),
          const SizedBox(height: wattSpaceMd),
          _buildBanner(context, selected, result, strings),
          const SizedBox(height: wattSpaceMd),
          Text(
            strings.simulationNote,
            style: textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard(
    BuildContext context,
    WhatIfResult result,
    AppStrings strings,
  ) {
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(strings.resultBefore, style: textTheme.bodySmall),
                const SizedBox(height: wattSpaceXs),
                Text(
                  '${strings.formatNumber(result.kwhBefore)} ${strings.unitKwh}',
                  style: textTheme.titleMedium,
                ),
                const SizedBox(height: wattSpaceXs),
                Text(
                  strings.formatMoney(result.costBefore),
                  style: textTheme.headlineMedium,
                ),
              ],
            ),
          ),
          const SizedBox(width: wattSpaceLg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(strings.resultAfter, style: textTheme.bodySmall),
                const SizedBox(height: wattSpaceXs),
                Text(
                  '${strings.formatNumber(result.kwhAfter)} ${strings.unitKwh}',
                  style: textTheme.titleMedium,
                ),
                const SizedBox(height: wattSpaceXs),
                Text(
                  strings.formatMoney(result.costAfter),
                  style: textTheme.headlineMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBanner(
    BuildContext context,
    Device selected,
    WhatIfResult result,
    AppStrings strings,
  ) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final unchanged = (_hours == selected.hoursPerDay &&
            _days == selected.daysPerMonth) ||
        result.kwhSaved.abs() < _unchangedEpsilon;

    if (unchanged) {
      return _buildBannerBox(
        backgroundColor: colors.surfaceContainerHighest,
        foregroundColor: colors.onSurface,
        iconColor: colors.onSurfaceVariant,
        icon: Icons.tune_rounded,
        text: strings.whatIfHint,
        textStyle: textTheme.bodyLarge!,
      );
    }

    if (result.kwhSaved > 0) {
      return _buildBannerBox(
        backgroundColor: colors.primaryContainer,
        foregroundColor: colors.onPrimaryContainer,
        iconColor: colors.onPrimaryContainer,
        icon: Icons.eco_rounded,
        text: strings.saveSentence(
          strings.formatNumber(result.kwhSaved),
          strings.formatMoney(result.costSaved),
        ),
        textStyle: textTheme.bodyLarge!,
      );
    }

    return _buildBannerBox(
      backgroundColor: colors.surfaceContainerHighest,
      foregroundColor: colors.onSurface,
      iconColor: colors.onSurfaceVariant,
      icon: Icons.trending_up_rounded,
      text: strings.extraSentence(
        strings.formatNumber(-result.kwhSaved),
        strings.formatMoney(-result.costSaved),
      ),
      textStyle: textTheme.bodyLarge!,
    );
  }

  Widget _buildBannerBox({
    required Color backgroundColor,
    required Color foregroundColor,
    required Color iconColor,
    required IconData icon,
    required String text,
    required TextStyle textStyle,
  }) {
    return Container(
      padding: const EdgeInsets.all(wattSpaceLg),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(wattRadiusLg),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 24, color: iconColor),
          const SizedBox(width: wattSpaceMd),
          Expanded(
            child: Text(
              text,
              style: textStyle.copyWith(color: foregroundColor),
            ),
          ),
        ],
      ),
    );
  }
}
