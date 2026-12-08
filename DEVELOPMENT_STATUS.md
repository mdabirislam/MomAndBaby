# DEVELOPMENT_STATUS.md

## Project Overview
**Project Name:** Mom & Baby (মা ও শিশু)
**Objective:** A private, offline-first pregnancy companion app in Bengali.
**Status:** Weekly Guide content update completed and locally validated; Baby Development visual experience implemented in a patch awaiting local validation.

## Completed Features
- [x] Project Initialization & Architecture Setup
- [x] Hive Database Setup & Model Generation
- [x] Pregnancy Calculation Engine (`PregnancyCalculator`)
- [x] Unit Tests for Calculation Engine
- [x] Onboarding Flow (LMP & User Profile)
- [x] Main Dashboard with Pregnancy Progress
- [x] Weekly Pregnancy Knowledge Base (JSON Data + Domain Models)
- [x] Weekly Guide Screen & Horizontal Week Selector UI
- [x] Daily Care: Water logging and kick-session logging (personal records only)
- [ ] Daily Care: Symptom diary with severity, notes, history, and delete (implemented; awaiting local verification)
- [x] Medicine List & Logging
- [x] Pregnancy Diary (Text entries)
- [x] Emergency Contacts Screen with Calling
- [x] Reusable Bengali UI Components & Theming

## In Progress
- [ ] Baby Development visual experience: local formatting, analyzer, test, and device review
- [ ] Phase 4 dashboard and baby-development polish

## Pending Features
- [ ] Medicine & Appointment Reminders (Local Notifications)
- [ ] App Lock / Biometric Security
- [ ] Backup & Restore (Encrypted JSON Export/Import)
- [ ] Home Screen Widget (Android AppWidget Integration)

## Known Bugs / Issues
- CLI commands (`flutter`, `dart`) time out in the current automated environment shell integration, but manually executing them in a local PowerShell window works fine.

## Last Completed Task
- Completed and locally validated the 40-week Weekly Guide content update. Latest user-reported checks: `flutter analyze` clean and `flutter test` +22 passed.

## Next Task
- Apply and validate the Baby Development visual experience patch. Daily Care and Backup & Restore are intentionally deferred by the user.


## Latest Maintenance Update — Weekly Guide Cache & Assets
- [x] Added repository-level Future caching so repeated/concurrent weekly lookups share one JSON load and validation pass. Failed loads clear the cache for retry; returned week list is immutable.
- [x] Added UTF-8 BOM handling for the current weekly JSON asset.
- [x] Added a regression test for shared cache reuse and week-object reuse.
- [x] Removed missing `assets/animations/` and `assets/images/` declarations and stopped bundling unused duplicate `assets/icons/` logos. Kept `assets/data/` and the separate launcher icon source.
- [x] User ran `flutter analyze` and `flutter test` after the 40-week content changes: no analyzer issues and all 22 tests passed.

## Baby Development Visual Experience — Initial Implementation
- [x] Replaced the Baby tab placeholder with a current-pregnancy overview, gestational age, trimester label, progress indicator, and direct link to the selected week's guide.
- [x] Added a locally drawn symbolic growth illustration that changes size by week and shape across broad developmental stages; no remote images or new dependencies are required.
- [x] Added trimester milestone shortcuts to weeks 8, 20, and 32.
- [x] Added the same illustration and stage explanation to the 1–40 Weekly Guide selector screen.
- [x] Added unit tests for stage boundaries and out-of-range week handling.
- [ ] Run `dart format`, `flutter analyze`, `flutter test`, and review the Baby tab on the Redmi Note 12. Flutter SDK is unavailable in this container, so local validation remains required.

## Current Next Task
- Verify the Baby Development visual patch locally and adjust any layout/visual issues found on device. After that, continue with the remaining Phase 4 dashboard and baby-development polish; do not start Backup & Restore unless requested.
