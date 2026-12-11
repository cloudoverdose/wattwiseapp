import '../core/waste_rules.dart';
import '../models/household.dart';
import '../models/waste_finding.dart';

class WasteDetector {
  final WasteRules _rules;

  const WasteDetector([this._rules = const WasteRules()]);

  List<WasteFinding> detect(Household household) {
    final checkShare = household.devices.length >= _rules.minDevicesForShareRule;
    final findings = <WasteFinding>[];

    for (final device in household.devices) {
      final reasons = <WasteReason>{};
      if (checkShare && household.shareOf(device) >= _rules.shareThreshold) {
        reasons.add(WasteReason.highShare);
      }
      final maxHours = _rules.maxHoursByType[device.type];
      if (maxHours != null && device.hoursPerDay > maxHours) {
        reasons.add(WasteReason.overHours);
      }
      if (reasons.isNotEmpty) {
        findings.add(WasteFinding(device: device, reasons: reasons));
      }
    }

    return findings;
  }
}
