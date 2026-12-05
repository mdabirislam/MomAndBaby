Mom & Baby — Hive widget-test setup fix

Purpose:
The widget test mounted MomAndBabyApp without initializing Hive. The
UserProfileNotifier therefore logged that profileBox was not open. This patch
initializes a temporary Hive directory and opens only the profileBox required
by the app-launch widget test.

Changed file:
- test/widget_test.dart

The test uses a temporary directory and closes Hive/deletes that temporary
folder after the test. It does not touch the app's real device data, production
Hive files, Hive model schema, type IDs, or stored user data.

Apply:
Extract this ZIP into the project root and overwrite test/widget_test.dart.
Then run:
  dart format test/widget_test.dart
  flutter analyze
  flutter test
