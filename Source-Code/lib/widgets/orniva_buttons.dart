import 'package:material_ui/material_ui.dart';

import '../core/theme/orniva_colors.dart';
import '../core/theme/orniva_shadows.dart';
import '../core/theme/orniva_spacing.dart';
import '../core/theme/orniva_typography.dart';
import 'orniva_animations.dart';

/// Signature solid luxury CTA button (deep espresso on light, champagne on dark).
class OrnivaPrimaryButton extends StatelessWidget {
  const OrnivaPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.isLoading = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool isLoading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final enabled = onPressed != null && !isLoading;
    final bgColor = enabled
        ? (isDark ? OrnivaColors.darkChampagne : OrnivaColors.richBrown)
        : context.ornivaColors.subtleSurface;
    final fgColor = enabled
        ? (isDark ? OrnivaColors.espresso : OrnivaColors.pureIvory)
        : context.ornivaColors.mutedText;

    final button = OrnivaScaleTap(
      onTap: enabled ? onPressed : null,
      child: AnimatedContainer(
        duration: OrnivaMotion.quick,
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 26),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: OrnivaRadius.button,
          boxShadow: enabled ? OrnivaShadows.soft(context) : const [],
        ),
        child: _ButtonContent(
          label: label,
          foregroundColor: fgColor,
          icon: icon,
          trailingIcon: trailingIcon,
          isLoading: isLoading,
        ),
      ),
    );

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// Metallic champagne-gold gradient button reserved for flagship actions
/// (e.g., "Book Private Viewing", "Add to Jewellery Box").
class OrnivaGoldButton extends StatelessWidget {
  const OrnivaGoldButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.isLoading = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool isLoading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;
    final fgColor = enabled
        ? OrnivaColors.espresso
        : context.ornivaColors.mutedText;

    final button = OrnivaScaleTap(
      onTap: enabled ? onPressed : null,
      child: AnimatedContainer(
        duration: OrnivaMotion.quick,
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 26),
        decoration: BoxDecoration(
          gradient: enabled ? OrnivaColors.champagneGradient : null,
          color: enabled ? null : context.ornivaColors.subtleSurface,
          borderRadius: OrnivaRadius.button,
          boxShadow: enabled ? OrnivaShadows.goldGlow(context) : const [],
        ),
        child: _ButtonContent(
          label: label,
          foregroundColor: fgColor,
          icon: icon,
          trailingIcon: trailingIcon,
          isLoading: isLoading,
        ),
      ),
    );

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// Refined hairline-bordered secondary button for calm supporting actions.
class OrnivaSecondaryButton extends StatelessWidget {
  const OrnivaSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final enabled = onPressed != null;
    final fgColor = enabled ? context.colorScheme.onSurface : ext.mutedText;

    final button = OrnivaScaleTap(
      onTap: onPressed,
      child: Container(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          color: ext.cardSurface,
          borderRadius: OrnivaRadius.button,
          border: Border.all(
            color: enabled ? ext.goldAccent : ext.hairlineBorder,
            width: OrnivaBorder.thin,
          ),
        ),
        child: _ButtonContent(
          label: label,
          foregroundColor: fgColor,
          icon: icon,
        ),
      ),
    );

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// Underlined editorial text link button.
class OrnivaTextButton extends StatelessWidget {
  const OrnivaTextButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.trailingIcon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? trailingIcon;

  @override
  Widget build(BuildContext context) {
    final goldText = context.ornivaColors.goldText;
    return OrnivaScaleTap(
      onTap: onPressed,
      pressedScale: 0.95,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: goldText.withValues(alpha: 0.65),
                    width: OrnivaBorder.hairline,
                  ),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(
                  label.toUpperCase(),
                  style: OrnivaTypography.buttonLabel(
                    fontSize: 11.5,
                    color: goldText,
                  ),
                ),
              ),
            ),
            if (trailingIcon != null) ...<Widget>[
              const SizedBox(width: 4),
              Icon(trailingIcon, size: 15, color: goldText),
            ],
          ],
        ),
      ),
    );
  }
}

/// Soft circular icon action button (wishlist, share, close, filter).
class OrnivaIconButton extends StatelessWidget {
  const OrnivaIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.size = 42,
    this.iconColor,
    this.backgroundColor,
    this.hasBorder = true,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final double size;
  final Color? iconColor;
  final Color? backgroundColor;
  final bool hasBorder;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final button = OrnivaScaleTap(
      onTap: onPressed,
      pressedScale: 0.92,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: backgroundColor ?? ext.cardSurface,
          border: hasBorder
              ? Border.all(
                  color: ext.hairlineBorder,
                  width: OrnivaBorder.hairline,
                )
              : null,
          boxShadow: OrnivaShadows.subtle(context),
        ),
        child: Icon(
          icon,
          size: size * 0.46,
          color: iconColor ?? context.colorScheme.onSurface,
        ),
      ),
    );

    if (tooltip != null && tooltip!.isNotEmpty) {
      return Tooltip(message: tooltip!, child: button);
    }
    return button;
  }
}

class _ButtonContent extends StatelessWidget {
  const _ButtonContent({
    required this.label,
    required this.foregroundColor,
    this.icon,
    this.trailingIcon,
    this.isLoading = false,
  });

  final String label;
  final Color foregroundColor;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Center(
        child: SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(foregroundColor),
          ),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        if (icon != null) ...<Widget>[
          Icon(icon, size: 17, color: foregroundColor),
          const SizedBox(width: OrnivaSpacing.sm),
        ],
        Flexible(
          child: Text(
            label.toUpperCase(),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            style: OrnivaTypography.buttonLabel(
              fontSize: 12.5,
              color: foregroundColor,
            ),
          ),
        ),
        if (trailingIcon != null) ...<Widget>[
          const SizedBox(width: OrnivaSpacing.sm),
          Icon(trailingIcon, size: 17, color: foregroundColor),
        ],
      ],
    );
  }
}
