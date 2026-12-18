import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/data/local_storage_service.dart';
import '../../lib/data/seed_data.dart';
import '../../lib/providers/app_state_controller.dart';

void main() {
  late AppStateController controller;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final storage = await LocalStorageService.create();
    controller = AppStateController(storage);
  });

  test('initialize seeds and publishes data', () async {
    await controller.initialize();

    expect(controller.status, AppDataStatus.ready);
    expect(controller.isLoading, isFalse);
    expect(controller.surveys, hasLength(SeedData.surveys.length));
    expect(controller.responses, hasLength(SeedData.responses.length));
    expect(controller.feedback, hasLength(SeedData.feedback.length));
    expect(
      controller.coordinationTasks,
      hasLength(SeedData.coordinationTasks.length),
    );
  });

  test('selection notifies listeners and ignores invalid indexes', () async {
    await controller.initialize();
    var notifications = 0;
    controller.addListener(() => notifications++);

    controller.selectDestination(2);
    expect(controller.selectedIndex, 2);
    expect(notifications, 1);

    controller.selectDestination(2);
    controller.selectDestination(99);
    expect(controller.selectedIndex, 2);
    expect(notifications, 1);
  });

  test('mutations refresh the published state', () async {
    await controller.initialize();
    final survey = SeedData.surveys.first;

    await controller.deleteSurvey(survey.id);
    expect(controller.surveys, hasLength(SeedData.surveys.length - 1));

    await controller.saveSurvey(survey.copyWith(title: 'Updated locally'));
    expect(controller.surveys, hasLength(SeedData.surveys.length));
    expect(
      controller.surveys.firstWhere((item) => item.id == survey.id).title,
      'Updated locally',
    );
  });

  test('reset restores seeded data', () async {
    await controller.initialize();
    await controller.deleteSurvey(SeedData.surveys.first.id);
    expect(controller.surveys, hasLength(SeedData.surveys.length - 1));

    await controller.reset();
    expect(controller.surveys, hasLength(SeedData.surveys.length));
    expect(controller.isMutating, isFalse);
  });
}
