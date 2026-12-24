import 'package:material_ui/material_ui.dart';

import '../core/preferences/app_preferences.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/onboarding/splash_screen.dart';
import 'app_shell.dart';
import 'theme/app_theme.dart';

class SurveyraApp extends StatefulWidget {
  const SurveyraApp({super.key, this.preferences});

  final AppPreferences? preferences;

  @override
  State<SurveyraApp> createState() => _SurveyraAppState();
}

class _SurveyraAppState extends State<SurveyraApp> {
  late final AppPreferences _preferences;
  bool _isLoading = true;
  bool _hasCompletedOnboarding = false;
  bool _startupFailed = false;
  ThemeMode _themeMode = ThemeMode.system;

  @override
  void initState() {
    super.initState();
    _preferences = widget.preferences ?? SharedAppPreferences();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    setState(() {
      _isLoading = true;
      _startupFailed = false;
    });

    try {
      final hasCompletedOnboarding =
          await _preferences.hasCompletedOnboarding();
      final themeMode = await _preferences.readThemeMode();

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
    await _preferences.completeOnboarding();
    if (!mounted) return;
    setState(() => _hasCompletedOnboarding = true);
  }

  Future<void> _changeThemeMode(ThemeMode mode) async {
    setState(() => _themeMode = mode);
    await _preferences.saveThemeMode(mode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Surveyra',
      debugShowCheckedModeBanner: false,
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
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Try again'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
