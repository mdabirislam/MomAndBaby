import 'package:hive_flutter/hive_flutter.dart';

import '../../shared/models/user_profile.dart';
import '../../shared/models/daily_care.dart';
import '../../shared/models/medicine.dart';
import '../../shared/models/appointment.dart';
import '../../shared/models/diary_entry.dart';
import '../../shared/models/medical_record.dart';
import '../../shared/models/planner_task.dart';
import '../../shared/models/companion_note.dart';

class HiveService {
  static const String profileBoxName = 'profileBox';
  static const String waterBoxName = 'waterBox';
  static const String kickBoxName = 'kickBox';
  static const String symptomBoxName = 'symptomBox';
  static const String medicineBoxName = 'medicineBox';
  static const String medicineLogBoxName = 'medicineLogBox';
  static const String appointmentBoxName = 'appointmentBox';
  static const String diaryBoxName = 'diaryBox';
  static const String medicalRecordBoxName = 'medicalRecordBox';
  static const String plannerTaskBoxName = 'plannerTaskBox';
  static const String companionNoteBoxName = 'companionNoteBox';

  static Future<void>? _initialization;

  /// Initializes Hive once. A failed initialization can be retried.
  /// Existing boxes and stored data are never deleted or recreated here.
  static Future<void> init() async {
    final existingInitialization = _initialization;
    if (existingInitialization != null) {
      return existingInitialization;
    }

    final initialization = _initialize();
    _initialization = initialization;
    try {
      await initialization;
    } catch (_) {
      _initialization = null;
      rethrow;
    }
  }

  static Future<void> _initialize() async {
    await Hive.initFlutter();

    // Register adapters only when they are not already registered.
    // Keep each adapter's generic type explicit; a heterogeneous inferred
    // list is treated as List<Object> by Dart and cannot expose typeId.
    _registerAdapter<UserProfile>(UserProfileAdapter());
    _registerAdapter<WaterLog>(WaterLogAdapter());
    _registerAdapter<KickCount>(KickCountAdapter());
    _registerAdapter<SymptomLog>(SymptomLogAdapter());
    _registerAdapter<Medicine>(MedicineAdapter());
    _registerAdapter<MedicineLog>(MedicineLogAdapter());
    _registerAdapter<Appointment>(AppointmentAdapter());
    _registerAdapter<DiaryEntry>(DiaryEntryAdapter());
    _registerAdapter<MedicalRecord>(MedicalRecordAdapter());
    _registerAdapter<PlannerTask>(PlannerTaskAdapter());
    _registerAdapter<CompanionNote>(CompanionNoteAdapter());

    // Reuse open boxes on a retry; never clear a box after an error.
    await Future.wait([
      _openBox<UserProfile>(profileBoxName),
      _openBox<WaterLog>(waterBoxName),
      _openBox<KickCount>(kickBoxName),
      _openBox<SymptomLog>(symptomBoxName),
      _openBox<Medicine>(medicineBoxName),
      _openBox<MedicineLog>(medicineLogBoxName),
      _openBox<Appointment>(appointmentBoxName),
      _openBox<DiaryEntry>(diaryBoxName),
      _openBox<MedicalRecord>(medicalRecordBoxName),
      _openBox<PlannerTask>(plannerTaskBoxName),
      _openBox<CompanionNote>(companionNoteBoxName),
    ]);
  }

  static void _registerAdapter<T>(TypeAdapter<T> adapter) {
    if (!Hive.isAdapterRegistered(adapter.typeId)) {
      Hive.registerAdapter<T>(adapter);
    }
  }

  static Future<Box<T>> _openBox<T>(String name) {
    if (Hive.isBoxOpen(name)) {
      return Future.value(Hive.box<T>(name));
    }
    return Hive.openBox<T>(name);
  }

  static Box<T> getBox<T>(String name) {
    if (!Hive.isBoxOpen(name)) {
      throw StateError(
        'Hive box "$name" is not open. Ensure HiveService.init() completes first.',
      );
    }
    return Hive.box<T>(name);
  }
}
