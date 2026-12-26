import 'package:material_ui/material_ui.dart';

import '../../core/widgets/surveyra_button.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onComplete});

  final VoidCallback onComplete;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  int _currentPage = 0;

  static const _pages = [
    _OnboardingPageData(
      icon: Icons.forum_outlined,
      title: 'Every voice matters',
      description: 'Bring neighbors into the conversation and make it easy for everyone to take part.',
    ),
    _OnboardingPageData(
      icon: Icons.fact_check_outlined,
      title: 'Ask with clarity',
      description: 'Create focused surveys with clear questions, useful choices, and room for ideas.',
    ),
    _OnboardingPageData(
      icon: Icons.insights_outlined,
      title: 'Decide together',
      description: 'Keep responses and results in one place so your community can learn and move forward.',
    ),
  ];

  bool get _isLastPage => _currentPage == _pages.length - 1;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _showPage(int page) {
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(Icons.poll_rounded, color: colors.primary),
                      const SizedBox(width: 9),
                      Text(
                        'Surveyra',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const Spacer(),
                      SurveyraButton(
                        style: SurveyraButtonStyle.text,
                        label: 'Skip',
                        onPressed: widget.onComplete,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: _pages.length,
                      onPageChanged: (page) {
                        setState(() => _currentPage = page);
                      },
                      itemBuilder: (context, index) {
                        final page = _pages[index];
                        return _OnboardingPage(data: page);
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_pages.length, (index) {
                      final isCurrent = index == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        width: isCurrent ? 26 : 8,
                        height: 8,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          color: isCurrent
                              ? colors.primary
                              : colors.outlineVariant,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 26),
                  Row(
                    children: [
                      if (_currentPage > 0)
                        SurveyraButton(
                          style: SurveyraButtonStyle.outlined,
                          label: 'Back',
                          icon: Icons.arrow_back_rounded,
                          onPressed: () => _showPage(_currentPage - 1),
                        )
                      else
                        const SizedBox(width: 88),
                      const Spacer(),
                      SurveyraButton(
                        label: _isLastPage ? 'Get started' : 'Next',
                        icon: Icons.arrow_forward_rounded,
                        onPressed: _isLastPage
                            ? widget.onComplete
                            : () => _showPage(_currentPage + 1),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingPageData {
  const _OnboardingPageData({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({required this.data});

  final _OnboardingPageData data;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final iconExtent = (constraints.maxHeight * 0.42)
            .clamp(100, 176)
            .toDouble();
        final titleGap = (constraints.maxHeight * 0.06)
            .clamp(14, 34)
            .toDouble();
        final descriptionGap = (constraints.maxHeight * 0.025)
            .clamp(8, 14)
            .toDouble();
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: iconExtent,
                height: iconExtent,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(iconExtent * 0.32),
                ),
                child: Icon(
                  data.icon,
                  size: iconExtent * 0.47,
                  color: colors.onPrimaryContainer,
                ),
              ),
              SizedBox(height: titleGap),
              Text(
                data.title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                ),
              ),
              SizedBox(height: descriptionGap),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Text(
                  data.description,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge
                      ?.copyWith(color: colors.onSurfaceVariant, height: 1.5),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
