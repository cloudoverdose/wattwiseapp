import 'package:material_ui/material_ui.dart';

import '../../exceptions/app_exception.dart';
import '../../l10n/app_strings.dart';
import '../../models/device.dart';
import '../../models/device_type.dart';
import '../theme.dart';
import 'error_dialog.dart';
import 'primary_button.dart';

typedef SaveDeviceCallback = Future<void> Function({
  required DeviceType type,
  required String name,
  required double watt,
  required double hoursPerDay,
  required int daysPerMonth,
});

class DeviceFormSheet extends StatefulWidget {
  final AppStrings strings;
  final Device? initialDevice;
  final SaveDeviceCallback onSave;

  const DeviceFormSheet({
    super.key,
    required this.strings,
    this.initialDevice,
    required this.onSave,
  });

  static Future<bool?> show(
    BuildContext context, {
    required AppStrings strings,
    Device? initialDevice,
    required SaveDeviceCallback onSave,
  }) {
    final isWide = MediaQuery.sizeOf(context).width >= wattWideBreakpoint;
    if (isWide) {
      return showDialog<bool>(
        context: context,
        builder: (dialogContext) => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(wattRadiusLg),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(wattSpaceXl),
              child: DeviceFormSheet(
                strings: strings,
                initialDevice: initialDevice,
                onSave: onSave,
              ),
            ),
          ),
        ),
      );
    }

    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(wattRadiusLg)),
      ),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(wattSpaceLg),
          child: DeviceFormSheet(
            strings: strings,
            initialDevice: initialDevice,
            onSave: onSave,
          ),
        ),
      ),
    );
  }

  @override
  State<DeviceFormSheet> createState() => _DeviceFormSheetState();
}

class _DeviceFormSheetState extends State<DeviceFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late DeviceType _type;
  late final TextEditingController _nameController;
  late final TextEditingController _wattController;
  late final TextEditingController _hoursController;
  late final TextEditingController _daysController;

  bool _nameEdited = false;
  bool _wattEdited = false;
  bool _saving = false;

  bool get _isEditing => widget.initialDevice != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialDevice;
    if (initial != null) {
      _type = initial.type;
      _nameController = TextEditingController(text: initial.name);
      _wattController = TextEditingController(
        text: _formatInput(initial.watt),
      );
      _hoursController = TextEditingController(
        text: _formatInput(initial.hoursPerDay),
      );
      _daysController = TextEditingController(
        text: initial.daysPerMonth.toString(),
      );
    } else {
      _type = DeviceType.ac;
      _nameController = TextEditingController(
        text: widget.strings.deviceTypeLabel(_type),
      );
      _wattController = TextEditingController(
        text: _type.defaultWatt != null ? _formatInput(_type.defaultWatt!) : '',
      );
      _hoursController = TextEditingController();
      _daysController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _wattController.dispose();
    _hoursController.dispose();
    _daysController.dispose();
    super.dispose();
  }

  String _formatInput(double value) {
    final decimals = value % 1 == 0 ? 0 : 1;
    return value.toStringAsFixed(decimals);
  }

  void _onTypeChanged(DeviceType? next) {
    if (next == null) return;
    setState(() {
      _type = next;
      if (!_isEditing) {
        if (!_nameEdited) {
          _nameController.text = widget.strings.deviceTypeLabel(next);
        }
        if (!_wattEdited) {
          _wattController.text =
              next.defaultWatt != null ? _formatInput(next.defaultWatt!) : '';
        }
      }
    });
  }

  Future<void> _submit() async {
    if (_saving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final strings = widget.strings;
    final watt = strings.parseNumber(_wattController.text)!;
    final hours = strings.parseNumber(_hoursController.text)!;
    final days = int.parse(_daysController.text.trim());

    setState(() => _saving = true);
    AppException? error;
    try {
      await widget.onSave(
        type: _type,
        name: _nameController.text.trim(),
        watt: watt,
        hoursPerDay: hours,
        daysPerMonth: days,
      );
      if (mounted) {
        Navigator.of(context).pop(true);
        return;
      }
    } on AppException catch (e) {
      error = e;
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }

    if (error != null && mounted) {
      await ErrorDialog.show(
        context,
        strings: strings,
        code: error.code,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = widget.strings;
    final textTheme = Theme.of(context).textTheme;

    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _isEditing ? strings.dialogEditDevice : strings.dialogAddDevice,
            style: textTheme.headlineMedium,
          ),
          const SizedBox(height: wattSpaceLg),
          DropdownButtonFormField<DeviceType>(
            key: const ValueKey('device_type'),
            initialValue: _type,
            isExpanded: true,
            decoration: InputDecoration(labelText: strings.fieldDeviceType),
            items: [
              for (final type in DeviceType.values)
                DropdownMenuItem<DeviceType>(
                  value: type,
                  child: Text(strings.deviceTypeLabel(type)),
                ),
            ],
            onChanged: _saving ? null : _onTypeChanged,
          ),
          const SizedBox(height: wattSpaceMd),
          TextFormField(
            key: const ValueKey('device_name'),
            controller: _nameController,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(labelText: strings.fieldDeviceName),
            onChanged: (_) => _nameEdited = true,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return strings.requiredField;
              }
              return null;
            },
          ),
          const SizedBox(height: wattSpaceMd),
          TextFormField(
            key: const ValueKey('device_watt'),
            controller: _wattController,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
              signed: true,
            ),
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(labelText: strings.fieldWatt),
            onChanged: (_) => _wattEdited = true,
            validator: (value) {
              final raw = value?.trim() ?? '';
              if (raw.isEmpty) return strings.requiredField;
              if (strings.parseNumber(raw) == null) return strings.invalidNumber;
              return null;
            },
          ),
          const SizedBox(height: wattSpaceMd),
          TextFormField(
            key: const ValueKey('device_hours'),
            controller: _hoursController,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
              signed: true,
            ),
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(labelText: strings.fieldHours),
            validator: (value) {
              final raw = value?.trim() ?? '';
              if (raw.isEmpty) return strings.requiredField;
              if (strings.parseNumber(raw) == null) return strings.invalidNumber;
              return null;
            },
          ),
          const SizedBox(height: wattSpaceMd),
          TextFormField(
            key: const ValueKey('device_days'),
            controller: _daysController,
            keyboardType: const TextInputType.numberWithOptions(signed: true),
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _submit(),
            decoration: InputDecoration(labelText: strings.fieldDays),
            validator: (value) {
              final raw = value?.trim() ?? '';
              if (raw.isEmpty) return strings.requiredField;
              if (int.tryParse(raw) == null) return strings.invalidNumber;
              return null;
            },
          ),
          const SizedBox(height: wattSpaceXl),
          Row(
            children: [
              Expanded(
                child: PrimaryButton.outlined(
                  label: strings.buttonCancel,
                  onPressed:
                      _saving ? null : () => Navigator.of(context).pop(false),
                ),
              ),
              const SizedBox(width: wattSpaceMd),
              Expanded(
                child: PrimaryButton.filled(
                  label: strings.buttonSave,
                  isLoading: _saving,
                  onPressed: _saving ? null : _submit,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
