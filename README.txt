Mom & Baby — EDD Override Consistency Patch

Apply this patch over the current project root (the project already includes the original source ZIP and the Week Calculation patch).

Files included:
- lib/core/services/pregnancy_calculator.dart
- lib/features/dashboard/providers/dashboard_providers.dart
- lib/features/planner/presentation/screens/planner_screen.dart
- test/unit/pregnancy_calculator_test.dart

What changed:
1. Added PregnancyCalculator.effectiveLmp(). If a clinician-adjusted EDD exists, it derives the LMP-equivalent date as EDD minus 280 days. The original LMP stored in Hive is not changed.
2. Dashboard pregnancy progress now uses that effective date for completed weeks/days, guide week, progress percentage and remaining days.
3. Planner pregnancy timeline now uses the same effective date, so its gestational age, milestones and EDD stay aligned with Dashboard.
4. Added tests for no override, adjusted EDD, and date normalization.

Assumption:
eddOverride represents a clinician-adjusted due date based on pregnancy dating. The app derives an equivalent LMP using the standard 280-day convention. This is a date-calculation consistency rule, not a medical redating decision; the clinician's EDD should be the value entered.

After applying:
 dart format lib/core/services/pregnancy_calculator.dart lib/features/dashboard/providers/dashboard_providers.dart lib/features/planner/presentation/screens/planner_screen.dart test/unit/pregnancy_calculator_test.dart
 flutter analyze
 flutter test

No Hive schema, stored profile field, or user data is modified.
