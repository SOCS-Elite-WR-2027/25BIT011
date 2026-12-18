import 'app/app.dart';
import 'app/startup/bootstrap.dart';
import 'core/theme/theme_controller.dart';

Future<void> main() async {
  await Bootstrap.initialize();
  final themeController = ThemeController();
  await themeController.load();
  runApp(SurveyRaApp(themeController: themeController));
}
