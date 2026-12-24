import 'package:material_ui/material_ui.dart';

import '../core/theme/orniva_colors.dart';
import '../core/theme/orniva_icons.dart';
import '../core/theme/orniva_shadows.dart';
import '../core/theme/orniva_spacing.dart';
import '../core/theme/orniva_typography.dart';
import 'orniva_animations.dart';
import 'orniva_buttons.dart';
import 'orniva_decorative.dart';

/// Foundational rounded ivory/espresso card with hairline border & warm shadow.
class OrnivaCard extends StatelessWidget {
  const OrnivaCard({
    super.key,
    required this.child,
    this.padding = OrnivaSpacing.cardPadding,
    this.borderRadius,
    this.onTap,
    this.gradient,
    this.backgroundColor,
    this.borderColor,
    this.elevated = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius? borderRadius;
  final VoidCallback? onTap;
  final Gradient? gradient;
  final Color? backgroundColor;
  final Color? borderColor;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final radius = borderRadius ?? OrnivaRadius.card;

    final card = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: gradient == null ? (backgroundColor ?? ext.cardSurface) : null,
        gradient: gradient,
        borderRadius: radius,
        border: Border.all(
          color: borderColor ?? ext.hairlineBorder,
          width: OrnivaBorder.hairline,
        ),
        boxShadow: elevated
            ? OrnivaShadows.elevated(context)
            : OrnivaShadows.soft(context),
      ),
      child: child,
    );

    if (onTap == null) return card;
    return OrnivaScaleTap(
      onTap: onTap,
      borderRadius: radius,
      child: card,
    );
  }
}

/// Editorial dark-espresso prestige feature card for hero collections and drops.
class OrnivaFeatureCard extends StatelessWidget {
  const OrnivaFeatureCard({
    super.key,
    required this.overline,
    required this.title,
    required this.description,
    this.ctaLabel,
    this.onPressed,
    this.icon = OrnivaIcons.sparkle,
  });

