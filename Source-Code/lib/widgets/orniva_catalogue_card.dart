import 'package:material_ui/material_ui.dart';

import '../core/design_system.dart';
import '../models/jewellery_item.dart';

/// Luxury two-column catalogue card showcasing a genuine Indian jewellery
/// photograph along with its **name**, **category**, **region**, and **short
/// description**, wired for smooth press micro-interactions and a `Hero`
/// flight transition to its detail page.
class OrnivaCatalogueCard extends StatelessWidget {
  const OrnivaCatalogueCard({
    super.key,
    required this.item,
    required this.isSaved,
    required this.onWishlistTap,
    required this.onTap,
    this.heroPrefix = 'catalogue',
  });

  final JewelleryItem item;
  final bool isSaved;
  final VoidCallback onWishlistTap;
  final VoidCallback onTap;
  final String heroPrefix;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final heroTag = '${heroPrefix}_${item.id}';

    return OrnivaCard(
      onTap: onTap,
      padding: const EdgeInsets.all(OrnivaSpacing.sm + 2),
      borderRadius: OrnivaRadius.cardLarge,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Framed genuine photograph with Hero flight + hallmark + wishlist
          AspectRatio(
            aspectRatio: 1.0,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                Hero(
                  tag: heroTag,
                  child: OrnivaJewelleryImage(
                    assetPath: item.imageAsset,
                    borderRadius: OrnivaRadius.card,
                    fallbackIconSize: 34,
                    semanticLabel: item.name,
                  ),
                ),
                Positioned(
                  top: OrnivaSpacing.xs + 2,
                  left: OrnivaSpacing.xs + 2,
                  child: OrnivaBadge(
                    label: item.hallmark,
                    tone: OrnivaBadgeTone.champagne,
                  ),
                ),
                Positioned(
                  top: OrnivaSpacing.xs,
                  right: OrnivaSpacing.xs,
                  child: OrnivaIconButton(
                    size: 30,
                    icon: isSaved
                        ? OrnivaIcons.wishlistFilled
                        : OrnivaIcons.wishlist,
                    iconColor: isSaved
                        ? OrnivaColors.rubyError
                        : OrnivaColors.espresso,
                    backgroundColor:
                        OrnivaColors.pureIvory.withValues(alpha: 0.90),
                    tooltip: isSaved ? 'Remove from saved' : 'Save piece',
                    onPressed: onWishlistTap,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: OrnivaSpacing.sm + 2),

          // Category eyebrow
          Text(
            item.category.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: OrnivaTypography.hallmark(color: ext.goldText).copyWith(
              fontSize: 8.8,
              letterSpacing: 1.3,
            ),
          ),
          const SizedBox(height: 3),

          // Jewellery name
          Text(
            item.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.headlineSmall?.copyWith(
              fontSize: 17.5,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 4),

          // Region / origin line
          Row(
            children: <Widget>[
              Icon(
                Icons.location_on_outlined,
                size: 12,
                color: ext.goldText,
              ),
              const SizedBox(width: 3),
              Expanded(
                child: Text(
                  item.origin,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodySmall?.copyWith(
                    fontSize: 10.8,
                    fontWeight: FontWeight.w500,
                    color: ext.secondaryText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),

          // Short heritage description
          Text(
            item.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.bodySmall?.copyWith(
              fontSize: 10.8,
              height: 1.34,
              color: ext.mutedText,
            ),
          ),

          const Spacer(),
          const SizedBox(height: 6),

          // Price & detail arrow footer
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  item.priceLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: OrnivaTypography.priceTagSmall(
                    color: context.colorScheme.onSurface,
                  ).copyWith(fontSize: 13.5),
                ),
              ),
              Icon(
                OrnivaIcons.arrowRight,
                size: 14,
                color: ext.goldText,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
