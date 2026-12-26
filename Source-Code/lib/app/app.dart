import 'package:material_ui/material_ui.dart';

import '../core/preferences/app_preferences.dart';
import '../core/widgets/surveyra_button.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/onboarding/splash_screen.dart';
import '../features/surveys/data/survey_store.dart';
import 'app_shell.dart';
import 'theme/app_theme.dart';

class SurveyraApp extends StatefulWidget {
  const SurveyraApp({super.key, this.preferences, this.surveyStore});

  final AppPreferences? preferences;
  final SurveyStore? surveyStore;

  @override
  State<SurveyraApp> createState() => _SurveyraAppState();
}

class _SurveyraAppState extends State<SurveyraApp> {
  late final AppPreferences _preferences;
  late final SurveyStore _surveyStore;
  late final bool _ownsSurveyStore;
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();
  bool _isLoading = true;
  bool _hasCompletedOnboarding = false;
  bool _startupFailed = false;
  ThemeMode _themeMode = ThemeMode.system;

  @override
  void initState() {
    super.initState();
    _preferences = widget.preferences ?? SharedAppPreferences();
    _ownsSurveyStore = widget.surveyStore == null;
    _surveyStore = widget.surveyStore ?? SurveyStore();
    _loadPreferences();
  }

  @override
  void dispose() {
    if (_ownsSurveyStore) _surveyStore.dispose();
    super.dispose();
  }

  Future<void> _loadPreferences() async {
    setState(() {
      _isLoading = true;
      _startupFailed = false;
    });

    try {
      final hasCompletedOnboarding = await _preferences
          .hasCompletedOnboarding();
      final themeMode = await _preferences.readThemeMode();
      await _surveyStore.load();

      if (!mounted) return;
      setState(() {
        _hasCompletedOnboarding = hasCompletedOnboarding;
        _themeMode = themeMode;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _startupFailed = true;
        _isLoading = false;
      });
    }
  }

  Future<void> _completeOnboarding() async {
    try {
      await _preferences.completeOnboarding();
      if (!mounted) return;
      setState(() => _hasCompletedOnboarding = true);
    } catch (_) {
      _messengerKey.currentState?.showSnackBar(
        const SnackBar(
          content: Text('Could not save onboarding preferences. Try again.'),
        ),
      );
    }
  }

  Future<void> _changeThemeMode(ThemeMode mode) async {
    final previous = _themeMode;
    setState(() => _themeMode = mode);
    try {
      await _preferences.saveThemeMode(mode);
    } catch (_) {
      if (!mounted) return;
      setState(() => _themeMode = previous);
      _messengerKey.currentState?.showSnackBar(
        const SnackBar(content: Text('Could not save your theme preference.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Surveyra',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: _messengerKey,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: _isLoading
          ? const SplashScreen()
          : _startupFailed
          ? _StartupErrorScreen(onRetry: _loadPreferences)
          : _hasCompletedOnboarding
          ? AppShell(
              themeMode: _themeMode,
              onThemeModeChanged: _changeThemeMode,
              surveyStore: _surveyStore,
            )
          : OnboardingScreen(onComplete: _completeOnboarding),
    );
  }
}

class _StartupErrorScreen extends StatelessWidget {
  const _StartupErrorScreen({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.storage_outlined, size: 40),
              const SizedBox(height: 16),
              Text(
                'Surveyra could not load your settings',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              const Text(
                'Check your device storage and try again.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              SurveyraButton(
                label: 'Try again',
                icon: Icons.refresh_rounded,
                onPressed: onRetry,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
