import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/theme/orniva_colors.dart';
import '../core/theme/orniva_spacing.dart';
import '../core/theme/orniva_typography.dart';
import 'orniva_buttons.dart';

/// Refined **ORNIVA** maison wordmark accompanied by a minimal diamond crest.
class OrnivaBrandWordmark extends StatelessWidget {
  const OrnivaBrandWordmark({
    super.key,
    this.fontSize = 26,
    this.subtitle,
    this.color,
    this.showCrest = true,
  });

  final double fontSize;
  final String? subtitle;
  final Color? color;
  final bool showCrest;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final ink = color ?? context.colorScheme.onSurface;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (showCrest) ...<Widget>[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(width: 18, height: 0.7, color: ext.goldAccent),
              const SizedBox(width: 6),
              _DiamondMotif(size: 6, color: ext.goldAccent),
              const SizedBox(width: 6),
              Container(width: 18, height: 0.7, color: ext.goldAccent),
            ],
          ),
          const SizedBox(height: OrnivaSpacing.xs + 2),
        ],
        Text(
          'ORNIVA',
          style: OrnivaTypography.brandWordmark(
            fontSize: fontSize,
            color: ink,
          ),
        ),
        if (subtitle != null && subtitle!.isNotEmpty) ...<Widget>[
          const SizedBox(height: OrnivaSpacing.xs),
          Text(
            subtitle!.toUpperCase(),
            style: OrnivaTypography.overline(color: ext.goldText),
          ),
        ],
      ],
    );
  }
}

/// Delicate champagne-gold hairline divider centered with a diamond motif.
class OrnivaOrnamentalDivider extends StatelessWidget {
  const OrnivaOrnamentalDivider({
    super.key,
    this.verticalPadding = OrnivaSpacing.md,
    this.motifSize = 6,
  });

  final double verticalPadding;
  final double motifSize;

  @override
  Widget build(BuildContext context) {
    final gold = context.ornivaColors.goldAccent;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: verticalPadding),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Container(
              height: 0.8,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[
                    gold.withValues(alpha: 0.0),
                    gold.withValues(alpha: 0.65),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                _DiamondMotif(
                  size: motifSize * 0.55,
                  color: gold.withValues(alpha: 0.6),
                ),
                const SizedBox(width: 5),
                _DiamondMotif(size: motifSize, color: gold),
                const SizedBox(width: 5),
                _DiamondMotif(
                  size: motifSize * 0.55,
                  color: gold.withValues(alpha: 0.6),
                ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              height: 0.8,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[
                    gold.withValues(alpha: 0.65),
                    gold.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Editorial section header with optional overline and view-all link.
class OrnivaSectionHeader extends StatelessWidget {
  const OrnivaSectionHeader({
    super.key,
    required this.title,
    this.overline,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? overline;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (overline != null && overline!.isNotEmpty) ...<Widget>[
                Text(
                  overline!.toUpperCase(),
                  style: OrnivaTypography.overline(color: ext.goldText),
                ),
                const SizedBox(height: OrnivaSpacing.xs),
              ],
              Text(title, style: context.textTheme.headlineMedium),
            ],
          ),
        ),
        if (actionLabel != null && onAction != null) ...<Widget>[
          const SizedBox(width: OrnivaSpacing.md),
          OrnivaTextButton(
            label: actionLabel!,
            onPressed: onAction,
            trailingIcon: Icons.arrow_forward_rounded,
          ),
        ],
      ],
    );
  }
}

/// Visual tone options for [OrnivaBadge].
enum OrnivaBadgeTone { champagne, espresso, emerald, ruby, neutral }

/// Compact pill or hairline tag used for BIS hallmarks, karat purity, and tags.
class OrnivaBadge extends StatelessWidget {
  const OrnivaBadge({
    super.key,
    required this.label,
    this.icon,
    this.tone = OrnivaBadgeTone.champagne,
  });

  final String label;
  final IconData? icon;
  final OrnivaBadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final (bg, fg, border) = switch (tone) {
      OrnivaBadgeTone.champagne => (
          ext.goldTint,
          ext.goldText,
          ext.goldAccent.withValues(alpha: 0.45),
        ),
      OrnivaBadgeTone.espresso => (
          context.isDarkMode
              ? OrnivaColors.darkSurfaceElevated
              : OrnivaColors.richBrown,
          context.isDarkMode
              ? OrnivaColors.darkIvoryText
              : OrnivaColors.pureIvory,
          Colors.transparent,
        ),
      OrnivaBadgeTone.emerald => (
          ext.successContainer,
          ext.success,
          ext.success.withValues(alpha: 0.3),
        ),
      OrnivaBadgeTone.ruby => (
          context.colorScheme.errorContainer,
          context.colorScheme.error,
          context.colorScheme.error.withValues(alpha: 0.3),
        ),
      OrnivaBadgeTone.neutral => (
          ext.subtleSurface,
          ext.secondaryText,
          ext.hairlineBorder,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: OrnivaRadius.badge,
        border: Border.all(color: border, width: OrnivaBorder.hairline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 11, color: fg),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: OrnivaTypography.hallmark(color: fg),
            ),
          ),
        ],
      ),
    );
  }
}

class _DiamondMotif extends StatelessWidget {
  const _DiamondMotif({
    required this.size,
    required this.color,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: math.pi / 4,
      child: Container(
        width: size,
        height: size,
        color: color,
      ),
    );
  }
}
