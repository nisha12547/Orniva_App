import 'package:material_ui/material_ui.dart';

import '../../core/design_system.dart';
import '../../models/jewellery_item.dart';

/// Home tab — editorial overview with hero showcase, signature creations,
/// and maison assurances.
class HomeTab extends StatelessWidget {
  const HomeTab({
    super.key,
    required this.savedIds,
    required this.onToggleSave,
    required this.onOpenExplore,
    required this.onOpenStudio,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  final Set<String> savedIds;
  final ValueChanged<String> onToggleSave;
  final VoidCallback onOpenExplore;
  final VoidCallback onOpenStudio;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final featured = OrnivaCatalogue.items.take(2).toList();

    return Scaffold(
      appBar: AppBar(
        title: const OrnivaBrandWordmark(fontSize: 21, showCrest: false),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: OrnivaSpacing.md),
            child: Center(
              child: OrnivaIconButton(
                size: 38,
                icon: isDarkMode ? OrnivaIcons.lightMode : OrnivaIcons.darkMode,
                iconColor: ext.goldText,
                onPressed: onToggleTheme,
                tooltip: isDarkMode
                    ? 'Switch to Ivory Light'
                    : 'Switch to Velvet Dark',
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          OrnivaSpacing.xl,
          OrnivaSpacing.sm,
          OrnivaSpacing.xl,
          OrnivaSpacing.xxxl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            OrnivaFadeSlideIn(
              child: OrnivaFeatureCard(
                overline: 'Welcome Back • ORNIVA',
                title: 'The Royal Polki Edit',
                description:
                    'Hand-set uncut diamonds framed in champagne gold and heirloom ivory craft.',
                ctaLabel: 'Explore Collection',
                onPressed: onOpenExplore,
              ),
            ),
            const OrnivaOrnamentalDivider(verticalPadding: OrnivaSpacing.xl),
            OrnivaSectionHeader(
              overline: 'Curated For You',
              title: 'Signature Pieces',
              actionLabel: 'View All',
              onAction: onOpenExplore,
            ),
            const SizedBox(height: OrnivaSpacing.lg),
            Row(
              children: <Widget>[
                for (int i = 0; i < featured.length; i++) ...<Widget>[
                  if (i > 0) const SizedBox(width: OrnivaSpacing.md),
                  Expanded(
                    child: OrnivaJewelleryCard(
                      name: featured[i].name,
                      category: featured[i].category,
                      price: featured[i].priceLabel,
                      weightLabel: featured[i].weightLabel,
                      hallmark: featured[i].hallmark,
                      isWishlisted: savedIds.contains(featured[i].id),
                      onWishlistTap: () => onToggleSave(featured[i].id),
                      artwork: featured[i].imageAsset != null
                          ? ClipRRect(
                              borderRadius: OrnivaRadius.card,
                              child: Image.asset(
                                featured[i].imageAsset!,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: double.infinity,
                              ),
                            )
                          : null,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: OrnivaSpacing.xxl),
            OrnivaInfoTile(
              icon: OrnivaIcons.sparkle,
              title: 'Bespoke Design Studio',
              subtitle: 'Compose metal tone, silhouette & heritage gemstones.',
              onTap: onOpenStudio,
            ),
            const SizedBox(height: OrnivaSpacing.md),
            const OrnivaInfoTile(
              icon: OrnivaIcons.certificate,
              title: 'BIS 916 Certified Purity',
              subtitle: 'Every heirloom creation carries HUID hallmark assurance.',
            ),
          ],
        ),
      ),
    );
  }
}
