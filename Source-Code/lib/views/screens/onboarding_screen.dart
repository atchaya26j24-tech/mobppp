import 'package:dropora/core/routes/app_routes.dart';
import 'package:dropora/core/theme/app_spacing.dart';
import 'package:dropora/viewmodels/onboarding_viewmodel.dart';
import 'package:dropora/views/widgets/dropora_logo.dart';
import 'package:dropora/views/widgets/primary_button.dart';
import 'package:dropora/views/widgets/status_badge.dart';
import 'package:material_ui/material_ui.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.viewModel,
  });

  final OnboardingViewModel viewModel;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      initialPage: widget.viewModel.currentPage,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _finishOnboarding() {
    Navigator.of(context).pushReplacementNamed(AppRoutes.login);
  }

  Future<void> _goToPage(int index) async {
    widget.viewModel.setPage(index);
    await _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        return Scaffold(
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                children: [
                  Row(
                    children: [
                      const DroporaLogo(size: 36),
                      const Spacer(),
                      if (!vm.isLastPage)
                        TextButton(
                          onPressed: _finishOnboarding,
                          child: const Text('Skip'),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: vm.totalPages,
                      onPageChanged: vm.setPage,
                      itemBuilder: (context, index) {
                        final page = vm.pages[index];
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 132,
                              height: 132,
                              decoration: BoxDecoration(
                                color: scheme.primaryContainer,
                                borderRadius:
                                    BorderRadius.circular(AppRadius.lg * 1.5),
                              ),
                              child: Icon(
                                page.icon,
                                size: 60,
                                color: scheme.onPrimaryContainer,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xl),
                            StatusBadge(
                              label: page.badge,
                              tone: BadgeTone.info,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              page.title,
                              style: theme.textTheme.headlineMedium,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              page.description,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(vm.totalPages, (index) {
                      final isActive = index == vm.currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                        ),
                        height: 8,
                        width: isActive ? 24 : 8,
                        decoration: BoxDecoration(
                          color: isActive
                              ? scheme.primary
                              : scheme.outlineVariant,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Row(
                    children: [
                      if (!vm.isFirstPage) ...[
                        Expanded(
                          child: PrimaryButton(
                            label: 'Back',
                            variant: ButtonVariant.outlined,
                            onPressed: () => _goToPage(vm.currentPage - 1),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                      ],
                      Expanded(
                        child: PrimaryButton(
                          label: vm.isLastPage ? 'Get Started' : 'Next',
                          icon: vm.isLastPage
                              ? Icons.arrow_forward
                              : null,
                          onPressed: vm.isLastPage
                              ? _finishOnboarding
                              : () => _goToPage(vm.currentPage + 1),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
