import '../l10n/app_strings.dart';
import '../models/household.dart';
import '../models/schedulable.dart';
import 'schedule_suggestion.dart';

class SchedulerService {
  const SchedulerService();

  List<ScheduleSuggestion> suggest(Household household, AppStrings strings) {
    final suggestions = <ScheduleSuggestion>[];
    for (final device in household.devices) {
      if (device case final Schedulable schedulable) {
        suggestions.add(
          ScheduleSuggestion(
            device: device,
            suggestion: schedulable.suggestedTimeSlot(strings),
          ),
        );
      }
    }
    return suggestions;
  }
}
