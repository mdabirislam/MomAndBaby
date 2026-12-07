import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/pregnancy_week.dart';

class WeeklyGuideRepository {
  Future<List<PregnancyWeek>>? _cachedLoad;

  /// Loads and validates the bundled guide once per repository instance.
  /// Concurrent callers share the same Future; a failed load can be retried.
  Future<List<PregnancyWeek>> loadAllWeeks() {
    final cached = _cachedLoad;
    if (cached != null) return cached;

    late final Future<List<PregnancyWeek>> pending;
    pending = _loadAndValidate().catchError((
      Object error,
      StackTrace stackTrace,
    ) {
      if (identical(_cachedLoad, pending)) _cachedLoad = null;
      Error.throwWithStackTrace(error, stackTrace);
    });
    _cachedLoad = pending;
    return pending;
  }

  Future<List<PregnancyWeek>> _loadAndValidate() async {
    final response = await rootBundle.loadString(
      'assets/data/pregnancy_weeks.json',
    );
    // Some editors/exporters save JSON with a UTF-8 BOM. Remove it before
    // decoding so the bundled asset remains portable across toolchains.
    final normalizedResponse = response.startsWith('\uFEFF')
        ? response.substring(1)
        : response;
    final decoded = json.decode(normalizedResponse);

    if (decoded is! List) {
      throw const FormatException('Pregnancy week data must be a JSON list.');
    }

    final weeks =
        decoded
            .map((item) => PregnancyWeek.fromJson(item as Map<String, dynamic>))
            .toList()
          ..sort((a, b) => a.week.compareTo(b.week));

    final weekNumbers = weeks.map((item) => item.week).toSet();
    if (weeks.length != 40 ||
        weekNumbers.length != 40 ||
        !List.generate(40, (index) => index + 1).every(weekNumbers.contains)) {
      throw const FormatException(
        'Pregnancy week data must contain each week from 1 to 40 exactly once.',
      );
    }

    return List<PregnancyWeek>.unmodifiable(weeks);
  }

  Future<PregnancyWeek?> getWeek(int week) async {
    if (week < 1 || week > 40) return null;

    final weeks = await loadAllWeeks();
    for (final item in weeks) {
      if (item.week == week) return item;
    }
    return null;
  }
}
