import 'package:material_ui/material_ui.dart';

import '../core/theme/orniva_colors.dart';
import '../core/theme/orniva_spacing.dart';

/// Graceful staggered entrance combining a subtle vertical drift and fade.
class OrnivaFadeSlideIn extends StatefulWidget {
  const OrnivaFadeSlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = OrnivaMotion.graceful,
    this.offsetY = 18,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final double offsetY;

  @override
  State<OrnivaFadeSlideIn> createState() => _OrnivaFadeSlideInState();
}

class _OrnivaFadeSlideInState extends State<OrnivaFadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    final curved = CurvedAnimation(
      parent: _controller,
      curve: OrnivaMotion.silkOut,
    );
    _opacity = curved;
    _slide = Tween<Offset>(
      begin: Offset(0, widget.offsetY / 100),
      end: Offset.zero,
    ).animate(curved);

    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      Future<void>.delayed(widget.delay, () {
        if (mounted) {
          _controller.forward();
        }
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(
        position: _slide,
        child: widget.child,
      ),
    );
  }
}

/// Tactile luxury press wrapper with a delicate scale-down micro-interaction.
class OrnivaScaleTap extends StatefulWidget {
  const OrnivaScaleTap({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.972,
    this.borderRadius,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final BorderRadius? borderRadius;

  @override
  State<OrnivaScaleTap> createState() => _OrnivaScaleTapState();
}

class _OrnivaScaleTapState extends State<OrnivaScaleTap> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (widget.onTap == null || _pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: OrnivaMotion.quick,
        curve: OrnivaMotion.press,
        child: widget.child,
      ),
    );
  }
}

/// Warm ivory-and-champagne animated shimmer placeholder.
class OrnivaShimmer extends StatefulWidget {
  const OrnivaShimmer({
    super.key,
    this.width = double.infinity,
    this.height = 16,
    this.borderRadius,
  });

  final double width;
  final double height;
  final BorderRadius? borderRadius;

  @override
  State<OrnivaShimmer> createState() => _OrnivaShimmerState();
}

class _OrnivaShimmerState extends State<OrnivaShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: OrnivaMotion.shimmer,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final slide = (_controller.value * 2.4) - 1.2;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: widget.borderRadius ?? OrnivaRadius.input,
            gradient: LinearGradient(
              begin: Alignment(slide - 0.6, -0.2),
              end: Alignment(slide + 0.6, 0.2),
              colors: ext.shimmerGradient.colors,
            ),
          ),
        );
      },
    );
  }
}

/// Subtle ambient champagne pulse dot for live showroom/concierge indicators.
class OrnivaGoldPulse extends StatefulWidget {
  const OrnivaGoldPulse({
    super.key,
    this.size = 8,
    this.color,
  });

  final double size;
  final Color? color;

  @override
  State<OrnivaGoldPulse> createState() => _OrnivaGoldPulseState();
}

class _OrnivaGoldPulseState extends State<OrnivaGoldPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dotColor = widget.color ?? context.ornivaColors.goldAccent;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        return Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: dotColor,
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: dotColor.withValues(alpha: 0.45 * (1 - t * 0.5)),
                blurRadius: 4 + (t * 8),
                spreadRadius: t * 2.5,
              ),
            ],
          ),
        );
      },
    );
  }
}
