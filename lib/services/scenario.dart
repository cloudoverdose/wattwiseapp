class Scenario {
  final int deviceId;
  final double? newHoursPerDay;
  final int? newDaysPerMonth;

  const Scenario({
    required this.deviceId,
    this.newHoursPerDay,
    this.newDaysPerMonth,
  });
}
