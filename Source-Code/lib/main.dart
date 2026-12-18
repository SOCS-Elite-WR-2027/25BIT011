import 'app/app.dart';
import 'app/startup/bootstrap.dart';

Future<void> main() async {
  await Bootstrap.initialize();
  runApp(const SurveyRaApp());
}
