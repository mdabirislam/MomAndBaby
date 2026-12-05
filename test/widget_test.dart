import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pregnancy_care/app.dart';
import 'package:pregnancy_care/core/database/hive_service.dart';
import 'package:pregnancy_care/shared/models/user_profile.dart';

void main() {
  late Directory hiveTestDirectory;

  setUp(() async {
    hiveTestDirectory = await Directory.systemTemp.createTemp(
      'mom_and_baby_widget_test_',
    );
    Hive.init(hiveTestDirectory.path);

    final adapter = UserProfileAdapter();
    if (!Hive.isAdapterRegistered(adapter.typeId)) {
      Hive.registerAdapter<UserProfile>(adapter);
    }
    await Hive.openBox<UserProfile>(HiveService.profileBoxName);
  });

  tearDown(() async {
    await Hive.close();
    if (await hiveTestDirectory.exists()) {
      await hiveTestDirectory.delete(recursive: true);
    }
  });

  testWidgets('Mom & Baby app launches successfully', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: MomAndBabyApp()));
    await tester.pump();

    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
