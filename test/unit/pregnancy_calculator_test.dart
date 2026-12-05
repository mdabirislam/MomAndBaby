import 'package:flutter_test/flutter_test.dart';
import 'package:pregnancy_care/core/services/pregnancy_calculator.dart';

void main() {
  group('PregnancyCalculator', () {
    final today = DateTime(2026, 12, 5);

    test('EDD is LMP plus 280 calendar days', () {
      expect(
        PregnancyCalculator.calculateEDD(DateTime(2024, 1, 1)),
        DateTime(2024, 10, 7),
      );
      expect(
        PregnancyCalculator.calculateEDD(DateTime(2024, 2, 1)),
        DateTime(2024, 11, 7),
      );
    });

    test(
      'effective LMP preserves original LMP when no EDD override exists',
      () {
        final lmp = DateTime(2026, 1, 10, 15, 30);
        expect(PregnancyCalculator.effectiveLmp(lmp), DateTime(2026, 1, 10));
      },
    );

    test('clinician-adjusted EDD shifts effective LMP by the same amount', () {
      final originalLmp = DateTime(2026, 1, 10);
      final originalEdd = PregnancyCalculator.calculateEDD(originalLmp);
      final adjustedEdd = originalEdd.add(const Duration(days: 14));
      final effectiveLmp = PregnancyCalculator.effectiveLmp(
        originalLmp,
        eddOverride: adjustedEdd,
      );

      expect(effectiveLmp, originalLmp.add(const Duration(days: 14)));
      expect(PregnancyCalculator.calculateEDD(effectiveLmp), adjustedEdd);
      expect(
        PregnancyCalculator.calculateGestationalDays(
          effectiveLmp,
          asOf: DateTime(2026, 4, 1),
        ),
        PregnancyCalculator.calculateGestationalDays(
              originalLmp,
              asOf: DateTime(2026, 4, 1),
            ) -
            14,
      );
    });

    test('normalizes EDD override time before deriving effective LMP', () {
      final effectiveLmp = PregnancyCalculator.effectiveLmp(
        DateTime(2026, 1, 10),
        eddOverride: DateTime(2026, 10, 17, 23, 59),
      );
      expect(effectiveLmp, DateTime(2026, 1, 10));
    });

    test('uses calendar dates and ignores time of day', () {
      final lmp = DateTime(2026, 11, 23, 23, 59);
      final asOf = DateTime(2026, 12, 5, 0, 1);
      expect(PregnancyCalculator.calculateGestationalDays(lmp, asOf: asOf), 12);
    });

    test('completed weeks and days use full-week convention', () {
      final cases = <int, Map<String, int>>{
        0: {'weeks': 0, 'days': 0},
        6: {'weeks': 0, 'days': 6},
        7: {'weeks': 1, 'days': 0},
        13: {'weeks': 1, 'days': 6},
        14: {'weeks': 2, 'days': 0},
        84: {'weeks': 12, 'days': 0},
        87: {'weeks': 12, 'days': 3},
        90: {'weeks': 12, 'days': 6},
        91: {'weeks': 13, 'days': 0},
        97: {'weeks': 13, 'days': 6},
        280: {'weeks': 40, 'days': 0},
      };

      for (final entry in cases.entries) {
        final lmp = today.subtract(Duration(days: entry.key));
        expect(
          PregnancyCalculator.getWeeksAndDays(lmp, asOf: today),
          entry.value,
          reason: 'At ${entry.key} gestational days',
        );
        expect(
          PregnancyCalculator.currentWeek(lmp, asOf: today),
          entry.value['weeks'],
        );
      }
    });

    test('guide week is the numbered week and is capped to 1–40', () {
      expect(PregnancyCalculator.currentGuideWeek(today, asOf: today), 1);
      expect(
        PregnancyCalculator.currentGuideWeek(
          today.subtract(const Duration(days: 87)),
          asOf: today,
        ),
        13,
      );
      expect(
        PregnancyCalculator.currentGuideWeek(
          today.subtract(const Duration(days: 280)),
          asOf: today,
        ),
        40,
      );
      expect(
        PregnancyCalculator.currentGuideWeek(
          today.subtract(const Duration(days: 287)),
          asOf: today,
        ),
        40,
      );
    });

    test('future LMP is safely represented as zero weeks and days', () {
      final futureLmp = today.add(const Duration(days: 3));
      expect(PregnancyCalculator.currentWeek(futureLmp, asOf: today), 0);
      expect(PregnancyCalculator.getWeeksAndDays(futureLmp, asOf: today), {
        'weeks': 0,
        'days': 0,
      });
      expect(PregnancyCalculator.currentGuideWeek(futureLmp, asOf: today), 1);
    });

    test('trimester boundaries use completed weeks', () {
      expect(PregnancyCalculator.currentTrimester(today, asOf: today), 1);
      expect(
        PregnancyCalculator.currentTrimester(
          today.subtract(const Duration(days: 13 * 7 + 6)),
          asOf: today,
        ),
        1,
      );
      expect(
        PregnancyCalculator.currentTrimester(
          today.subtract(const Duration(days: 14 * 7)),
          asOf: today,
        ),
        2,
      );
      expect(
        PregnancyCalculator.currentTrimester(
          today.subtract(const Duration(days: 28 * 7)),
          asOf: today,
        ),
        3,
      );
    });

    test('progress is clamped between zero and one', () {
      expect(PregnancyCalculator.progressPercentage(today, asOf: today), 0);
      expect(
        PregnancyCalculator.progressPercentage(
          today.subtract(const Duration(days: 280)),
          asOf: today,
        ),
        1,
      );
    });
  });
}
