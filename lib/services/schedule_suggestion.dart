import '../models/device.dart';

class ScheduleSuggestion {
  final Device device;
  final String suggestion;

  const ScheduleSuggestion({
    required this.device,
    required this.suggestion,
  });
}
