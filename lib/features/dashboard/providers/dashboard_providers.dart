import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/providers/user_provider.dart';
import '../../../core/services/pregnancy_calculator.dart';

final pregnancyProgressProvider = Provider<Map<String, dynamic>>((ref) {
  final profile = ref.watch(userProfileProvider);
  if (profile == null) return {};

  final lmp = PregnancyCalculator.effectiveLmp(
    profile.lmp,
    eddOverride: profile.eddOverride,
  );
  final today = DateTime.now();
  final age = PregnancyCalculator.getWeeksAndDays(lmp, asOf: today);
  return {
    // 'week' is the numbered week used to select the 1–40 week guide.
    'week': PregnancyCalculator.currentGuideWeek(lmp, asOf: today),
    // 'weeks' and 'day' are completed gestational weeks + remaining days.
    'weeks': age['weeks']!,
    'day': age['days']!,
    'progress': PregnancyCalculator.progressPercentage(lmp, asOf: today),
    'remainingDays': PregnancyCalculator.remainingDays(lmp, asOf: today),
  };
});
