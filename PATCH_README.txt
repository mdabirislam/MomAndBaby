Mom & Baby — Weekly Guide Cache & Asset Configuration Patch

Files included:
- lib/features/weekly_guide/data/weekly_guide_repository.dart
- test/weekly_guide_data_test.dart
- pubspec.yaml
- DEVELOPMENT_STATUS.md
- IMPLEMENTATION_NOTES.md

Changes:
1. WeeklyGuideRepository now shares one in-flight/completed Future per repository instance.
2. Concurrent and repeated week requests reuse the same parsed and validated 40-week dataset.
3. The loader strips the leading UTF-8 BOM currently present in pregnancy_weeks.json before JSON decoding.
4. A failed asset load clears the cached Future so a later request can retry.
5. The returned week list is unmodifiable.
6. Added a regression test for Future reuse and week-object reuse.
7. pubspec.yaml now declares only the existing, used runtime asset directory (assets/data/). Missing animations/images directories and an unused duplicate-logo directory are no longer declared as runtime assets. The launcher icon source remains configured separately at assets/icon/logo.png.
8. Updated project status and implementation notes.

Apply:
- Extract this ZIP into the Flutter project root, preserving folder paths and allowing file replacement.
- Then run in PowerShell:
    dart format lib/features/weekly_guide/data/weekly_guide_repository.dart test/weekly_guide_data_test.dart
    flutter pub get
    flutter analyze
    flutter test

Verification performed in this environment:
- Both bundled JSON files parse successfully (UTF-8 BOM handled).
- pregnancy_weeks.json contains exactly weeks 1 through 40, with no duplicates.
- Every asset directory still declared in pubspec.yaml exists.
- No Dart source references the removed runtime asset directories.

Not performed:
- dart format, flutter analyze, flutter test, APK build, or device run; Flutter/Dart SDK is not available in this analysis container. Please run the commands above locally and share any errors.
