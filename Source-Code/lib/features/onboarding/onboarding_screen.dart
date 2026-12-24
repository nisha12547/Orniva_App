import 'package:material_ui/material_ui.dart';

import '../../core/design_system.dart';
import '../../core/storage/orniva_preferences.dart';
import '../home/home_screen.dart';
import '../splash/splash_screen.dart';

/// Refined luxury onboarding journey shown once to first-time **ORNIVA** users.
///
/// Completing or skipping persists the flag locally via [OrnivaPreferences] so
/// returning users go directly from the animated splash screen to [HomeScreen].
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.preferences,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  final OrnivaPreferences preferences;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _isSaving = false;

  static const List<_OnboardingSlide> _slides = <_OnboardingSlide>[
    _OnboardingSlide(
      overline: '01 • HERITAGE ARTISTRY',
      title: 'Timeless Indian Craft',
      description:
          'Discover heirloom Kundan, uncut Polki, and sculptural gold creations shaped by master karigars.',
      icon: OrnivaIcons.sparkle,
      badge: 'HANDCRAFTED',
    ),
    _OnboardingSlide(
      overline: '02 • ASSURED PURITY',
      title: 'Hallmarked & Certified',
      description:
          'Every piece carries authentic BIS 916 hallmarking and transparent craftsmanship details.',
      icon: OrnivaIcons.certificate,
      badge: 'BIS 916 GOLD',
    ),
    _OnboardingSlide(
      overline: '03 • PRIVATE CURATION',
      title: 'Your Jewellery Box',
      description:
          'Curate bridal trousseaus, save favourites, and explore signature edits seamlessly offline.',
      icon: OrnivaIcons.royal,
      badge: 'ORNIVA MAISON',
    ),
  ];

  bool get _isLastPage => _currentPage == _slides.length - 1;

  Future<void> _completeOnboarding() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    await widget.preferences.setOnboardingCompleted(true);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      ornivaSilkRoute<void>(
        HomeScreen(
          preferences: widget.preferences,
          isDarkMode: widget.isDarkMode,
          onToggleTheme: widget.onToggleTheme,
        ),
      ),
    );
  }

  void _onPrimaryAction() {
    if (_isLastPage) {
      _completeOnboarding();
    } else {
      _pageController.nextPage(
        duration: OrnivaMotion.graceful,
        curve: OrnivaMotion.silkOut,
      );
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: OrnivaSpacing.xl,
            vertical: OrnivaSpacing.lg,
          ),
          child: Column(
            children: <Widget>[
              // Header with wordmark & skip action
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  const OrnivaBrandWordmark(fontSize: 19, showCrest: false),
                  AnimatedOpacity(
                    opacity: _isLastPage ? 0.0 : 1.0,
                    duration: OrnivaMotion.quick,
                    child: IgnorePointer(
                      ignoring: _isLastPage,
                      child: OrnivaTextButton(
                        label: 'Skip',
                        onPressed: _completeOnboarding,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: OrnivaSpacing.lg),

              // Editorial slide deck
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  onPageChanged: (index) =>
                      setState(() => _currentPage = index),
                  itemBuilder: (context, index) {
                    final slide = _slides[index];
                    return Center(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(
                          horizontal: OrnivaSpacing.xs,
                          vertical: OrnivaSpacing.sm,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            // Sculpted framed visual medallion
                            Container(
                              width: 196,
                              height: 196,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: ext.heroGradient,
                                border: Border.all(
                                  color: ext.goldAccent.withValues(alpha: 0.42),
                                  width: OrnivaBorder.thin,
                                ),
                                boxShadow: OrnivaShadows.elevated(context),
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: <Widget>[
                                  Container(
                                    width: 164,
                                    height: 164,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: ext.goldAccent
                                            .withValues(alpha: 0.22),
                                        width: OrnivaBorder.hairline,
                                      ),
                                    ),
                                  ),
                                  OrnivaLogoEmblem(
                                    size: 112,
                                    color:
                                        ext.goldAccent.withValues(alpha: 0.28),
                                  ),
                                  Icon(
                                    slide.icon,
                                    size: 40,
                                    color: ext.goldText,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: OrnivaSpacing.xxl),
                            OrnivaBadge(
                              label: slide.badge,
                              icon: OrnivaIcons.hallmark,
                            ),
                            const SizedBox(height: OrnivaSpacing.md),
                            Text(
                              slide.overline,
                              style:
                                  OrnivaTypography.overline(color: ext.goldText),
                            ),
                            const SizedBox(height: OrnivaSpacing.sm),
                            Text(
                              slide.title,
                              textAlign: TextAlign.center,
                              style: context.textTheme.displaySmall,
                            ),
                            const SizedBox(height: OrnivaSpacing.md),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 320),
                              child: Text(
                                slide.description,
                                textAlign: TextAlign.center,
                                style: context.textTheme.bodyLarge,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Animated champagne pill indicators
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List<Widget>.generate(_slides.length, (index) {
                  final active = index == _currentPage;
                  return AnimatedContainer(
                    duration: OrnivaMotion.standard,
                    curve: OrnivaMotion.silkOut,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: active ? 28 : 8,
                    height: 6,
                    decoration: BoxDecoration(
                      color: active ? ext.goldAccent : ext.hairlineBorder,
                      borderRadius: OrnivaRadius.chip,
                    ),
                  );
                }),
              ),
              const SizedBox(height: OrnivaSpacing.xxl),

              // Primary progression CTA
              OrnivaPrimaryButton(
                label: _isLastPage ? 'Begin Your Journey' : 'Continue',
                trailingIcon: OrnivaIcons.arrowRight,
                isLoading: _isSaving,
                onPressed: _onPrimaryAction,
              ),
              const SizedBox(height: OrnivaSpacing.sm),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.overline,
    required this.title,
    required this.description,
    required this.icon,
    required this.badge,
  });

  final String overline;
  final String title;
  final String description;
  final IconData icon;
  final String badge;
}
