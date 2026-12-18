import 'app/app.dart';
import 'app/startup/bootstrap.dart';
import 'core/theme/theme_controller.dart';
import 'data/local_storage_service.dart';
import 'providers/app_state_controller.dart';

Future<void> main() async {
  await Bootstrap.initialize();
  final themeController = ThemeController();
  await themeController.load();

  final storage = await LocalStorageService.create();
  final stateController = AppStateController(storage);
  await stateController.initialize();

  runApp(
    SurveyRaApp(
      themeController: themeController,
      stateController: stateController,
    ),
  );
}
