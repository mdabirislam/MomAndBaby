Mom & Baby — Medical Artist Baby Image Integration Patch

Apply this patch to the project from MomAndBaby-main (17).zip.
Extract the patch into the project root and allow it to overwrite the listed files.

Changes:
- Adds a reusable BabyDevelopmentImages widget for the 40 original foetus PNGs and 40 mother-and-baby PNGs.
- Preserves every original filename exactly, including the -white, fetal/foetal spelling, and week-15 -1 variants.
- Displays the same numbered illustration as the app's existing LMP-based guide week. It does NOT alter pregnancy calculation or week numbering.
- Adds an explanatory note for weeks 1–2: under LMP dating, these weeks are generally before embryo formation; the illustrations are shown as developmental context.
- Replaces the old symbolic illustration in Baby tab and Weekly Guide.
- Adds asset directories to pubspec.yaml and unit tests for filename mapping.

After applying:
1. Run: flutter pub get
2. Run: dart format lib/features/baby/presentation/widgets/baby_development_images.dart lib/features/navigation/presentation/app_shell.dart lib/features/weekly_guide/presentation/weekly_guide_screen.dart test/features/baby/baby_development_image_assets_test.dart
3. Run: flutter analyze
4. Run: flutter test

No Hive schema/data, notifications, pregnancy calculator, or existing weekly JSON data is modified.
