import 'package:flutter_test/flutter_test.dart';
import 'package:pregnancy_care/features/baby/domain/baby_growth_info.dart';

void main() {
  group('BabyGrowthInfo.forWeek', () {
    test('identifies first two weeks as preconception dating period', () {
      final info = BabyGrowthInfo.forWeek(1);
      expect(info.illustrationStage, 0);
      expect(info.title, contains('প্রস্তুতি'));
    });

    test('maps weeks to the correct broad trimester stages', () {
      expect(BabyGrowthInfo.forWeek(8).illustrationStage, 1);
      expect(BabyGrowthInfo.forWeek(9).illustrationStage, 2);
      expect(BabyGrowthInfo.forWeek(14).illustrationStage, 3);
      expect(BabyGrowthInfo.forWeek(28).illustrationStage, 4);
      expect(BabyGrowthInfo.forWeek(40).trimester, 'তৃতীয় ত্রৈমাসিক');
    });

    test('clamps out-of-range weeks safely', () {
      expect(BabyGrowthInfo.forWeek(0).illustrationStage, 0);
      expect(BabyGrowthInfo.forWeek(41).illustrationStage, 4);
    });
  });
}
