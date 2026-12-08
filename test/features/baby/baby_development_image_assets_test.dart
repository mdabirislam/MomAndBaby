import 'package:flutter_test/flutter_test.dart';
import 'package:pregnancy_care/features/baby/presentation/widgets/baby_development_images.dart';

void main() {
  group('BabyDevelopmentImageAssets', () {
    test('uses the original foetus filenames, including white variants', () {
      expect(
        BabyDevelopmentImageAssets.foetus(1),
        'assets/images/baby/foetus/week-1-pregnancy-foetus.png',
      );
      expect(
        BabyDevelopmentImageAssets.foetus(3),
        'assets/images/baby/foetus/week-3-pregnancy-foetus-white.png',
      );
      expect(
        BabyDevelopmentImageAssets.foetus(20),
        'assets/images/baby/foetus/week-20-pregnancy-foetus-white.png',
      );
      expect(
        BabyDevelopmentImageAssets.foetus(21),
        'assets/images/baby/foetus/week-21-pregnancy-foetus.png',
      );
    });

    test('uses the exact mixed fetal and foetal development filenames', () {
      expect(
        BabyDevelopmentImageAssets.motherAndBaby(1),
        'assets/images/baby/foetal_development/week-1-pregnancy-fetal-development.png',
      );
      expect(
        BabyDevelopmentImageAssets.motherAndBaby(15),
        'assets/images/baby/foetal_development/week-15-pregnancy-fetal-development-1.png',
      );
      expect(
        BabyDevelopmentImageAssets.motherAndBaby(16),
        'assets/images/baby/foetal_development/week-16-pregnancy-foetal-development.png',
      );
      expect(
        BabyDevelopmentImageAssets.motherAndBaby(40),
        'assets/images/baby/foetal_development/week-40-pregnancy-foetal-development.png',
      );
    });

    test('clamps week numbers and identifies the first two dating weeks', () {
      expect(
        BabyDevelopmentImageAssets.foetus(0),
        BabyDevelopmentImageAssets.foetus(1),
      );
      expect(
        BabyDevelopmentImageAssets.motherAndBaby(41),
        BabyDevelopmentImageAssets.motherAndBaby(40),
      );
      expect(BabyDevelopmentImageAssets.isEarlyDatingWeek(1), isTrue);
      expect(BabyDevelopmentImageAssets.isEarlyDatingWeek(2), isTrue);
      expect(BabyDevelopmentImageAssets.isEarlyDatingWeek(3), isFalse);
    });
  });
}
