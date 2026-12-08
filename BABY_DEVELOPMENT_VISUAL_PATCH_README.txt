Mom & Baby — Baby Development Visual Experience patch

Files included:
- lib/features/navigation/presentation/app_shell.dart
- lib/features/baby/domain/baby_growth_info.dart
- lib/features/baby/presentation/widgets/baby_growth_illustration.dart
- lib/features/weekly_guide/presentation/weekly_guide_screen.dart
- test/features/baby/baby_growth_info_test.dart
- DEVELOPMENT_STATUS.md
- IMPLEMENTATION_NOTES.md

What changes:
- Replaces the placeholder Baby tab with a pregnancy-stage overview and weekly guide shortcuts.
- Adds an offline symbolic illustration whose size changes by week and whose form changes across broad developmental stages.
- Reuses the illustration in Weekly Guide so the selected week updates the visual.
- Adds unit tests for stage mapping.

No Hive schema, stored user data, pregnancy calculations, or dependencies are changed.

The illustration is symbolic and not anatomically exact or to scale. It must not be used to assess actual fetal size or health.

Apply by extracting this ZIP into the Flutter project root and allowing the listed files to overwrite. Then run:
  dart format lib/features/navigation/presentation/app_shell.dart lib/features/baby lib/features/weekly_guide/presentation/weekly_guide_screen.dart test/features/baby/baby_growth_info_test.dart
  flutter analyze
  flutter test

The patch was reviewed statically only. Flutter/Dart SDK was unavailable in the generation environment; local commands above are required.
