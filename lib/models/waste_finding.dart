import 'device.dart';

enum WasteReason {
  highShare,
  overHours,
}

class WasteFinding {
  final Device device;
  final Set<WasteReason> reasons;

  WasteFinding({
    required this.device,
    required Set<WasteReason> reasons,
  }) : reasons = Set.unmodifiable(reasons);
}
