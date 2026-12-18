import '../data/repositories/response_repository_impl.dart';
import '../data/repositories/settings_repository_impl.dart';
import '../data/repositories/survey_repository_impl.dart';
import '../data/sync/sync_queue_service.dart';
import '../data/sync/sync_service.dart';

class AppProviders {
  const AppProviders._();

  static const SurveyRepositoryImpl surveyRepository = SurveyRepositoryImpl();
  static const ResponseRepositoryImpl responseRepository =
      ResponseRepositoryImpl();
  static const SettingsRepositoryImpl settingsRepository =
      SettingsRepositoryImpl();
  static const SyncService syncService = SyncService();
  static const SyncQueueService syncQueueService = SyncQueueService();
}
