# IMPLEMENTATION_NOTES.md

## Architecture
- **Pattern:** Clean Feature-First Architecture.
- **State Management:** Riverpod.
- **Database:** Hive (Local, offline-first).
- **UI:** Flutter with Bengali typography (Hind Siliguri via Google Fonts).

## Folder Structure
```
lib/
  main.dart
  app.dart
  core/
    constants/
    theme/
    utils/
    services/
      pregnancy_calculator.dart
    database/
      hive_service.dart
  features/
    onboarding/
      presentation/
        onboarding_screen.dart
    dashboard/
      presentation/
        dashboard_screen.dart
      providers/
        dashboard_providers.dart
      widgets/
        dashboard_card.dart
    weekly_guide/
      domain/
        pregnancy_week.dart
      data/
        weekly_guide_repository.dart
      providers/
        weekly_guide_providers.dart
      presentation/
        weekly_guide_screen.dart
        weekly_guide_selector.dart
  shared/
    models/
      user_profile.dart
      daily_care.dart
      medicine.dart
      appointment.dart
      diary_entry.dart
      medical_record.dart
    providers/
      user_provider.dart
assets/
  data/
    pregnancy_weeks.json
```

## Key Logic & Calculations
- **Pregnancy Calculator:** LMP based (280 days standard), supports progress %, week/day Breakdown, Trimester boundaries (1-13, 14-26, 27+), and leap year date arithmetic.
- **Offline-First:** All user details stored locally in Hive boxes initialized via `HiveService`.
- **Weekly Guide Data:** Loaded via `rootBundle` from `assets/data/pregnancy_weeks.json` into typed `PregnancyWeek` models.

## Daily Care Notes
- Existing Hive type IDs are preserved: WaterLog=1, KickCount=2, SymptomLog=3; existing field indices are unchanged.
- DailyCareRepository reads and writes the existing waterBox, kickBox, and symptomBox.
- SymptomLogsNotifier exposes add/delete and sorted history; records contain symptom name, 1–5 subjective severity, timestamp, and optional note.
- Water tracking records user-entered amounts only; the UI intentionally does not prescribe a universal daily hydration target.
- Kick sessions are stored as personal observations only; the UI does not set a universal kick-count target and tells users to seek care if movement decreases.

## Unit Testing
- Unit tests written under `test/unit/pregnancy_calculator_test.dart` for calculations, boundaries, and leap years.

## Resuming Development
1. Run `flutter pub get`
2. Run `dart run build_runner build --delete-conflicting-outputs`
3. Run `flutter run`


## Weekly Guide Asset Loading
- `WeeklyGuideRepository` caches its in-flight and completed `Future<List<PregnancyWeek>>`; concurrent week requests share one JSON read/parse/validation pass. A failed load clears the cache so a later request can retry. The returned list is unmodifiable. The parser strips a leading UTF-8 BOM because `pregnancy_weeks.json` currently contains one.
- `weeklyGuideRepositoryProvider` is a Riverpod `Provider`, so the repository instance (and its cache) is shared by the app's provider container. `weeklyGuideProvider` remains a family provider for individual week lookups.
- Flutter's declared asset bundle currently includes only `assets/data/`, which exists and contains the FAQ and 40-week JSON. `assets/animations/` and `assets/images/` were declared but do not exist; `assets/icons/` contains duplicate logo copies and has no code references. These unused/missing directories are no longer bundled. Keep launcher icon source `assets/icon/logo.png` referenced by `flutter_launcher_icons`; it does not need to be in the runtime asset bundle unless app code loads it. Add new runtime asset directories to `pubspec.yaml` only when real files are added.

## Baby Development Visual Experience
- Added `features/baby/domain/baby_growth_info.dart` for broad, non-clinical stage labels and explanatory copy. Weeks 1–2 are explicitly described as the preconception portion of LMP-based dating; weeks 3–8 use an early-embryo stage; later weeks use broad fetal-development stages.
- Added `features/baby/presentation/widgets/baby_growth_illustration.dart`, a locally painted symbolic illustration. Its size changes gradually by week and its shape changes at broad stage boundaries. It is not anatomically exact and must always be labelled as symbolic/not to scale.
- The Baby tab uses `pregnancyProgressProvider` and the existing week-calculation rules; it does not add Hive fields, adapters, migrations, external image downloads, or new dependencies.
- `WeeklyGuideScreen` reuses the same illustration and stage copy so selecting a different week updates the visual consistently.
- Stage descriptions are general educational copy, not individualized fetal measurements or medical assessment.
