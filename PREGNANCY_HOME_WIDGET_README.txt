Mom & Baby — Android Home Screen Widget (4×2)

What it shows
- Current baby illustration, selected from the existing 40-week foetus image set.
- Approximate completed 28-day pregnancy months + remaining days.
- Exact completed gestational weeks + days.
- Estimated due date (uses the clinician-adjusted EDD when one is saved).
- The next unfinished future doctor appointment, when one exists.

Data and privacy
- Hive remains the source of truth. The app copies only the date and appointment snapshot needed by the Android widget into the app's existing SharedPreferences storage.
- No account, server, internet access, new database, or new Flutter dependency is used.
- The widget recalculates gestational age through Android's periodic widget update. Profile and appointment changes refresh it immediately.
- Tapping the widget opens Mom & Baby.

Validation
1. Run `dart format lib/core/widgets/pregnancy_home_widget_service.dart lib/main.dart lib/shared/providers/user_provider.dart lib/features/appointments/presentation/screens/appointment_list_screen.dart`.
2. Run `flutter analyze`.
3. Run `flutter test`.
4. Run `flutter build apk --release` to compile and validate the Android Kotlin/XML widget implementation.

Install and add
- Install the new APK over the existing app. Do not uninstall the app or clear its data.
- On the launcher, long-press an empty area → Widgets → মা ও শিশু → add the 4×2 widget.

Notes
- Android home-screen widgets need native Android layout and an AppWidgetProvider; the patch therefore includes Kotlin and XML alongside Flutter code.
- The month display uses approximate 28-day months. Weeks + days is the more precise gestational-age representation.
- The Android provider requests 4 columns × 2 rows and allows resizing. Exact cell spacing can vary slightly by launcher/device.
