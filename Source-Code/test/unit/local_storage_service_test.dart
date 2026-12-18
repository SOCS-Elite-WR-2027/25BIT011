import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../lib/data/local_storage_service.dart';
import '../../lib/data/seed_data.dart';
import '../../lib/models/local_preferences.dart';

void main() {
  late LocalStorageService service;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    service = await LocalStorageService.create();
  });

  test('seedIfEmpty populates every collection once', () async {
    await service.seedIfEmpty();

    expect(await service.readSurveys(), hasLength(SeedData.surveys.length));
    expect(await service.readResponses(), hasLength(SeedData.responses.length));
    expect(await service.readDrafts(), hasLength(SeedData.drafts.length));
    expect(
      await service.readAnnouncements(),
      hasLength(SeedData.announcements.length),
    );
    expect(await service.readFeedback(), hasLength(SeedData.feedback.length));
    expect(
      await service.readCoordinationTasks(),
      hasLength(SeedData.coordinationTasks.length),
    );
    expect(await service.readBookmarks(), hasLength(SeedData.bookmarks.length));

    final preferences = await service.readPreferences();
    expect(preferences.communityName, 'Riverside Ward');

    await service.saveSurvey(
      SeedData.surveys.first.copyWith(title: 'Locally edited survey'),
    );
    await service.seedIfEmpty();

    expect(
      (await service.readSurvey(SeedData.surveys.first.id))?.title,
      'Locally edited survey',
    );
  });

  test('survey CRUD creates, updates, reads, and deletes', () async {
    final survey = SeedData.surveys.first;
    await service.saveSurvey(survey);

    expect(await service.readSurvey(survey.id), isNotNull);
    expect(await service.readSurveys(), hasLength(1));

    await service.saveSurvey(survey.copyWith(title: 'Updated title'));
    expect((await service.readSurvey(survey.id))?.title, 'Updated title');

    await service.deleteSurvey(survey.id);
    expect(await service.readSurvey(survey.id), isNull);
    expect(await service.readSurveys(), isEmpty);
  });

  test('all remaining collections support CRUD', () async {
    await service.saveResponse(SeedData.responses.first);
    await service.saveDraft(SeedData.drafts.first);
    await service.saveAnnouncement(SeedData.announcements.first);
    await service.saveFeedbackItem(SeedData.feedback.first);
    await service.saveCoordinationTask(SeedData.coordinationTasks.first);
    await service.saveBookmark(SeedData.bookmarks.first);

    expect(await service.readResponses(), hasLength(1));
    expect(await service.readDrafts(), hasLength(1));
    expect(await service.readAnnouncements(), hasLength(1));
    expect(await service.readFeedback(), hasLength(1));
    expect(await service.readCoordinationTasks(), hasLength(1));
    expect(await service.readBookmarks(), hasLength(1));

    await service.deleteResponse(SeedData.responses.first.id);
    await service.deleteDraft(SeedData.drafts.first.id);
    await service.deleteAnnouncement(SeedData.announcements.first.id);
    await service.deleteFeedbackItem(SeedData.feedback.first.id);
    await service.deleteCoordinationTask(SeedData.coordinationTasks.first.id);
    await service.deleteBookmark(SeedData.bookmarks.first.id);

    expect(await service.readResponses(), isEmpty);
    expect(await service.readDrafts(), isEmpty);
    expect(await service.readAnnouncements(), isEmpty);
    expect(await service.readFeedback(), isEmpty);
    expect(await service.readCoordinationTasks(), isEmpty);
    expect(await service.readBookmarks(), isEmpty);
  });

  test('preferences are saved, read, and cleared', () async {
    final defaults = await service.readPreferences();
    expect(defaults.themeMode, 'system');

    final updated = defaults.copyWith(
      themeMode: 'dark',
      compactCards: true,
      lastSyncAt: null,
    );
    await service.savePreferences(updated);

    final stored = await service.readPreferences();
    expect(stored.themeMode, 'dark');
    expect(stored.compactCards, isTrue);
    expect(stored.lastSyncAt, isNull);

    await service.deletePreferences();
    expect(await service.readPreferences(), isA<LocalPreferences>());
    expect((await service.readPreferences()).themeMode, 'system');
  });

  test('resetToSeed restores a clean seeded store', () async {
    await service.saveSurvey(SeedData.surveys.first);
    await service.deleteSurvey(SeedData.surveys.first.id);
    await service.resetToSeed();

    expect(await service.readSurveys(), hasLength(SeedData.surveys.length));
  });
}
