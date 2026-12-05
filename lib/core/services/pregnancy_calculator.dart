class PregnancyCalculator {
  static const int totalPregnancyDays = 280;
  static const int totalGuideWeeks = 40;

  /// Returns the LMP-equivalent date used for gestational-age calculations.
  ///
  /// When a clinician-adjusted EDD is stored, gestational age must be
  /// calculated from that date consistently across the app. The original LMP
  /// remains unchanged in the profile; this only derives an effective date
  /// using the standard 280-day pregnancy convention.
  static DateTime effectiveLmp(DateTime lmp, {DateTime? eddOverride}) {
    if (eddOverride == null) {
      return DateTime(lmp.year, lmp.month, lmp.day);
    }

    final adjustedEdd = DateTime(
      eddOverride.year,
      eddOverride.month,
      eddOverride.day,
    );
    return adjustedEdd.subtract(const Duration(days: totalPregnancyDays));
  }

  /// Calculates the expected delivery date (EDD) based on LMP.
  static DateTime calculateEDD(DateTime lmp) {
    return DateTime(
      lmp.year,
      lmp.month,
      lmp.day,
    ).add(const Duration(days: totalPregnancyDays));
  }

  /// Calculates gestational age in days, using calendar dates (not time of day).
  /// A future LMP produces a negative value; display helpers clamp it to zero.
  static int calculateGestationalDays(DateTime lmp, {DateTime? asOf}) {
    final now = asOf ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final lmpDate = DateTime(lmp.year, lmp.month, lmp.day);
    return today.difference(lmpDate).inDays;
  }

  /// Returns completed gestational weeks (12 for 12 weeks + 3 days).
  static int currentWeek(DateTime lmp, {DateTime? asOf}) {
    final days = calculateGestationalDays(
      lmp,
      asOf: asOf,
    ).clamp(0, 100000).toInt();
    return days ~/ 7;
  }

  /// Returns the numbered week used by the 1–40 week guide.
  /// For example, 12 weeks + 3 days maps to guide week 13.
  static int currentGuideWeek(DateTime lmp, {DateTime? asOf}) {
    return (currentWeek(lmp, asOf: asOf) + 1).clamp(1, totalGuideWeeks).toInt();
  }

  /// Returns the elapsed day within the current completed week (0–6).
  static int currentDayInWeek(DateTime lmp, {DateTime? asOf}) {
    final days = calculateGestationalDays(
      lmp,
      asOf: asOf,
    ).clamp(0, 100000).toInt();
    return days % 7;
  }

  /// Returns completed gestational weeks and remaining days.
  static Map<String, int> getWeeksAndDays(DateTime lmp, {DateTime? asOf}) {
    final days = calculateGestationalDays(
      lmp,
      asOf: asOf,
    ).clamp(0, 100000).toInt();
    return {'weeks': days ~/ 7, 'days': days % 7};
  }

  /// Returns current trimester using completed-week boundaries.
  static int currentTrimester(DateTime lmp, {DateTime? asOf}) {
    final weeks = currentWeek(lmp, asOf: asOf);
    if (weeks < 14) return 1;
    if (weeks < 28) return 2;
    return 3;
  }

  /// Returns pregnancy month (1-10, approximate 28-day lunar months).
  static int currentMonth(DateTime lmp, {DateTime? asOf}) {
    final days = calculateGestationalDays(
      lmp,
      asOf: asOf,
    ).clamp(0, 100000).toInt();
    return (days ~/ 28) + 1;
  }

  /// Returns progress percentage (0.0 to 1.0).
  static double progressPercentage(DateTime lmp, {DateTime? asOf}) {
    final days = calculateGestationalDays(lmp, asOf: asOf);
    return (days / totalPregnancyDays).clamp(0.0, 1.0).toDouble();
  }

  /// Returns remaining days until the LMP-based EDD.
  static int remainingDays(DateTime lmp, {DateTime? asOf}) {
    return totalPregnancyDays - calculateGestationalDays(lmp, asOf: asOf);
  }
}
