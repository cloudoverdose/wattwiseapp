import 'package:material_ui/material_ui.dart';

import '../../app/app_state.dart';
import '../../exceptions/app_exception.dart';
import '../../l10n/app_language.dart';
import '../../l10n/app_strings.dart';
import '../../models/audit_report.dart';
import '../../models/audit_snapshot.dart';
import '../../models/cost_method.dart';
import '../../models/energy_usage.dart';
import '../theme.dart';
import '../widgets/app_card.dart';
import '../widgets/device_form_sheet.dart';
import '../widgets/device_icon.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_dialog.dart';
import '../widgets/language_switcher.dart';
import '../widgets/primary_button.dart';
import '../widgets/section_header.dart';
import '../widgets/share_bar.dart';
import '../widgets/stat_tile.dart';
import '../widgets/theme_toggle.dart';
import '../widgets/waste_badge.dart';

class DashboardScreen extends StatefulWidget {
  final AppState state;
  final VoidCallback? onSignedOut;

  const DashboardScreen({
    super.key,
    required this.state,
    this.onSignedOut,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  static const Duration _snackDuration = Duration(seconds: 3);

  final _tariffFormKey = GlobalKey<FormState>();
  late final TextEditingController _tariffController;
  late double _syncedTariff;
  late AppLanguage _syncedLanguage;
  bool _updatingTariff = false;

  @override
  void initState() {
    super.initState();
    _syncedTariff = widget.state.tariff;
    _syncedLanguage = widget.state.language;
    _tariffController = TextEditingController(
      text: _formatEditableTariff(_syncedTariff, widget.state.strings),
    );
  }

  @override
  void didUpdateWidget(covariant DashboardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncTariffFieldIfNeeded();
  }

  @override
  void dispose() {
    _tariffController.dispose();
    super.dispose();
  }

  String _formatEditableTariff(double tariff, AppStrings strings) {
    final fixed = tariff.toStringAsFixed(2);
    return strings.decimalSeparator == '.'
        ? fixed
        : fixed.replaceAll('.', strings.decimalSeparator);
  }

  void _syncTariffFieldIfNeeded() {
    if (_syncedTariff != widget.state.tariff ||
        _syncedLanguage != widget.state.language) {
      _syncedTariff = widget.state.tariff;
      _syncedLanguage = widget.state.language;
      _tariffController.text =
          _formatEditableTariff(_syncedTariff, widget.state.strings);
    }
  }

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

  Future<void> _updateTariff() async {
    if (_updatingTariff) return;
    if (!(_tariffFormKey.currentState?.validate() ?? false)) return;

    final strings = widget.state.strings;
    final parsed = strings.parseNumber(_tariffController.text)!;

    setState(() => _updatingTariff = true);
    AppException? error;
    try {
      await widget.state.setTariff(parsed);
    } on AppException catch (e) {
      error = e;
    } finally {
      if (mounted) {
        setState(() => _updatingTariff = false);
      }
    }

    if (!mounted) return;
    if (error != null) {
      _tariffController.text =
          _formatEditableTariff(widget.state.tariff, widget.state.strings);
      await ErrorDialog.show(
        context,
        strings: widget.state.strings,
        code: error.code,
      );
      return;
    }
    _syncedTariff = widget.state.tariff;
    _showSnack(widget.state.strings.tariffUpdated);
  }

  Future<void> _confirmOrSignOut() async {
    final user = widget.state.currentUser;
    if (user == null) return;

    if (user.persistsData) {
      widget.onSignedOut?.call();
      widget.state.signOut();
      return;
    }

    final strings = widget.state.strings;
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.confirmSignOutTitle, style: textTheme.titleMedium),
        content: Text(
          strings.confirmSignOutGuestBody,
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
            child: Text(strings.tooltipSignOut),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      widget.onSignedOut?.call();
      widget.state.signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    _syncTariffFieldIfNeeded();

    final state = widget.state;
    final strings = state.strings;
    final user = state.currentUser;
    final isMember = user?.persistsData == true;
    final displayName =
        isMember ? user!.displayName : strings.guestName;
    final devices = state.devices;
    final report = state.lastReport;
    final padding = wattPagePadding(MediaQuery.sizeOf(context).width);
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: EdgeInsets.all(padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  strings.greeting(displayName),
                  style: textTheme.headlineMedium,
                ),
              ),
              LanguageSwitcher.menu(
                current: state.language,
                strings: strings,
                onChanged: state.setLanguage,
              ),
              ThemeToggle(
                strings: strings,
                onToggle: state.toggleTheme,
              ),
              IconButton(
                constraints: const BoxConstraints(
                  minWidth: wattMinTouchTarget,
                  minHeight: wattMinTouchTarget,
                ),
                tooltip: strings.tooltipSignOut,
                onPressed: _confirmOrSignOut,
                icon: const Icon(Icons.logout_rounded),
              ),
            ],
          ),
          const SizedBox(height: wattSpaceLg),
          if (devices.isEmpty || report == null)
            EmptyState(
              icon: Icons.space_dashboard_rounded,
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
            )
          else ...[
            _buildSummaryCard(context, report, strings),
            const SizedBox(height: wattSpaceMd),
            Row(
              children: [
                Expanded(
                  child: StatTile(
                    value: devices.length.toString(),
                    label: strings.statDevices,
                  ),
                ),
                const SizedBox(width: wattSpaceMd),
                Expanded(
                  child: StatTile(
                    value: report.findings.length.toString(),
                    label: strings.statWasteful,
                  ),
                ),
              ],
            ),
            const SizedBox(height: wattSpaceMd),
            _buildTopConsumerCard(context, report.mostWasteful, strings),
          ],
          const SizedBox(height: wattSpaceMd),
          _buildCostSettingsCard(context, state, strings),
          if (isMember) ...[
            const SizedBox(height: wattSpaceMd),
            _buildLastSavedAuditCard(context, state.lastSnapshot, strings),
          ],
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

