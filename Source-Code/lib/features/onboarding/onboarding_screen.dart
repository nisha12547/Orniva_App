import 'package:material_ui/material_ui.dart';

import '../../core/design_system.dart';
import '../../core/storage/orniva_preferences.dart';
import '../shell/main_shell_screen.dart';
import '../splash/splash_screen.dart';

/// Editorial onboarding journey introducing **ORNIVA**'s three core pillars:
/// 1. Explore Traditional Jewellery
/// 2. Create Your Own Jewellery
/// 3. Discover Indian Heritage
///
/// Uses bundled high-resolution jewellery photographs, adapts gracefully
/// between portrait mobile and wide tablet/web viewports, and saves completion
/// locally via [OrnivaPreferences].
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
  double _pageOffset = 0.0;
  int _currentPage = 0;
  bool _isSaving = false;

  static const List<_OnboardingSlide> _slides = <_OnboardingSlide>[
    _OnboardingSlide(
      imageAsset: 'assets/images/onboarding_traditional.jpg',
      overline: '01 • SIGNATURE COLLECTIONS',
      title: 'Explore Traditional Jewellery',
      description:
          'Discover timeless Kundan chokers, uncut Polki sets, and handcrafted bridal classics.',
      badge: '22K BIS Gold',
      badgeIcon: OrnivaIcons.hallmark,
    ),
    _OnboardingSlide(
      imageAsset: 'assets/images/onboarding_custom.jpg',
      overline: '02 • BESPOKE ATELIER',
      title: 'Create Your Own Jewellery',
      description:
          'Shape every silhouette, gemstone, and golden finish with your personal vision.',
      badge: 'Custom Craft',
      badgeIcon: OrnivaIcons.sparkle,
    ),
    _OnboardingSlide(
      imageAsset: 'assets/images/onboarding_heritage.jpg',
      overline: '03 • ROYAL ARCHIVES',
      title: 'Discover Indian Heritage',
      description:
          'Celebrate centuries of temple gold, carved kadas, and heirloom artistry across India.',
      badge: 'Heritage Art',
      badgeIcon: OrnivaIcons.royal,
    ),
  ];

  bool get _isFirstPage => _currentPage == 0;
  bool get _isLastPage => _currentPage == _slides.length - 1;

  @override
  void initState() {
    super.initState();
    _pageController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_pageController.hasClients) return;
    setState(() {
      _pageOffset = _pageController.page ?? _currentPage.toDouble();
    });
  }

  Future<void> _completeOnboarding() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    await widget.preferences.setOnboardingCompleted(true);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      ornivaSilkRoute<void>(
        MainShellScreen(
          preferences: widget.preferences,
          isDarkMode: widget.isDarkMode,
          onToggleTheme: widget.onToggleTheme,
        ),
      ),
    );
  }

  void _goNext() {
    if (_isLastPage) {
      _completeOnboarding();
    } else {
      _pageController.nextPage(
        duration: OrnivaMotion.graceful,
        curve: OrnivaMotion.silkOut,
      );
    }
  }

  void _goBack() {
    if (_isFirstPage) return;
    _pageController.previousPage(
      duration: OrnivaMotion.graceful,
      curve: OrnivaMotion.silkOut,
    );
  }

  @override
  void dispose() {
    _pageController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          // Subtle warm ivory / espresso ambient wash
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: context.isDarkMode
                    ? const <Color>[
                        Color(0xFF1E150F),
                        OrnivaColors.darkScaffold,
                      ]
                    : const <Color>[
                        OrnivaColors.pureIvory,
                        OrnivaColors.ivory,
                        Color(0xFFF6EFE1),
                      ],
              ),
            ),
          ),

          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 700;

                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1120),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: isWide
                            ? OrnivaSpacing.xxxl
                            : OrnivaSpacing.xl,
                        vertical: OrnivaSpacing.md,
                      ),
                      child: Column(
                        children: <Widget>[
                          // Top header bar: back / wordmark / Skip
                          _HeaderBar(
                            showBack: !_isFirstPage,
                            showSkip: !_isLastPage,
                            onBack: _goBack,
                            onSkip: _completeOnboarding,
                          ),
                          SizedBox(
                            height: isWide
                                ? OrnivaSpacing.xl
                                : OrnivaSpacing.sm,
                          ),

                          // Responsive slide content
                          Expanded(
                            child: PageView.builder(
                              controller: _pageController,
                              physics: const BouncingScrollPhysics(),
                              itemCount: _slides.length,
                              onPageChanged: (index) =>
                                  setState(() => _currentPage = index),
                              itemBuilder: (context, index) {
                                final delta = (index - _pageOffset).clamp(
                                  -1.0,
                                  1.0,
                                );
                                final slide = _slides[index];
                                return isWide
                                    ? _WideSlideLayout(
                                        slide: slide,
                                        delta: delta,
                                        maxHeight: constraints.maxHeight,
                                      )
                                    : _CompactSlideLayout(
                                        slide: slide,
                                        delta: delta,
                                      );
                              },
                            ),
                          ),

                          const SizedBox(height: OrnivaSpacing.md),

                          // Progress indicator + Skip / Next / Get Started footer
                          _FooterControls(
                            count: _slides.length,
                            currentIndex: _currentPage,
                            isLastPage: _isLastPage,
                            isSaving: _isSaving,
                            isWide: isWide,
                            goldAccent: ext.goldAccent,
                            inactiveColor: ext.hairlineBorder,
                            onSkip: _completeOnboarding,
                            onNext: _goNext,
                            onGetStarted: _completeOnboarding,
                          ),
                          const SizedBox(height: OrnivaSpacing.xs),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderBar extends StatelessWidget {
  const _HeaderBar({
    required this.showBack,
    required this.showSkip,
    required this.onBack,
    required this.onSkip,
  });

  final bool showBack;
  final bool showSkip;
  final VoidCallback onBack;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46,
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 44,
            child: AnimatedOpacity(
              opacity: showBack ? 1.0 : 0.0,
              duration: OrnivaMotion.quick,
              child: IgnorePointer(
                ignoring: !showBack,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: OrnivaIconButton(
                    size: 38,
                    icon: OrnivaIcons.arrowBack,
                    onPressed: onBack,
                    tooltip: 'Previous slide',
                  ),
                ),
              ),
            ),
          ),
          const Expanded(
            child: Center(
              child: OrnivaBrandWordmark(fontSize: 19, showCrest: false),
            ),
          ),
          SizedBox(
            width: 64,
            child: AnimatedOpacity(
              opacity: showSkip ? 1.0 : 0.0,
              duration: OrnivaMotion.quick,
              child: IgnorePointer(
                ignoring: !showSkip,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: OrnivaTextButton(
                    label: 'Skip',
                    onPressed: onSkip,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactSlideLayout extends StatelessWidget {
  const _CompactSlideLayout({
    required this.slide,
    required this.delta,
  });

  final _OnboardingSlide slide;
  final double delta;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final photoHeight = (constraints.maxHeight * 0.62).clamp(180.0, 460.0);

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                SizedBox(
                  height: photoHeight,
                  width: double.infinity,
                  child: _EditorialPhotoFrame(
                    slide: slide,
                    delta: delta,
                  ),
                ),
                const SizedBox(height: OrnivaSpacing.xl),
                _SlideCopy(
                  slide: slide,
                  centered: true,
                  compact: constraints.maxHeight < 520,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _WideSlideLayout extends StatelessWidget {
  const _WideSlideLayout({
    required this.slide,
    required this.delta,
    required this.maxHeight,
  });

  final _OnboardingSlide slide;
  final double delta;
  final double maxHeight;

  @override
  Widget build(BuildContext context) {
    final photoHeight = (maxHeight * 0.72).clamp(280.0, 560.0);

    return Center(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(
            flex: 5,
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: photoHeight,
                  maxWidth: 440,
                ),
                child: AspectRatio(
                  aspectRatio: 3 / 4,
                  child: _EditorialPhotoFrame(
                    slide: slide,
                    delta: delta,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: OrnivaSpacing.section),
          Expanded(
            flex: 5,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: _SlideCopy(
                slide: slide,
                centered: false,
                compact: false,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Arched luxury gallery photo frame with champagne hairline border, subtle
/// swipe parallax, bottom tonal vignette, and hallmark badge overlay.
class _EditorialPhotoFrame extends StatelessWidget {
  const _EditorialPhotoFrame({
    required this.slide,
    required this.delta,
  });

  final _OnboardingSlide slide;
  final double delta;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final scale = 1.0 + (delta.abs() * 0.06);
    const archRadius = BorderRadius.vertical(
      top: Radius.circular(180),
      bottom: Radius.circular(OrnivaRadius.xl),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: OrnivaSpacing.xs),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: archRadius,
          boxShadow: OrnivaShadows.elevated(context),
        ),
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            borderRadius: archRadius,
            color: ext.cardSurface,
            border: Border.all(
              color: ext.goldAccent.withValues(alpha: 0.48),
              width: OrnivaBorder.thin,
            ),
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(174),
              bottom: Radius.circular(OrnivaRadius.lg),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                Transform.scale(
                  scale: scale,
                  child: Transform.translate(
                    offset: Offset(delta * 18, 0),
                    child: Image.asset(
                      slide.imageAsset,
                      fit: BoxFit.cover,
                      filterQuality: FilterQuality.medium,
                      errorBuilder: (context, error, stackTrace) {
                        return DecoratedBox(
                          decoration: BoxDecoration(gradient: ext.heroGradient),
                          child: Center(
                            child: OrnivaLogoEmblem(
                              size: 96,
                              color: ext.goldAccent,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                // Soft espresso bottom vignette for depth and pill readability
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 92,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: <Color>[
                          OrnivaColors.espresso.withValues(alpha: 0.0),
                          OrnivaColors.espresso.withValues(alpha: 0.56),
                        ],
                      ),
                    ),
                  ),
                ),

                // Delicate inner gold arch rim
                IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(174),
                        bottom: Radius.circular(OrnivaRadius.lg),
                      ),
                      border: Border.all(
                        color: OrnivaColors.champagneLight
                            .withValues(alpha: 0.35),
                        width: OrnivaBorder.hairline,
                      ),
                    ),
                  ),
                ),

                // Hallmark pill resting cleanly along the lower arch
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: OrnivaSpacing.md + 2,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: OrnivaColors.espresso.withValues(alpha: 0.72),
                        borderRadius: OrnivaRadius.chip,
                        border: Border.all(
                          color: OrnivaColors.champagneLight
                              .withValues(alpha: 0.45),
                          width: OrnivaBorder.hairline,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            slide.badgeIcon,
                            size: 12,
                            color: OrnivaColors.champagneLight,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            slide.badge.toUpperCase(),
                            style: OrnivaTypography.hallmark(
                              color: OrnivaColors.pureIvory,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SlideCopy extends StatelessWidget {
  const _SlideCopy({
    required this.slide,
    required this.centered,
    required this.compact,
  });

  final _OnboardingSlide slide;
  final bool centered;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final align = centered ? CrossAxisAlignment.center : CrossAxisAlignment.start;
    final textAlign = centered ? TextAlign.center : TextAlign.start;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: align,
      children: <Widget>[
        Text(
          slide.overline,
          textAlign: textAlign,
          style: OrnivaTypography.overline(color: ext.goldText),
        ),
        SizedBox(height: compact ? OrnivaSpacing.xs : OrnivaSpacing.sm),
        Text(
          slide.title,
          textAlign: textAlign,
          style: (compact
                  ? context.textTheme.headlineMedium
                  : context.textTheme.displaySmall)
              ?.copyWith(height: 1.12),
        ),
        SizedBox(
          width: centered ? 120 : 140,
          child: const OrnivaOrnamentalDivider(
            verticalPadding: OrnivaSpacing.md,
            motifSize: 4.5,
          ),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Text(
            slide.description,
            textAlign: textAlign,
            style: context.textTheme.bodyLarge?.copyWith(
              height: 1.5,
              color: ext.secondaryText,
            ),
          ),
        ),
      ],
    );
  }
}

class _FooterControls extends StatelessWidget {
  const _FooterControls({
    required this.count,
    required this.currentIndex,
    required this.isLastPage,
    required this.isSaving,
    required this.isWide,
    required this.goldAccent,
    required this.inactiveColor,
    required this.onSkip,
    required this.onNext,
    required this.onGetStarted,
  });

  final int count;
  final int currentIndex;
  final bool isLastPage;
  final bool isSaving;
  final bool isWide;
  final Color goldAccent;
  final Color inactiveColor;
  final VoidCallback onSkip;
  final VoidCallback onNext;
  final VoidCallback onGetStarted;

  @override
  Widget build(BuildContext context) {
    final indicators = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List<Widget>.generate(count, (index) {
        final active = index == currentIndex;
        return AnimatedContainer(
          duration: OrnivaMotion.standard,
          curve: OrnivaMotion.silkOut,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: active ? 28 : 8,
          height: 6,
          decoration: BoxDecoration(
            color: active ? goldAccent : inactiveColor,
            borderRadius: OrnivaRadius.chip,
          ),
        );
      }),
    );

    final actionButton = isLastPage
        ? OrnivaGoldButton(
            label: 'Get Started',
            trailingIcon: OrnivaIcons.arrowRight,
            isLoading: isSaving,
            expand: !isWide,
            onPressed: onGetStarted,
          )
        : OrnivaPrimaryButton(
            label: 'Next',
            trailingIcon: OrnivaIcons.arrowRight,
            expand: !isWide,
            onPressed: onNext,
          );

    if (isWide) {
      return Row(
        children: <Widget>[
          indicators,
          const Spacer(),
          if (!isLastPage) ...<Widget>[
            OrnivaSecondaryButton(
              label: 'Skip',
              expand: false,
              onPressed: onSkip,
            ),
            const SizedBox(width: OrnivaSpacing.md),
          ],
          SizedBox(
            width: 220,
            child: actionButton,
          ),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        indicators,
        const SizedBox(height: OrnivaSpacing.lg),
        actionButton,
      ],
    );
  }
}

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.imageAsset,
    required this.overline,
    required this.title,
    required this.description,
    required this.badge,
    required this.badgeIcon,
  });

  final String imageAsset;
  final String overline;
  final String title;
  final String description;
  final String badge;
  final IconData badgeIcon;
}
