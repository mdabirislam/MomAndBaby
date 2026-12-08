import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../database/hive_service.dart';
import '../services/pregnancy_calculator.dart';
import '../../shared/models/appointment.dart';
import '../../shared/models/user_profile.dart';

/// Syncs the app's local pregnancy data to the Android home-screen widget.
/// Hive remains the source of truth; only a small display snapshot is shared.
class PregnancyHomeWidgetService {
  PregnancyHomeWidgetService._();

  static const MethodChannel _channel = MethodChannel(
    'com.example.pregnancy_care/pregnancy_widget',
  );

  static Future<void> syncFromHive() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final profileBox = HiveService.getBox<UserProfile>(
        HiveService.profileBoxName,
      );

      if (profileBox.isEmpty) {
        await preferences.setBool('widget_has_profile', false);
        await preferences.remove('widget_edd_year');
        await preferences.remove('widget_edd_month');
        await preferences.remove('widget_edd_day');
        await preferences.remove('widget_lmp_year');
        await preferences.remove('widget_lmp_month');
        await preferences.remove('widget_lmp_day');
        await preferences.remove('widget_appointments_json');
        await _refreshWidget();
        return;
      }

      final profile = profileBox.getAt(0);
      if (profile == null) {
        await preferences.setBool('widget_has_profile', false);
        await preferences.remove('widget_appointments_json');
        await _refreshWidget();
        return;
      }

      final effectiveLmp = PregnancyCalculator.effectiveLmp(
        profile.lmp,
        eddOverride: profile.eddOverride,
      );
      final dueDate =
          profile.eddOverride ?? PregnancyCalculator.calculateEDD(profile.lmp);

      await preferences.setBool('widget_has_profile', true);
      await preferences.setInt('widget_lmp_year', effectiveLmp.year);
      await preferences.setInt('widget_lmp_month', effectiveLmp.month);
      await preferences.setInt('widget_lmp_day', effectiveLmp.day);
      await preferences.setInt('widget_edd_year', dueDate.year);
      await preferences.setInt('widget_edd_month', dueDate.month);
      await preferences.setInt('widget_edd_day', dueDate.day);

      final appointmentBox = HiveService.getBox<Appointment>(
        HiveService.appointmentBoxName,
      );
      final now = DateTime.now();
      final upcoming =
          appointmentBox.values
              .where((item) => !item.isCompleted && item.dateTime.isAfter(now))
              .toList()
            ..sort((a, b) => a.dateTime.compareTo(b.dateTime));

      final appointmentSnapshot = upcoming
          .map(
            (item) => {
              'timestamp': item.dateTime.millisecondsSinceEpoch,
              'title': item.title,
            },
          )
          .toList();
      await preferences.setString(
        'widget_appointments_json',
        jsonEncode(appointmentSnapshot),
      );

      await _refreshWidget();
    } catch (error, stackTrace) {
      // A widget failure must never block the main app or affect Hive data.
      debugPrint('Pregnancy home widget sync failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  static Future<void> _refreshWidget() async {
    try {
      await _channel.invokeMethod<void>('updateWidget');
    } catch (error) {
      debugPrint('Pregnancy home widget refresh failed: $error');
    }
  }
}