    return AppCard(
      highlight: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(strings.thisMonth, style: textTheme.bodySmall),
          const SizedBox(height: wattSpaceXs),
          Text(
            '${strings.formatNumber(report.totalKwh)} ${strings.unitKwh}',
            style: textTheme.displayLarge!
                .copyWith(color: colors.onPrimaryContainer),
          ),
          Text(
            strings.formatMoney(report.totalCost),
            style: textTheme.headlineMedium!
                .copyWith(color: colors.onPrimaryContainer),
          ),
          const SizedBox(height: wattSpaceMd),
          Wrap(
            spacing: wattSpaceSm,
            runSpacing: wattSpaceSm,
            children: [
              _buildInfoChip(
                context,
                '${strings.formatMoney(report.tariffPerKwh, decimals: 2)}/kWh',
              ),
              _buildInfoChip(
                context,
                strings.costMethodLabel(report.costMethod),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(BuildContext context, String label) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: wattSpaceMd,
        vertical: wattSpaceXs,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(wattRadiusPill),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Text(label, style: textTheme.labelLarge),
    );
  }

  Widget _buildTopConsumerCard(
    BuildContext context,
    EnergyUsage? mostWasteful,
    AppStrings strings,
  ) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(title: strings.topConsumer),
          const SizedBox(height: wattSpaceMd),
          if (mostWasteful == null)
            Row(
              children: [
                Icon(
                  Icons.check_circle_rounded,
                  color: colors.primary,
                  size: 24,
                ),
                const SizedBox(width: wattSpaceMd),
                Expanded(
                  child: Text(
                    strings.noWastefulDevices,
                    style: textTheme.bodyLarge,
                  ),
                ),
              ],
            )
          else ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DeviceIcon(type: mostWasteful.device.type),
                const SizedBox(width: wattSpaceMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mostWasteful.device.name,
                        style: textTheme.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: wattSpaceXs),
                      Text(
                        '${strings.formatNumber(mostWasteful.kwh)} ${strings.unitKwh} · '
                        '${strings.formatMoney(mostWasteful.cost)}',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: wattSpaceSm),
                WasteBadge(strings: strings),
              ],
            ),
            const SizedBox(height: wattSpaceMd),
            ShareBar(
              deviceName: mostWasteful.device.name,
              share: mostWasteful.share,
              isWasteful: true,
              strings: strings,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCostSettingsCard(
    BuildContext context,
    AppState state,
    AppStrings strings,
  ) {
    return AppCard(
      child: Form(
        key: _tariffFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionHeader(title: strings.costSettings),
            const SizedBox(height: wattSpaceMd),
            TextFormField(
              key: const ValueKey('dashboard_tariff'),
              controller: _tariffController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _updateTariff(),
              decoration: InputDecoration(labelText: strings.fieldTariff),
              validator: (value) {
                final raw = value?.trim() ?? '';
                if (raw.isEmpty) return strings.requiredField;
                if (strings.parseNumber(raw) == null) {
                  return strings.invalidNumber;
                }
                return null;
              },
            ),
            const SizedBox(height: wattSpaceMd),
            PrimaryButton.filled(
              label: strings.buttonUpdateTariff,
              isLoading: _updatingTariff,
              onPressed: _updatingTariff ? null : _updateTariff,
            ),
            const SizedBox(height: wattSpaceLg),
            DropdownButtonFormField<CostMethod>(
              key: ValueKey('dashboard_cost_method_${state.costMethod.name}'),
              initialValue: state.costMethod,
              isExpanded: true,
              decoration: InputDecoration(labelText: strings.fieldCostMethod),
              items: [
                for (final method in CostMethod.values)
                  DropdownMenuItem<CostMethod>(
                    value: method,
                    child: Text(strings.costMethodLabel(method)),
                  ),
              ],
              onChanged: (method) {
                if (method != null) {
                  state.setCostMethod(method);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLastSavedAuditCard(
    BuildContext context,
    AuditSnapshot? snapshot,
    AppStrings strings,
  ) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(title: strings.lastSavedAudit),
          const SizedBox(height: wattSpaceMd),
          if (snapshot == null)
            Text(
              strings.noSavedAudit,
              style:
                  textTheme.bodyLarge!.copyWith(color: colors.onSurfaceVariant),
            )
          else ...[
            Text(
              strings.formatDateTime(snapshot.createdAt),
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: wattSpaceXs),
            Text(
              '${strings.formatNumber(snapshot.totalKwh)} ${strings.unitKwh} · '
              '${strings.formatMoney(snapshot.totalCost)}',
              style: textTheme.titleMedium,
            ),
            const SizedBox(height: wattSpaceXs),
            Text(
              '${strings.wastefulDevicesLabel}: '
              '${snapshot.wastefulDevices.isEmpty ? strings.noneLabel : snapshot.wastefulDevices.join(', ')}',
              style: textTheme.bodyLarge,
            ),
          ],
        ],
      ),
    );
  }
}
