import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/design_system.dart';

/// Canvas backdrop mode in the **CREATE YOUR OWN JEWELLERY** workspace.
enum StudioBackdrop {
  velvet('Velvet'),
  ivory('Ivory'),
  blueprint('Blueprint');

  const StudioBackdrop(this.label);
  final String label;
}

/// Live vector **CustomPainter** canvas rendering editable Indian jewellery
/// templates (`Necklace`, `Earrings`, `Rings`, `Bangles`, `Anklets`) with
/// real-time metal tone, gemstone color, pearl drops, pattern, finish & scale.
class OrnivaDesignCanvas extends StatelessWidget {
  const OrnivaDesignCanvas({
    super.key,
    required this.jewelleryType,
    required this.templateIndex,
    required this.metalColor,
    this.metalHighlight,
    this.metalShadow,
    this.enamelColor,
    required this.stoneColor,
    this.stonePlacement = 'All Around',
    this.stoneScale = 1.0,
    required this.accentDrops,
    required this.dropCount,
    this.filigreeTrim = false,
    this.kundanBeads = true,
    required this.ornateness,
    required this.finish,
    required this.pattern,
    required this.backdrop,
    required this.title,
    required this.subtitle,
    this.compact = false,
  });

  final String jewelleryType;
  final int templateIndex;
  final Color metalColor;
  final Color? metalHighlight;
  final Color? metalShadow;
  final Color? enamelColor;
  final Color stoneColor;
  final String stonePlacement;
  final double stoneScale;
  final bool accentDrops;
  final int dropCount;
  final bool filigreeTrim;
  final bool kundanBeads;
  final double ornateness; // 0.6 .. 1.35
  final String finish;
  final String pattern;
  final StudioBackdrop backdrop;
  final String title;
  final String subtitle;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final (bgGradient, gridColor, titleColor, subColor) = switch (backdrop) {
      StudioBackdrop.velvet => (
          const RadialGradient(
            center: Alignment(0, -0.15),
            radius: 1.05,
            colors: <Color>[
              Color(0xFF3E2B1E),
              Color(0xFF21160F),
              Color(0xFF140D09),
            ],
          ),
          OrnivaColors.champagneGold.withValues(alpha: 0.08),
          OrnivaColors.pureIvory,
          OrnivaColors.champagneLight,
        ),
      StudioBackdrop.ivory => (
          const RadialGradient(
            center: Alignment(0, -0.2),
            radius: 1.1,
            colors: <Color>[
              Color(0xFFFFFDF9),
              Color(0xFFF4ECDC),
              Color(0xFFE7DAC2),
            ],
          ),
          OrnivaColors.antiqueGold.withValues(alpha: 0.11),
          OrnivaColors.espresso,
          OrnivaColors.antiqueGold,
        ),
      StudioBackdrop.blueprint => (
          const RadialGradient(
            center: Alignment(0, -0.15),
            radius: 1.1,
            colors: <Color>[
              Color(0xFF243342),
              Color(0xFF1A2530),
              Color(0xFF131B24),
            ],
          ),
          const Color(0xFFBBD3E8).withValues(alpha: 0.13),
          const Color(0xFFF3F7FA),
          OrnivaColors.champagneLight,
        ),
    };

