import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/design_system.dart';
import '../../core/storage/orniva_preferences.dart';
import '../shell/main_shell_screen.dart';
import '../onboarding/onboarding_screen.dart';

/// Builds a calm luxury silk fade-and-scale route transition.
Route<T> ornivaSilkRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: OrnivaMotion.editorial,
    reverseTransitionDuration: OrnivaMotion.standard,
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: OrnivaMotion.silkOut,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 1.03, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Choreographed luxury animated splash screen for **ORNIVA**.
///
/// Features a deep velvet-espresso jewellery backdrop with delicate jaali
/// lattice geometry, expanding champagne halo rings, self-drawing metallic
/// emblem, shimmering gold wordmark reveal, and automatic local routing to
/// onboarding (new users) or home (returning users).
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.preferences,
    required this.isDarkMode,
    required this.onToggleTheme,
    this.displayDuration = const Duration(milliseconds: 2500),
  });

  final OrnivaPreferences preferences;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final Duration displayDuration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _introController;
  late final AnimationController _shimmerController;
  late final Animation<double> _emblemDraw;
  late final Animation<double> _emblemScale;
  late final Animation<double> _haloScale;
  late final Animation<double> _haloOpacity;
  late final Animation<double> _wordmarkFade;
  late final Animation<Offset> _wordmarkSlide;
  late final Animation<double> _dividerExpand;
  late final Animation<double> _taglineFade;
  late final Animation<double> _progressLine;

  Timer? _navigationTimer;
  Future<bool>? _onboardingFuture;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();

    // Read onboarding flag concurrently with the intro animation.
    _onboardingFuture = widget.preferences.isOnboardingCompleted();

    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1950),
    );

    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();

    _emblemDraw = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.05, 0.62, curve: OrnivaMotion.silkOut),
    );

    _emblemScale = Tween<double>(begin: 0.84, end: 1.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.0, 0.58, curve: OrnivaMotion.silkOut),
      ),
    );

    _haloScale = Tween<double>(begin: 0.72, end: 1.08).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.0, 0.78, curve: Curves.easeOutCubic),
      ),
    );

    _haloOpacity = TweenSequence<double>(<TweenSequenceItem<double>>[
      TweenSequenceItem<double>(
        tween: Tween<double>(
          begin: 0.0,
          end: 0.55,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 45,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(
          begin: 0.55,
          end: 0.24,
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 55,
      ),
    ]).animate(_introController);

    _wordmarkFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.36, 0.78, curve: OrnivaMotion.silkOut),
    );

    _wordmarkSlide =
        Tween<Offset>(begin: const Offset(0, 0.28), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _introController,
            curve: const Interval(0.36, 0.78, curve: OrnivaMotion.silkOut),
          ),
        );

    _dividerExpand = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.52, 0.88, curve: OrnivaMotion.silkOut),
    );

    _taglineFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.66, 1.0, curve: Curves.easeOut),
    );

    _progressLine = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.15, 1.0, curve: Curves.easeInOutCubic),
    );

    _introController.forward();
    _navigationTimer = Timer(widget.displayDuration, _navigateNext);
  }

  Future<void> _navigateNext() async {
    if (_hasNavigated || !mounted) return;
    _hasNavigated = true;

    final completed = await (_onboardingFuture ?? Future<bool>.value(false));
    if (!mounted) return;

    final destination = completed
        ? MainShellScreen(
            preferences: widget.preferences,
            isDarkMode: widget.isDarkMode,
            onToggleTheme: widget.onToggleTheme,
          )
        : OnboardingScreen(
            preferences: widget.preferences,
            isDarkMode: widget.isDarkMode,
            onToggleTheme: widget.onToggleTheme,
          );

    Navigator.of(context).pushReplacement(ornivaSilkRoute<void>(destination));
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _introController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: OrnivaColors.darkScaffold,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          // Royal velvet-espresso base gradient
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, -0.14),
                radius: 1.08,
                colors: <Color>[
                  Color(0xFF3A281C),
                  Color(0xFF21160F),
                  Color(0xFF140D09),
                ],
                stops: <double>[0.0, 0.56, 1.0],
              ),
            ),
          ),

          // Ultra-subtle jewellery jaali diamond lattice backdrop
          CustomPaint(
            painter: _JewelleryLatticePainter(
              color: OrnivaColors.champagneGold.withValues(alpha: 0.048),
            ),
          ),

          // Soft ambient champagne halo rings
          AnimatedBuilder(
            animation: Listenable.merge(<Listenable>[
              _introController,
              _shimmerController,
            ]),
            builder: (context, child) {
              final pulse =
                  math.sin(_shimmerController.value * math.pi * 2) * 0.025;
              return Center(
                child: Opacity(
                  opacity: _haloOpacity.value,
                  child: Transform.scale(
                    scale: _haloScale.value + pulse,
                    child: Container(
                      width: 250,
                      height: 250,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: OrnivaColors.champagneLight.withValues(
                            alpha: 0.25,
                          ),
                          width: 0.8,
                        ),
                        gradient: RadialGradient(
                          colors: <Color>[
                            OrnivaColors.champagneGold.withValues(alpha: 0.20),
                            OrnivaColors.champagneGold.withValues(alpha: 0.05),
                            OrnivaColors.champagneGold.withValues(alpha: 0.0),
                          ],
                          stops: const <double>[0.0, 0.55, 1.0],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),

          // Outer delicate hairline circle
          Center(
            child: AnimatedBuilder(
              animation: _introController,
              builder: (context, child) {
                return Opacity(
                  opacity: _haloOpacity.value * 0.75,
                  child: Transform.scale(
                    scale: _haloScale.value * 1.18,
                    child: Container(
                      width: 270,
                      height: 270,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: OrnivaColors.champagneGold.withValues(
                            alpha: 0.14,
                          ),
                          width: 0.6,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Subtle twinkling gold dust particles
          AnimatedBuilder(
            animation: _shimmerController,
            builder: (context, _) {
              return CustomPaint(
                painter: _GoldSparklePainter(phase: _shimmerController.value),
              );
            },
          ),

          // Centerpiece logo, wordmark & tagline
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: OrnivaSpacing.xxxl,
                vertical: OrnivaSpacing.xxl,
              ),
              child: Column(
                children: <Widget>[
                  const Spacer(flex: 5),

                  // Animated metallic diamond-lotus logo emblem
                  AnimatedBuilder(
                    animation: Listenable.merge(<Listenable>[
                      _introController,
                      _shimmerController,
                    ]),
                    builder: (context, _) {
                      final shimmer = (_shimmerController.value * 2.4) - 0.6;
                      return Transform.scale(
                        scale: _emblemScale.value,
                        child: OrnivaLogoEmblem(
                          size: 112,
                          strokeProgress: _emblemDraw.value,
                          shimmerOffset: shimmer,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: OrnivaSpacing.xxl),

                  // Tracked luxury ORNIVA wordmark
                  SlideTransition(
                    position: _wordmarkSlide,
                    child: FadeTransition(
                      opacity: _wordmarkFade,
                      child: AnimatedBuilder(
                        animation: _shimmerController,
                        builder: (context, child) {
                          final sweep = (_shimmerController.value * 2.6) - 0.8;
                          return ShaderMask(
                            blendMode: BlendMode.srcIn,
                            shaderCallback: (bounds) {
                              return LinearGradient(
                                begin: Alignment(sweep - 0.7, -0.2),
                                end: Alignment(sweep + 0.7, 0.2),
                                colors: const <Color>[
                                  Color(0xFFDCC392),
                                  Color(0xFFFFF8E8),
                                  Color(0xFFC9A96E),
                                  Color(0xFFE7D3AC),
                                ],
                                stops: const <double>[0.0, 0.45, 0.68, 1.0],
                              ).createShader(bounds);
                            },
                            child: child,
                          );
                        },
                        child: Text(
                          'ORNIVA',
                          style: OrnivaTypography.brandWordmark(
                            fontSize: 40,
                            color: OrnivaColors.pureIvory,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: OrnivaSpacing.md),

                  // Expanding champagne diamond divider
                  AnimatedBuilder(
                    animation: _dividerExpand,
                    builder: (context, _) {
                      return SizedBox(
                        width: 190 * _dividerExpand.value,
                        child: Opacity(
                          opacity: _dividerExpand.value,
                          child: const OrnivaOrnamentalDivider(
                            verticalPadding: 0,
                            motifSize: 5.5,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: OrnivaSpacing.md),

                  // Refined heritage subtitle
                  FadeTransition(
                    opacity: _taglineFade,
                    child: Text(
                      'FINE INDIAN JEWELLERY',
                      style: OrnivaTypography.overline(
                        color: OrnivaColors.champagneLight.withValues(
                          alpha: 0.88,
                        ),
                      ).copyWith(letterSpacing: 3.4),
                    ),
                  ),
                  const Spacer(flex: 5),

                  // Delicate bottom progress hairline + heritage note
                  FadeTransition(
                    opacity: _taglineFade,
                    child: Text(
                      'HERITAGE  •  PURITY  •  GRACE',
                      style: OrnivaTypography.hallmark(
                        color: OrnivaColors.darkCreamMuted.withValues(
                          alpha: 0.65,
                        ),
                      ).copyWith(letterSpacing: 2.2),
                    ),
                  ),
                  const SizedBox(height: OrnivaSpacing.md),
                  SizedBox(
                    width: 120,
                    height: 1.4,
                    child: ClipRRect(
                      borderRadius: OrnivaRadius.chip,
                      child: Stack(
                        children: <Widget>[
                          Container(
                            color: OrnivaColors.champagneGold.withValues(
                              alpha: 0.16,
                            ),
                          ),
                          AnimatedBuilder(
                            animation: _progressLine,
                            builder: (context, _) {
                              return FractionallySizedBox(
                                widthFactor: _progressLine.value,
                                child: Container(
                                  decoration: const BoxDecoration(
                                    gradient: OrnivaColors.champagneGradient,
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: OrnivaSpacing.sm),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Delicate geometric Indian jaali / diamond filigree lattice painter.
class _JewelleryLatticePainter extends CustomPainter {
  _JewelleryLatticePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7;

    const step = 64.0;
    for (double x = -step; x < size.width + step; x += step) {
      for (double y = -step; y < size.height + step; y += step) {
        final cx = x + step / 2;
        final cy = y + step / 2;
        final path = Path()
          ..moveTo(cx, cy - 22)
          ..lineTo(cx + 22, cy)
          ..lineTo(cx, cy + 22)
          ..lineTo(cx - 22, cy)
          ..close();
        canvas.drawPath(path, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _JewelleryLatticePainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Subtle champagne gold ambient dust sparkles gently fading in and out.
class _GoldSparklePainter extends CustomPainter {
  _GoldSparklePainter({required this.phase});

  final double phase;

  static const List<({double x, double y, double r, double offset})> _points =
      <({double x, double y, double r, double offset})>[
        (x: 0.18, y: 0.24, r: 1.6, offset: 0.0),
        (x: 0.82, y: 0.20, r: 1.8, offset: 0.28),
        (x: 0.12, y: 0.56, r: 1.3, offset: 0.55),
        (x: 0.86, y: 0.52, r: 1.5, offset: 0.74),
        (x: 0.26, y: 0.76, r: 1.4, offset: 0.42),
        (x: 0.74, y: 0.74, r: 1.7, offset: 0.15),
        (x: 0.34, y: 0.30, r: 1.2, offset: 0.82),
        (x: 0.68, y: 0.34, r: 1.3, offset: 0.63),
      ];

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in _points) {
      final wave = (math.sin((phase + p.offset) * math.pi * 2) + 1) / 2;
      final alpha = 0.08 + wave * 0.42;
      final center = Offset(size.width * p.x, size.height * p.y);
      final paint = Paint()
        ..color = OrnivaColors.champagneLight.withValues(alpha: alpha)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(center, p.r, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GoldSparklePainter oldDelegate) =>
      oldDelegate.phase != phase;
}
