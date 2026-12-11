import 'package:material_ui/material_ui.dart';

import '../../models/device_type.dart';
import '../theme.dart';

class DeviceIcon extends StatelessWidget {
  final DeviceType type;

  const DeviceIcon({
    super.key,
    required this.type,
  });

  static IconData iconFor(DeviceType type) {
    switch (type) {
      case DeviceType.ac:
        return Icons.ac_unit_rounded;
      case DeviceType.refrigerator:
        return Icons.kitchen_rounded;
      case DeviceType.washingMachine:
        return Icons.local_laundry_service_rounded;
      case DeviceType.fan:
        return Icons.air_rounded;
      case DeviceType.lamp:
        return Icons.lightbulb_rounded;
      case DeviceType.other:
        return Icons.power_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(wattRadiusSm),
      ),
      child: Icon(
        iconFor(type),
        size: 24,
        color: colors.primary,
      ),
    );
  }
}