    return Container(
      height: compact ? null : 296,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: bgGradient,
        borderRadius: compact ? OrnivaRadius.card : OrnivaRadius.cardLarge,
        border: Border.all(
          color: OrnivaColors.champagneGold.withValues(alpha: 0.48),
          width: OrnivaBorder.hairline,
        ),
        boxShadow: compact ? const [] : OrnivaShadows.elevated(context),
      ),
      child: ClipRRect(
        borderRadius: compact ? OrnivaRadius.card : OrnivaRadius.cardLarge,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            // Subtle atelier drafting grid
            CustomPaint(
              painter: _DraftingGridPainter(
                color: gridColor,
                showCrosshair: !compact && backdrop == StudioBackdrop.blueprint,
              ),
            ),

            // Live jewellery ornament artwork
            Padding(
              padding: compact
                  ? const EdgeInsets.all(14)
                  : const EdgeInsets.fromLTRB(24, 30, 24, 62),
              child: CustomPaint(
                painter: _JewelleryPainter(
                  jewelleryType: jewelleryType,
                  templateIndex: templateIndex,
                  metalColor: metalColor,
                  customHighlight: metalHighlight,
                  customShadow: metalShadow,
                  enamelColor: enamelColor,
                  stoneColor: stoneColor,
                  stonePlacement: stonePlacement,
                  stoneScale: stoneScale,
                  accentDrops: accentDrops,
                  dropCount: dropCount,
                  filigreeTrim: filigreeTrim,
                  kundanBeads: kundanBeads,
                  ornateness: compact ? ornateness * 0.72 : ornateness,
                  finish: finish,
                  pattern: pattern,
                ),
              ),
            ),

            // Live engraved studio plaque at bottom (full editor mode)
            if (!compact)
              Positioned(
                left: OrnivaSpacing.lg,
                right: OrnivaSpacing.lg,
                bottom: OrnivaSpacing.md,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      height: 0.7,
                      width: 110,
                      color: OrnivaColors.champagneGold.withValues(alpha: 0.55),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.headlineSmall?.copyWith(
                        color: titleColor,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: OrnivaTypography.hallmark(color: subColor)
                          .copyWith(fontSize: 8.8, letterSpacing: 1.4),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DraftingGridPainter extends CustomPainter {
  _DraftingGridPainter({
    required this.color,
    required this.showCrosshair,
  });

  final Color color;
  final bool showCrosshair;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 0.6;
    const step = 28.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
    if (showCrosshair) {
      final axis = Paint()
        ..color = color.withValues(alpha: 0.35)
        ..strokeWidth = 1.0;
      canvas.drawLine(
        Offset(size.width / 2, 0),
        Offset(size.width / 2, size.height),
        axis,
      );
      canvas.drawLine(
        Offset(0, size.height * 0.44),
        Offset(size.width, size.height * 0.44),
        axis,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DraftingGridPainter old) =>
      old.color != color || old.showCrosshair != showCrosshair;
}

class _JewelleryPainter extends CustomPainter {
  _JewelleryPainter({
    required this.jewelleryType,
    required this.templateIndex,
    required this.metalColor,
    this.customHighlight,
    this.customShadow,
    this.enamelColor,
    required this.stoneColor,
    required this.stonePlacement,
    required this.stoneScale,
    required this.accentDrops,
    required this.dropCount,
    required this.filigreeTrim,
    required this.kundanBeads,
    required this.ornateness,
    required this.finish,
    required this.pattern,
  });

  final String jewelleryType;
  final int templateIndex;
  final Color metalColor;
  final Color? customHighlight;
  final Color? customShadow;
  final Color? enamelColor;
  final Color stoneColor;
  final String stonePlacement;
  final double stoneScale;
  final bool accentDrops;
  final int dropCount;
  final bool filigreeTrim;
  final bool kundanBeads;
  final double ornateness;
  final String finish;
  final String pattern;

  Color get _metalHighlight =>
      customHighlight ?? Color.lerp(metalColor, const Color(0xFFFFF8E8), 0.42)!;

  Color get _metalShadow =>
      customShadow ?? Color.lerp(metalColor, const Color(0xFF2B1C10), 0.46)!;

  Paint _metalStroke(double width, Rect bounds) {
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (finish == 'Matte Brushed') {
      p.color = Color.lerp(metalColor, _metalHighlight, 0.14)!;
    } else if (finish == 'Antique Patina') {
      p.shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[_metalShadow, metalColor, _metalShadow],
      ).createShader(bounds);
    } else {
      p.shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[_metalHighlight, metalColor, _metalShadow, _metalHighlight],
      ).createShader(bounds);
    }
    return p;
  }

  void _drawGem(Canvas canvas, Offset center, double baseRadius,
      {bool square = false, bool isCenter = false}) {
    final radius = baseRadius * stoneScale;
    final gemPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.3, -0.3),
        radius: 0.9,
        colors: <Color>[
          Color.lerp(stoneColor, Colors.white, 0.45)!,
          stoneColor,
          Color.lerp(stoneColor, Colors.black, 0.35)!,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    final bezel = Paint()
      ..color = _metalHighlight
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    if (isCenter && stonePlacement == 'Halo Cluster') {
      const haloDots = 8;
      for (int i = 0; i < haloDots; i++) {
        final a = (i / haloDots) * math.pi * 2;
        final hx = center.dx + math.cos(a) * (radius + 5.2);
        final hy = center.dy + math.sin(a) * (radius + 5.2);
        _drawPearl(canvas, Offset(hx, hy), math.max(2.2, radius * 0.24));
      }
    }

    // Distinct motif pattern flourishes around focal stone
    if (isCenter) {
      if (pattern == 'Floral') {
        const petals = 6;
        final petalPaint = Paint()
          ..color = (enamelColor ?? _metalHighlight).withValues(alpha: 0.72)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4;
        for (int i = 0; i < petals; i++) {
          final a = (i / petals) * math.pi * 2;
          final px = center.dx + math.cos(a) * (radius + 4.4);
          final py = center.dy + math.sin(a) * (radius + 4.4);
          canvas.drawCircle(
            Offset(px, py),
            math.max(2.4, radius * 0.34),
            petalPaint,
          );
        }
      } else if (pattern == 'Peacock') {
        final fanPaint = Paint()
          ..color = (enamelColor ?? const Color(0xFF2C7A8C))
              .withValues(alpha: 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6;
        for (int i = -2; i <= 2; i++) {
          final a = -math.pi / 2 + i * 0.38;
          final tip = Offset(
            center.dx + math.cos(a) * (radius + 9.5),
            center.dy + math.sin(a) * (radius + 9.5),
          );
          canvas.drawLine(center, tip, fanPaint);
          canvas.drawCircle(
            tip,
            2.1,
            Paint()..color = _metalHighlight,
          );
        }
      }
    }

    // Optional Kundan granulation / rava beads flanking stones
    if (kundanBeads) {
      final beadPaint = Paint()..color = _metalHighlight.withValues(alpha: 0.9);
      final beadR = math.max(1.2, radius * 0.14);
      final dist = radius + 2.3;
      canvas.drawCircle(Offset(center.dx - dist, center.dy), beadR, beadPaint);
      canvas.drawCircle(Offset(center.dx + dist, center.dy), beadR, beadPaint);
    }

    if (square || pattern == 'Geometric') {
      final path = Path()
        ..moveTo(center.dx, center.dy - radius)
        ..lineTo(center.dx + radius * 0.85, center.dy)
        ..lineTo(center.dx, center.dy + radius)
        ..lineTo(center.dx - radius * 0.85, center.dy)
        ..close();
      canvas.drawPath(path, gemPaint);
      canvas.drawPath(path, bezel);
      if (pattern == 'Geometric') {
        final inner = Path()
          ..moveTo(center.dx, center.dy - radius * 0.5)
          ..lineTo(center.dx + radius * 0.42, center.dy)
          ..lineTo(center.dx, center.dy + radius * 0.5)
          ..lineTo(center.dx - radius * 0.42, center.dy)
          ..close();
        canvas.drawPath(
          inner,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.32)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.9,
        );
      }
    } else {
      canvas.drawCircle(center, radius, gemPaint);
      canvas.drawCircle(center, radius, bezel);
    }

    // Specular glint
    canvas.drawCircle(
      Offset(center.dx - radius * 0.28, center.dy - radius * 0.28),
      math.max(1.2, radius * 0.22),
      Paint()..color = Colors.white.withValues(alpha: 0.65),
    );
  }

  void _drawPearl(Canvas canvas, Offset center, double radius) {
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.35, -0.35),
          colors: <Color>[
            Color(0xFFFFFFFF),
            Color(0xFFF3ECE0),
            Color(0xFFCBBBA4),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final bounds = Offset.zero & size;

    switch (jewelleryType) {
      case 'Necklace':
        _paintNecklace(canvas, size, c, bounds);
      case 'Earrings':
        _paintEarrings(canvas, size, c, bounds);
      case 'Rings':
        _paintRing(canvas, size, c, bounds);
      case 'Bangles':
        _paintBangle(canvas, size, c, bounds);
      case 'Anklets':
        _paintAnklet(canvas, size, c, bounds);
      default:
        _paintNecklace(canvas, size, c, bounds);
    }
  }

  void _paintNecklace(Canvas canvas, Size size, Offset c, Rect bounds) {
    final radiusX = size.width * (0.34 + templateIndex * 0.035);
    final radiusY = size.height * (0.38 + templateIndex * 0.04);
    final strokeW = 9.0 * ornateness + (templateIndex == 2 ? 4 : 0);

    final arcRect = Rect.fromCenter(
      center: Offset(c.dx, c.dy - size.height * 0.14),
      width: radiusX * 2,
      height: radiusY * 2,
    );

    canvas.drawArc(
      arcRect,
      math.pi * 0.12,
      math.pi * 0.76,
      false,
      _metalStroke(strokeW, bounds),
    );

    if (enamelColor != null) {
      canvas.drawArc(
        arcRect.deflate(strokeW * 0.55),
        math.pi * 0.16,
        math.pi * 0.68,
        false,
        Paint()
          ..color = enamelColor!.withValues(alpha: 0.92)
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(2.6, strokeW * 0.36)
          ..strokeCap = StrokeCap.round,
      );
    }

    if (filigreeTrim) {
      final filigreePaint = Paint()
        ..color = _metalHighlight.withValues(alpha: 0.8);
      for (int i = 0; i <= 18; i++) {
        final a = math.pi * (0.14 + (i / 18) * 0.72);
        final fx = arcRect.center.dx + math.cos(a) * (radiusX + strokeW * 0.68);
        final fy = arcRect.center.dy + math.sin(a) * (radiusY + strokeW * 0.68);
        canvas.drawCircle(Offset(fx, fy), 2.1 * ornateness, filigreePaint);
      }
    }

    final stones = (5 + dropCount ~/ 2).clamp(5, 9);
    for (int i = 0; i < stones; i++) {
      final t = i / (stones - 1);
      final angle = math.pi * (0.16 + t * 0.68);
      final px = arcRect.center.dx + math.cos(angle) * radiusX;
      final py = arcRect.center.dy + math.sin(angle) * radiusY;
      final isMid = i == stones ~/ 2;
      if (stonePlacement == 'Center Only' && !isMid) {
        // Leave pure metal band with small bead accent
      } else if (stonePlacement == 'Alternating' && i.isOdd) {
        _drawPearl(canvas, Offset(px, py), 4.2 * ornateness * stoneScale);
      } else {
        _drawGem(
          canvas,
          Offset(px, py),
          (5.4 + (isMid ? 2.4 : 0)) * ornateness,
          square: pattern == 'Geometric' || templateIndex == 0,
          isCenter: isMid,
        );
      }

      if (accentDrops && i < dropCount) {
        final dropY = py + 14 * ornateness + (isMid ? 5 : 0);
        canvas.drawLine(
          Offset(px, py + 6),
          Offset(px, dropY - 4),
          _metalStroke(1.2, bounds),
        );
        _drawPearl(canvas, Offset(px, dropY), 4.0 * ornateness);
      }
    }

    // Center pendant
    final pendantCenter = Offset(
      arcRect.center.dx,
      arcRect.center.dy + radiusY + 24 * ornateness,
    );
    canvas.drawLine(
      Offset(pendantCenter.dx, arcRect.center.dy + radiusY + 4),
      Offset(pendantCenter.dx, pendantCenter.dy - 10),
      _metalStroke(2.6, bounds),
    );
    _drawGem(
      canvas,
      pendantCenter,
      (templateIndex == 1 ? 14.0 : 11.5) * ornateness,
      square: pattern == 'Peacock' || templateIndex == 0,
      isCenter: true,
    );
  }

  void _paintEarrings(Canvas canvas, Size size, Offset c, Rect bounds) {
    final spacing = size.width * 0.23;
    for (final side in <double>[-1, 1]) {
      final x = c.dx + side * spacing;
      final topY = c.dy - size.height * 0.28;

      // Top floral stud
      if (stonePlacement == 'Center Only') {
        canvas.drawCircle(
          Offset(x, topY),
          6.2 * ornateness,
          Paint()..color = _metalHighlight,
        );
      } else if (stonePlacement == 'Alternating') {
        _drawPearl(canvas, Offset(x, topY), 7.8 * ornateness * stoneScale);
      } else {
        _drawGem(canvas, Offset(x, topY), 9.5 * ornateness);
      }

      if (templateIndex == 1) {
        // Chandbali crescent
        final crescentRect = Rect.fromCenter(
          center: Offset(x, c.dy + 6),
          width: 62 * ornateness,
          height: 62 * ornateness,
        );
        canvas.drawArc(
          crescentRect,
          math.pi * 0.12,
          math.pi * 0.76,
          false,
          _metalStroke(9 * ornateness, bounds),
        );
        if (enamelColor != null) {
          canvas.drawArc(
            crescentRect,
            math.pi * 0.16,
            math.pi * 0.68,
            false,
            Paint()
              ..color = enamelColor!.withValues(alpha: 0.88)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3.2 * ornateness
              ..strokeCap = StrokeCap.round,
          );
        }
        if (filigreeTrim) {
          for (int i = 0; i < 9; i++) {
            final a = math.pi * (0.16 + (i / 8) * 0.68);
            final fx = crescentRect.center.dx +
                math.cos(a) * (35 * ornateness);
            final fy = crescentRect.center.dy +
                math.sin(a) * (35 * ornateness);
            canvas.drawCircle(
              Offset(fx, fy),
              1.9 * ornateness,
              Paint()..color = _metalHighlight,
            );
          }
        }
        _drawGem(canvas, Offset(x, c.dy + 6), 7.5 * ornateness, isCenter: true);
      } else {
        // Bell Jhumka dome
        final dome = Path()
          ..moveTo(x - 28 * ornateness, c.dy + 22 * ornateness)
          ..quadraticBezierTo(
            x,
            topY + 18 * ornateness,
            x + 28 * ornateness,
            c.dy + 22 * ornateness,
          )
          ..close();
        canvas.drawPath(
          dome,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[_metalHighlight, metalColor, _metalShadow],
            ).createShader(bounds),
        );
        if (enamelColor != null) {
          canvas.drawLine(
            Offset(x - 22 * ornateness, c.dy + 17 * ornateness),
            Offset(x + 22 * ornateness, c.dy + 17 * ornateness),
            Paint()
              ..color = enamelColor!.withValues(alpha: 0.9)
              ..strokeWidth = 3.8 * ornateness
              ..strokeCap = StrokeCap.round,
          );
        }
        canvas.drawPath(dome, _metalStroke(1.8, bounds));
        if (filigreeTrim) {
          for (int i = 0; i < 7; i++) {
            final t = i / 6;
            canvas.drawCircle(
              Offset(
                x + (t - 0.5) * 52 * ornateness,
                c.dy + 23.5 * ornateness,
              ),
              1.9 * ornateness,
              Paint()..color = _metalHighlight,
            );
          }
        }
        _drawGem(canvas, Offset(x, c.dy + 4), 6.2 * ornateness, isCenter: true);
      }

      if (accentDrops) {
        final drops = math.max(3, (dropCount / 2).round()).clamp(3, 7);
        for (int i = 0; i < drops; i++) {
          final t = i / (drops - 1);
          final dx = x + (t - 0.5) * 48 * ornateness;
          _drawPearl(
            canvas,
            Offset(dx, c.dy + (templateIndex == 1 ? 42 : 31) * ornateness),
            3.6 * ornateness,
          );
        }
      }
    }
  }

  void _paintRing(Canvas canvas, Size size, Offset c, Rect bounds) {
    final ringRadius = math.min(size.width, size.height) * 0.28;
    final bandCenter = Offset(c.dx, c.dy + 16);
    canvas.drawCircle(
      bandCenter,
      ringRadius,
      _metalStroke(11.0 * ornateness, bounds),
    );
    if (enamelColor != null) {
      canvas.drawCircle(
        bandCenter,
        ringRadius,
        Paint()
          ..color = enamelColor!.withValues(alpha: 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.2 * ornateness,
      );
    }
    if (filigreeTrim) {
      for (int i = 0; i < 16; i++) {
        final a = (i / 16) * math.pi * 2;
        canvas.drawCircle(
          Offset(
            bandCenter.dx + math.cos(a) * (ringRadius + 7.2 * ornateness),
            bandCenter.dy + math.sin(a) * (ringRadius + 7.2 * ornateness),
          ),
          1.7 * ornateness,
          Paint()..color = _metalHighlight.withValues(alpha: 0.85),
        );
      }
    }

    final crown = Offset(c.dx, bandCenter.dy - ringRadius - 2);
    // Halo pearls
    if (accentDrops) {
      final haloCount = math.max(6, dropCount);
      for (int i = 0; i < haloCount; i++) {
        final a = (i / haloCount) * math.pi * 2;
        _drawPearl(
          canvas,
          Offset(
            crown.dx + math.cos(a) * 26 * ornateness,
            crown.dy + math.sin(a) * 22 * ornateness,
          ),
          3.4 * ornateness,
        );
      }
    }

    _drawGem(
      canvas,
      crown,
      (templateIndex == 0 ? 17 : 15) * ornateness,
      square: templateIndex == 0 || pattern == 'Geometric',
      isCenter: true,
    );
  }

  void _paintBangle(Canvas canvas, Size size, Offset c, Rect bounds) {
    final rx = math.min(size.width, size.height) * 0.34;
    final ry = rx * 0.62;
    final count = templateIndex == 1 ? 2 : 1;

    for (int idx = 0; idx < count; idx++) {
      final rect = Rect.fromCenter(
        center: Offset(c.dx, c.dy + (idx - (count - 1) / 2) * 24),
        width: rx * 2,
        height: ry * 2,
      );
      canvas.drawOval(rect, _metalStroke(12.0 * ornateness, bounds));
      if (enamelColor != null) {
        canvas.drawOval(
          rect,
          Paint()
            ..color = enamelColor!.withValues(alpha: 0.84)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.4 * ornateness,
        );
      }
      if (filigreeTrim) {
        for (int i = 0; i < 20; i++) {
          final a = (i / 20) * math.pi * 2;
          canvas.drawCircle(
            Offset(
              rect.center.dx + math.cos(a) * (rx + 8.0 * ornateness),
              rect.center.dy + math.sin(a) * (ry + 8.0 * ornateness),
            ),
            1.7 * ornateness,
            Paint()..color = _metalHighlight.withValues(alpha: 0.85),
          );
        }
      }

      final gems = math.max(4, dropCount).clamp(4, 10);
      for (int i = 0; i < gems; i++) {
        final a = (i / gems) * math.pi * 2;
        final gx = rect.center.dx + math.cos(a) * rx;
        final gy = rect.center.dy + math.sin(a) * ry;
        final isTop = i == (gems * 3 ~/ 4);
        if (stonePlacement == 'Center Only' && !isTop) {
          continue;
        }
        if (stonePlacement == 'Alternating' && i.isOdd) {
          _drawPearl(canvas, Offset(gx, gy), 3.8 * ornateness * stoneScale);
        } else if (i.isEven || isTop || stonePlacement == 'All Around') {
          _drawGem(
            canvas,
            Offset(gx, gy),
            4.4 * ornateness,
            isCenter: isTop,
          );
        } else if (accentDrops) {
          _drawPearl(canvas, Offset(gx, gy), 3.6 * ornateness);
        }
      }
    }
  }

  void _paintAnklet(Canvas canvas, Size size, Offset c, Rect bounds) {
    final p = Path()
      ..moveTo(c.dx - size.width * 0.38, c.dy - 8)
      ..quadraticBezierTo(c.dx, c.dy + 48 * ornateness, c.dx + size.width * 0.38, c.dy - 8);
    canvas.drawPath(p, _metalStroke(8.0 * ornateness, bounds));
    if (enamelColor != null) {
      canvas.drawPath(
        p,
        Paint()
          ..color = enamelColor!.withValues(alpha: 0.88)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6 * ornateness
          ..strokeCap = StrokeCap.round,
      );
    }
    if (filigreeTrim) {
      for (int i = 0; i <= 14; i++) {
        final t = i / 14;
        final x = c.dx + (t - 0.5) * size.width * 0.74;
        final y = (c.dy - 14) +
            (1 - (2 * t - 1) * (2 * t - 1)) * 28 * ornateness;
        canvas.drawCircle(
          Offset(x, y),
          1.7 * ornateness,
          Paint()..color = _metalHighlight.withValues(alpha: 0.85),
        );
      }
    }

    final charms = math.max(5, dropCount).clamp(5, 11);
    for (int i = 0; i < charms; i++) {
      final t = i / (charms - 1);
      final x = c.dx + (t - 0.5) * size.width * 0.72;
      final y = (c.dy - 8) + (1 - (2 * t - 1) * (2 * t - 1)) * 28 * ornateness;
      final isMid = i == charms ~/ 2;
      if (stonePlacement == 'Center Only' && !isMid) {
        // Pure metal drape around focal stone
      } else if (stonePlacement == 'Alternating' && i.isOdd) {
        _drawPearl(canvas, Offset(x, y), 3.8 * ornateness * stoneScale);
      } else {
        _drawGem(canvas, Offset(x, y), 4.2 * ornateness, isCenter: isMid);
      }
      if (accentDrops) {
        _drawPearl(canvas, Offset(x, y + 14 * ornateness), 4.0 * ornateness);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _JewelleryPainter old) =>
      old.jewelleryType != jewelleryType ||
      old.templateIndex != templateIndex ||
      old.metalColor != metalColor ||
      old.customHighlight != customHighlight ||
      old.customShadow != customShadow ||
      old.enamelColor != enamelColor ||
      old.stoneColor != stoneColor ||
      old.stonePlacement != stonePlacement ||
      old.stoneScale != stoneScale ||
      old.accentDrops != accentDrops ||
      old.dropCount != dropCount ||
      old.filigreeTrim != filigreeTrim ||
      old.kundanBeads != kundanBeads ||
      old.ornateness != ornateness ||
      old.finish != finish ||
      old.pattern != pattern;
}
