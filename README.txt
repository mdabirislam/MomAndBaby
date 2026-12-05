Mom & Baby — Hive Data Safety compile fix

This is a corrective patch for the Hive Data Safety patch.

Changed file:
  lib/core/database/hive_service.dart

Why:
Dart inferred the heterogeneous adapter list as List<Object>, so adapter.typeId
and Hive.registerAdapter(adapter) did not type-check. This patch registers each
adapter through a generic helper with an explicit model type. No Hive box names,
model fields, typeIds, stored data, or migrations are changed.

Apply:
1. Keep your current project and local data.
2. Extract this ZIP into the project root and overwrite the file.
3. Run:
   dart format lib/core/database/hive_service.dart
   flutter analyze
   flutter test

Do not uninstall the app or clear application data.
