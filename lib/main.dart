import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/database/hive_service.dart';
import 'core/notifications/notification_service.dart';
import 'core/widgets/pregnancy_home_widget_service.dart';

void main() {
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      await _startApplication();
    },
    (error, stack) {
      debugPrint('Uncaught application error: $error\n$stack');
    },
  );
}

Future<void> _startApplication() async {
  try {
    await HiveService.init();
  } catch (error, stackTrace) {
    debugPrint('Hive startup failed: $error\n$stackTrace');
    runApp(HiveStartupErrorApp(error: error));
    return;
  }

  // Notification initialization must not prevent access to locally saved data.
  try {
    await NotificationService.instance.initialize();
  } catch (error, stackTrace) {
    debugPrint('Notification initialization failed: $error\n$stackTrace');
  }

  runApp(const ProviderScope(child: MomAndBabyApp()));
  WidgetsBinding.instance.addPostFrameCallback((_) {
    NotificationService.instance.rescheduleAll();
    PregnancyHomeWidgetService.syncFromHive();
  });
}

class HiveStartupErrorApp extends StatelessWidget {
  const HiveStartupErrorApp({super.key, required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'মা ও শিশু',
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.storage_rounded, size: 48),
                  const SizedBox(height: 16),
                  const Text(
                    'অ্যাপের সংরক্ষিত তথ্য লোড করা যাচ্ছে না।',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'আপনার তথ্য মুছে ফেলা হয়নি। আবার চেষ্টা করুন।',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    error.toString(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: _startApplication,
                    icon: const Icon(Icons.refresh),
                    label: const Text('আবার চেষ্টা করুন'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