  final String overline;
  final String title;
  final String description;
  final String? ctaLabel;
  final VoidCallback? onPressed;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: OrnivaColors.royalEspressoGradient,
        borderRadius: OrnivaRadius.cardLarge,
        border: Border.all(
          color: OrnivaColors.champagneGold.withValues(alpha: 0.35),
          width: OrnivaBorder.hairline,
        ),
        boxShadow: OrnivaShadows.elevated(context),
      ),
      child: Stack(
        children: <Widget>[
          Positioned(
            right: -18,
            top: -18,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: <Color>[
                    OrnivaColors.champagneGold.withValues(alpha: 0.22),
                    OrnivaColors.champagneGold.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(OrnivaSpacing.xxl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(
                      icon,
                      size: OrnivaIconSize.sm,
                      color: OrnivaColors.champagneLight,
                    ),
                    const SizedBox(width: OrnivaSpacing.sm),
                    Expanded(
                      child: Text(
                        overline.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: OrnivaTypography.overline(
                          color: OrnivaColors.champagneLight,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: OrnivaSpacing.md),
                Text(
                  title,
                  style: context.textTheme.displaySmall?.copyWith(
                    color: OrnivaColors.pureIvory,
                  ),
                ),
                const SizedBox(height: OrnivaSpacing.sm),
                Text(
                  description,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: OrnivaColors.darkCreamMuted,
                  ),
                ),
                if (ctaLabel != null && onPressed != null) ...<Widget>[
                  const SizedBox(height: OrnivaSpacing.xl),
                  OrnivaGoldButton(
                    label: ctaLabel!,
                    onPressed: onPressed,
                    trailingIcon: OrnivaIcons.arrowRight,
                    expand: false,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Reusable luxury jewellery piece card with hallmark badge, sculpted visual
/// placeholder/slot, animated wishlist heart, purity line, and tabular price.
class OrnivaJewelleryCard extends StatelessWidget {
  const OrnivaJewelleryCard({
    super.key,
    required this.name,
    required this.category,
    required this.price,
    this.hallmark = '22K BIS',
    this.weightLabel,
    this.isWishlisted = false,
    this.onWishlistTap,
    this.onTap,
    this.artwork,
  });

  final String name;
  final String category;
  final String price;
  final String hallmark;
  final String? weightLabel;
  final bool isWishlisted;
  final VoidCallback? onWishlistTap;
  final VoidCallback? onTap;
  final Widget? artwork;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;

    return OrnivaCard(
      onTap: onTap,
      padding: const EdgeInsets.all(OrnivaSpacing.md),
      borderRadius: OrnivaRadius.cardLarge,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Visual showcase frame
          AspectRatio(
            aspectRatio: 1.05,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: OrnivaRadius.card,
                gradient: ext.heroGradient,
                border: Border.all(
                  color: ext.hairlineBorder.withValues(alpha: 0.7),
                  width: OrnivaBorder.hairline,
                ),
              ),
              child: Stack(
                children: <Widget>[
                  Center(
                    child: artwork ??
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              OrnivaIcons.gem,
                              size: 40,
                              color: ext.goldAccent,
                            ),
                            const SizedBox(height: OrnivaSpacing.xs),
                            Text(
                              'ORNIVA',
                              style: OrnivaTypography.overline(
                                color: ext.goldText.withValues(alpha: 0.65),
                              ),
                            ),
                          ],
                        ),
                  ),
                  Positioned(
                    top: OrnivaSpacing.sm,
                    left: OrnivaSpacing.sm,
                    child: OrnivaBadge(
                      label: hallmark,
                      tone: OrnivaBadgeTone.champagne,
                    ),
                  ),
                  if (onWishlistTap != null)
                    Positioned(
                      top: OrnivaSpacing.xs + 2,
                      right: OrnivaSpacing.xs + 2,
                      child: OrnivaIconButton(
                        size: 32,
                        icon: isWishlisted
                            ? OrnivaIcons.wishlistFilled
                            : OrnivaIcons.wishlist,
                        iconColor: isWishlisted
                            ? OrnivaColors.rubyError
                            : ext.secondaryText,
                        onPressed: onWishlistTap,
                        tooltip: isWishlisted
                            ? 'Remove from wishlist'
                            : 'Save to wishlist',
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: OrnivaSpacing.md),
          Text(
            category.toUpperCase(),
            style: OrnivaTypography.overline(color: ext.goldText).copyWith(
              fontSize: 9.5,
              letterSpacing: 1.6,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: OrnivaSpacing.xs),
          Text(
            name,
            style: context.textTheme.headlineSmall?.copyWith(fontSize: 19),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: OrnivaSpacing.xs + 2),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  price,
                  style: OrnivaTypography.priceTagSmall(
                    color: context.colorScheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (weightLabel != null)
                Text(
                  weightLabel!,
                  style: context.textTheme.bodySmall,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Horizontal trust/service row card (e.g. "BIS Hallmarked", "Insured Vault").
class OrnivaInfoTile extends StatelessWidget {
  const OrnivaInfoTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    return OrnivaCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        horizontal: OrnivaSpacing.lg,
        vertical: OrnivaSpacing.md + 2,
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: ext.goldTint,
              borderRadius: OrnivaRadius.input,
              border: Border.all(
                color: ext.goldAccent.withValues(alpha: 0.3),
                width: OrnivaBorder.hairline,
              ),
            ),
            child: Icon(icon, size: 20, color: ext.goldText),
          ),
          const SizedBox(width: OrnivaSpacing.md + 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: context.textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(subtitle, style: context.textTheme.bodySmall),
              ],
            ),
          ),
          if (trailing != null)
            trailing!
          else if (onTap != null)
            Icon(
              OrnivaIcons.chevronRight,
              size: 20,
              color: ext.mutedText,
            ),
        ],
      ),
    );
  }
}
