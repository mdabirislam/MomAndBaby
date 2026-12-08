Mom & Baby — Home Screen Widget data-reading fix

Why: Android shared_preferences stores Dart int values as Long. The widget was using getInt(), which can throw ClassCastException and prevent widget information from rendering.

Apply:
1. Replace the existing file:
   android/app/src/main/kotlin/com/example/pregnancy_care/PregnancyHomeWidgetProvider.kt
   with the same path in this patch.
2. Build/install the updated APK over the existing app. Do NOT uninstall the app and do NOT clear app data.
3. Open Mom & Baby once and allow a few seconds for the widget to refresh. If needed, remove the widget from the launcher and add it again.

No Hive data, profile, appointments, or other app files are changed.
