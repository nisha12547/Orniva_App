import 'package:material_ui/material_ui.dart';

import '../core/theme/orniva_colors.dart';
import '../core/theme/orniva_spacing.dart';
import 'orniva_animations.dart';
import 'orniva_logo.dart';

/// Displays a bundled **ORNIVA** jewellery photograph with:
/// - Smooth fade-in once the asset frame decodes
/// - Warm champagne [OrnivaShimmer] loading placeholder
/// - Graceful [OrnivaLogoEmblem] fallback on error or missing asset path
class OrnivaJewelleryImage extends StatelessWidget {
  const OrnivaJewelleryImage({
    super.key,
    required this.assetPath,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.borderRadius,
    this.width,
    this.height,
    this.fallbackIconSize = 42,
    this.semanticLabel,
  });

  final String? assetPath;
  final BoxFit fit;
  final Alignment alignment;
  final BorderRadius? borderRadius;
  final double? width;
  final double? height;
  final double fallbackIconSize;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final path = assetPath;
    Widget content;

    if (path == null || path.trim().isEmpty) {
      content = _LuxuryFallback(iconSize: fallbackIconSize);
    } else {
      content = Image.asset(
        path,
        width: width,
        height: height,
        fit: fit,
        alignment: alignment,
        semanticLabel: semanticLabel,
        gaplessPlayback: true,
        filterQuality: FilterQuality.medium,
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
          if (wasSynchronouslyLoaded || frame != null) {
            return AnimatedOpacity(
              opacity: 1.0,
              duration: OrnivaMotion.standard,
              curve: OrnivaMotion.silkOut,
              child: child,
            );
          }
          return SizedBox(
            width: width,
            height: height,
            child: const OrnivaShimmer(
              width: double.infinity,
              height: double.infinity,
              borderRadius: BorderRadius.zero,
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return _LuxuryFallback(iconSize: fallbackIconSize);
        },
      );
    }

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: content,
      );
    }
    return content;
  }
}

class _LuxuryFallback extends StatelessWidget {
  const _LuxuryFallback({required this.iconSize});

  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    return DecoratedBox(
      decoration: BoxDecoration(gradient: ext.heroGradient),
      child: Center(
        child: OrnivaLogoEmblem(
          size: iconSize,
          color: ext.goldAccent.withValues(alpha: 0.72),
        ),
      ),
    );
  }
}
