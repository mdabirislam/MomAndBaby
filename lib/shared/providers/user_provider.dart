import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/hive_service.dart';
import '../../core/widgets/pregnancy_home_widget_service.dart';
import '../../shared/models/user_profile.dart';

final userProfileProvider =
    StateNotifierProvider<UserProfileNotifier, UserProfile?>((ref) {
      return UserProfileNotifier();
    });

class UserProfileNotifier extends StateNotifier<UserProfile?> {
  UserProfileNotifier() : super(null) {
    _loadProfile();
  }

  bool _loadFailed = false;

  bool get loadFailed => _loadFailed;

  void retryLoad() {
    state = null;
    _loadProfile();
  }

  void _loadProfile() {
    _loadFailed = false;
    try {
      final box = HiveService.getBox<UserProfile>(HiveService.profileBoxName);
      if (box.isNotEmpty) {
        state = box.getAt(0);
      }
    } catch (error, stackTrace) {
      // Do not hide a storage failure: keep the app alive, but make it visible
      // in the debug log instead of silently treating it as a missing profile.
      _loadFailed = true;
      debugPrint('Unable to load saved user profile: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> saveProfile(UserProfile profile) async {
    if (_loadFailed) {
      throw StateError(
        'Cannot save a new profile until the existing profile is read successfully.',
      );
    }
    final box = HiveService.getBox<UserProfile>(HiveService.profileBoxName);
    if (box.isEmpty) {
      await box.add(profile);
    } else {
      await box.putAt(0, profile);
    }

    // Update in-memory state only after Hive confirms the write succeeded.
    state = profile;
    await PregnancyHomeWidgetService.syncFromHive();
  }
}
