import 'package:material_ui/material_ui.dart';

import '../../app/app_state.dart';
import '../../exceptions/app_exception.dart';
import '../../l10n/app_strings.dart';
import '../../models/audit_report.dart';
import '../../models/device.dart';
import '../../models/energy_usage.dart';
import '../../models/waste_finding.dart';
import '../../services/schedule_suggestion.dart';
import '../theme.dart';
import '../widgets/app_card.dart';
import '../widgets/device_form_sheet.dart';
import '../widgets/device_icon.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_dialog.dart';
import '../widgets/primary_button.dart';
import '../widgets/section_header.dart';
import '../widgets/share_bar.dart';
import '../widgets/waste_badge.dart';

class AuditResultsScreen extends StatefulWidget {
  final AppState state;

  const AuditResultsScreen({
    super.key,
    required this.state,
  });

  @override
  State<AuditResultsScreen> createState() => _AuditResultsScreenState();
}

class _AuditResultsScreenState extends State<AuditResultsScreen> {
  static const Duration _snackDuration = Duration(seconds: 3);

  final Map<int, bool> _tipsExpanded = {};
  bool _saving = false;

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

  Future<void> _openAddDevice() async {
    final strings = widget.state.strings;
    final saved = await DeviceFormSheet.show(
      context,
      strings: strings,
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

  Future<void> _saveAudit() async {
    if (_saving) return;
    setState(() => _saving = true);
    AppException? error;
    try {
      await widget.state.saveAudit();
    } on AppException catch (e) {
      error = e;
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }

    if (!mounted) return;
    if (error != null) {
      await ErrorDialog.show(
        context,
        strings: widget.state.strings,
        code: error.code,
      );
      return;
    }
    _showSnack(widget.state.strings.auditSaved);
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final strings = state.strings;
    final devices = state.devices;
    final report = state.lastReport;
    final isMember = state.currentUser?.persistsData == true;
    final textTheme = Theme.of(context).textTheme;
    final padding = wattPagePadding(MediaQuery.sizeOf(context).width);

    if (devices.isEmpty || report == null) {
      return SingleChildScrollView(
        padding: EdgeInsets.all(padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(strings.titleAuditResults, style: textTheme.headlineMedium),
            const SizedBox(height: wattSpaceLg),
            EmptyState(
              icon: Icons.fact_check_rounded,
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

    final sortedUsages = List<EnergyUsage>.of(report.usages)
      ..sort((a, b) => b.kwh.compareTo(a.kwh));
    final findingsByDevice = <Device, WasteFinding>{
      for (final finding in report.findings) finding.device: finding,
    };
    final suggestions = state.scheduleSuggestions;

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
                isMember ? wattBottomButtonClearance : padding,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    strings.titleAuditResults,
                    style: textTheme.headlineMedium,
                  ),
                  const SizedBox(height: wattSpaceLg),
                  _buildSummaryCard(context, report, strings),
                  const SizedBox(height: wattSpaceLg),
                  for (var i = 0; i < sortedUsages.length; i++) ...[
                    if (i > 0) const SizedBox(height: wattSpaceMd),
                    _buildDeviceCard(
                      context,
                      usage: sortedUsages[i],
                      finding: findingsByDevice[sortedUsages[i].device],
                      strings: strings,
                    ),
                  ],
                  if (suggestions.isNotEmpty) ...[
                    const SizedBox(height: wattSpaceXl),
                    _buildScheduleSection(context, suggestions, strings),
                  ],
                ],
              ),
            ),
          ),
          if (isMember)
            Positioned(
              left: padding,
              right: padding,
              bottom: wattSpaceLg,
              child: PrimaryButton.filled(
                label: strings.buttonSaveAudit,
                isLoading: _saving,
                onPressed: _saving ? null : _saveAudit,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(
    BuildContext context,
    AuditReport report,
    AppStrings strings,
  ) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final valueStyle = textTheme.headlineMedium!.copyWith(
      color: colors.onPrimaryContainer,
    );

    return AppCard(
      highlight: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: wattSpaceXl,
            runSpacing: wattSpaceMd,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${strings.formatNumber(report.totalKwh)} ${strings.unitKwh}',
                    style: valueStyle,
                  ),
                  Text(strings.perMonth, style: textTheme.bodySmall),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    strings.formatMoney(report.totalCost),
                    style: valueStyle,
                  ),
                  Text(strings.perMonth, style: textTheme.bodySmall),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    report.findings.length.toString(),
                    style: valueStyle,
                  ),
                  Text(strings.statWasteful, style: textTheme.bodySmall),
                ],
              ),
            ],
          ),
          const SizedBox(height: wattSpaceMd),
          Text(
            strings.tariffLine(
              strings.formatMoney(report.tariffPerKwh, decimals: 2),
              strings.costMethodLabel(report.costMethod),
            ),
            style: textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildDeviceCard(
    BuildContext context, {
    required EnergyUsage usage,
    required WasteFinding? finding,
    required AppStrings strings,
  }) {
    final colors = Theme.of(context).colorScheme;
    final wattColors = Theme.of(context).extension<WattColors>()!;
    final textTheme = Theme.of(context).textTheme;
    final device = usage.device;
    final isWasteful = finding != null;
    final tipKey = device.id ?? identityHashCode(device);
    final expanded = _tipsExpanded[tipKey] ?? isWasteful;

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
                      '${strings.formatNumber(usage.kwh)} ${strings.unitKwh} · '
                      '${strings.formatMoney(usage.cost)}',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (isWasteful) ...[
                const SizedBox(width: wattSpaceSm),
                WasteBadge(strings: strings),
              ],
            ],
          ),
          const SizedBox(height: wattSpaceMd),
          ShareBar(
            deviceName: device.name,
            share: usage.share,
            isWasteful: isWasteful,
            strings: strings,
          ),
          if (isWasteful) ...[
            const SizedBox(height: wattSpaceMd),
            for (var i = 0; i < finding.reasons.length; i++) ...[
              if (i > 0) const SizedBox(height: wattSpaceXs),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.warning_amber_rounded,
                      size: 16,
                      color: wattColors.warning,
                    ),
                  ),
                  const SizedBox(width: wattSpaceSm),
                  Expanded(
                    child: Text(
                      strings.wasteReasonLabel(finding.reasons.elementAt(i)),
                      style: textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ],
          ],
          const SizedBox(height: wattSpaceSm),
          InkWell(
            borderRadius: BorderRadius.circular(wattRadiusSm),
            onTap: () => setState(() => _tipsExpanded[tipKey] = !expanded),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: wattMinTouchTarget),
              child: Row(
                children: [
                  Icon(
                    Icons.lightbulb_rounded,
                    size: 20,
                    color: colors.primary,
                  ),
                  const SizedBox(width: wattSpaceSm),
                  Expanded(
                    child: Text(strings.tipsTitle, style: textTheme.labelLarge),
                  ),
                  Icon(
                    expanded
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    color: colors.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
          if (expanded) ...[
            const SizedBox(height: wattSpaceXs),
            Text(device.recommendation(strings), style: textTheme.bodyLarge),
          ],
        ],
      ),
    );
  }

  Widget _buildScheduleSection(
    BuildContext context,
    List<ScheduleSuggestion> suggestions,
    AppStrings strings,
  ) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: strings.scheduleTitle),
        const SizedBox(height: wattSpaceXs),
        Text(strings.scheduleSubtitle, style: textTheme.bodySmall),
        const SizedBox(height: wattSpaceMd),
        for (var i = 0; i < suggestions.length; i++) ...[
          if (i > 0) const SizedBox(height: wattSpaceMd),
          AppCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.schedule_rounded,
                  size: 24,
                  color: colors.primary,
                ),
                const SizedBox(width: wattSpaceMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        suggestions[i].device.name,
                        style: textTheme.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: wattSpaceXs),
                      Text(
                        suggestions[i].suggestion,
                        style: textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
