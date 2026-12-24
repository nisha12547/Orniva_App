import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/theme/orniva_colors.dart';

/// Signature **ORNIVA** geometric diamond-and-petal emblem rendered in metallic
/// champagne gold.
class OrnivaLogoEmblem extends StatelessWidget {
  const OrnivaLogoEmblem({
    super.key,
    this.size = 92,
    this.strokeProgress = 1.0,
    this.shimmerOffset = 0.0,
    this.color,
  });

  /// Overall width & height of the square emblem canvas.
  final double size;

  /// Draw/reveal progress in `[0.0, 1.0]` for entrance animations.
  final double strokeProgress;

  /// Optional shimmer sweep offset in `[-1.0, 2.0]` for subtle metallic sheen.
  final double shimmerOffset;

  /// Overrides the default champagne gold gradient with a solid color.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _OrnivaLogoPainter(
          progress: strokeProgress.clamp(0.0, 1.0),
          shimmerOffset: shimmerOffset,
          solidColor: color,
        ),
      ),
    );
  }
}

class _OrnivaLogoPainter extends CustomPainter {
  _OrnivaLogoPainter({
    required this.progress,
    required this.shimmerOffset,
    this.solidColor,
  });

  final double progress;
  final double shimmerOffset;
  final Color? solidColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.width * 0.44;
    final rect = Rect.fromCircle(center: center, radius: r);

    final shader = solidColor == null
        ? LinearGradient(
            begin: Alignment(shimmerOffset - 1.0, -1.0),
            end: Alignment(shimmerOffset + 0.6, 1.0),
            colors: const <Color>[
              Color(0xFFA88343),
              Color(0xFFEBD9B4),
              Color(0xFFFBF3E0),
              Color(0xFFC9A96E),
              Color(0xFF9C7636),
            ],
            stops: const <double>[0.0, 0.32, 0.5, 0.72, 1.0],
          ).createShader(rect)
        : null;

    final primaryStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.018
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (shader != null) {
      primaryStroke.shader = shader;
    } else {
      primaryStroke.color = solidColor!;
    }

    final fineStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.010
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (shader != null) {
      fineStroke.shader = shader;
    } else {
      fineStroke.color = solidColor!.withValues(alpha: 0.78);
    }

    final fillPaint = Paint()..style = PaintingStyle.fill;
    if (shader != null) {
      fillPaint.shader = shader;
    } else {
      fillPaint.color = solidColor!;
    }

    // 1. Outer ceremonial circular halo arc
    final sweep = math.pi * 2 * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: r * 1.02),
      -math.pi / 2,
      sweep,
      false,
      fineStroke,
    );

    // 2. Outer rotated square (diamond frame)
    final diamondPath = Path()
      ..moveTo(center.dx, center.dy - r * 0.86)
      ..lineTo(center.dx + r * 0.86, center.dy)
      ..lineTo(center.dx, center.dy + r * 0.86)
      ..lineTo(center.dx - r * 0.86, center.dy)
      ..close();
    _drawPartialPath(canvas, diamondPath, progress, primaryStroke);

    // 3. Inner lotus/heritage diamond frame
    final innerProgress = ((progress - 0.18) / 0.82).clamp(0.0, 1.0);
    if (innerProgress > 0) {
      final inner = r * 0.56;
      final innerDiamond = Path()
        ..moveTo(center.dx, center.dy - inner)
        ..quadraticBezierTo(
          center.dx + inner * 0.36,
          center.dy - inner * 0.36,
          center.dx + inner,
          center.dy,
        )
        ..quadraticBezierTo(
          center.dx + inner * 0.36,
          center.dy + inner * 0.36,
          center.dx,
          center.dy + inner,
        )
        ..quadraticBezierTo(
          center.dx - inner * 0.36,
          center.dy + inner * 0.36,
          center.dx - inner,
          center.dy,
        )
        ..quadraticBezierTo(
          center.dx - inner * 0.36,
          center.dy - inner * 0.36,
          center.dx,
          center.dy - inner,
        )
        ..close();
      _drawPartialPath(canvas, innerDiamond, innerProgress, primaryStroke);
    }

    // 4. Center solitaire facet gem + cardinal stars
    final gemScale = ((progress - 0.45) / 0.55).clamp(0.0, 1.0);
    if (gemScale > 0) {
      final g = r * 0.17 * gemScale;
      final gem = Path()
        ..moveTo(center.dx, center.dy - g)
        ..lineTo(center.dx + g * 0.78, center.dy)
        ..lineTo(center.dx, center.dy + g)
        ..lineTo(center.dx - g * 0.78, center.dy)
        ..close();
      canvas.drawPath(gem, fillPaint);

      final dotRadius = size.width * 0.017 * gemScale;
      final dotDist = r * 0.90;
      for (final offset in <Offset>[
        Offset(center.dx, center.dy - dotDist),
        Offset(center.dx + dotDist, center.dy),
        Offset(center.dx, center.dy + dotDist),
        Offset(center.dx - dotDist, center.dy),
      ]) {
        canvas.drawCircle(
          offset,
          dotRadius,
          Paint()
            ..color = solidColor ?? OrnivaColors.champagneLight
            ..style = PaintingStyle.fill,
        );
      }
    }
  }

  void _drawPartialPath(
    Canvas canvas,
    Path path,
    double progress,
    Paint paint,
  ) {
    if (progress <= 0) return;
    if (progress >= 1) {
      canvas.drawPath(path, paint);
      return;
    }
    for (final metric in path.computeMetrics()) {
      canvas.drawPath(metric.extractPath(0, metric.length * progress), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _OrnivaLogoPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.shimmerOffset != shimmerOffset ||
        oldDelegate.solidColor != solidColor;
  }
}
