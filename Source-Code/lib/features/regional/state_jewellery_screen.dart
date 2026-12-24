import 'package:material_ui/material_ui.dart';

import '../../core/design_system.dart';
import '../../models/jewellery_item.dart';
import '../../models/regional_heritage.dart';

/// Dedicated state heritage detail screen presenting accurate history,
/// signature regional ornaments with genuine photographs, and matching pieces
/// from the **ORNIVA** catalogue.
class StateJewelleryScreen extends StatelessWidget {
  const StateJewelleryScreen({
    super.key,
    required this.heritage,
    required this.savedIds,
    required this.onToggleSave,
    required this.onOpenItem,
  });

  final IndianStateHeritage heritage;
  final Set<String> savedIds;
  final ValueChanged<String> onToggleSave;
  final void Function(JewelleryItem item, {String? heroTag}) onOpenItem;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final matching = heritage.matchingCatalogueItems;

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: <Widget>[
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            stretch: true,
            leading: Padding(
              padding: const EdgeInsets.all(OrnivaSpacing.sm),
              child: OrnivaIconButton(
                size: 38,
                icon: OrnivaIcons.arrowBack,
                backgroundColor:
                    OrnivaColors.pureIvory.withValues(alpha: 0.90),
                iconColor: OrnivaColors.espresso,
                tooltip: 'Back',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  OrnivaJewelleryImage(
                    assetPath: heritage.heroAsset,
                    fallbackIconSize: 56,
                    semanticLabel: heritage.stateName,
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: <Color>[
                          OrnivaColors.espresso.withValues(alpha: 0.16),
                          OrnivaColors.espresso.withValues(alpha: 0.80),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: OrnivaSpacing.xl,
                    right: OrnivaSpacing.xl,
                    bottom: OrnivaSpacing.xl,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        OrnivaBadge(
                          label: '${heritage.zone} INDIA',
                          icon: Icons.location_on_outlined,
                        ),
                        const SizedBox(height: OrnivaSpacing.sm),
                        Text(
                          heritage.stateName,
                          style: context.textTheme.displayMedium?.copyWith(
                            color: OrnivaColors.pureIvory,
                            fontSize: 34,
                            height: 1.08,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          heritage.primaryCraft.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: OrnivaTypography.hallmark(
                            color: OrnivaColors.champagneLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              OrnivaSpacing.xl,
              OrnivaSpacing.xl,
              OrnivaSpacing.xl,
              OrnivaSpacing.section,
            ),
            sliver: SliverList(
              delegate: SliverChildListDelegate(<Widget>[
                // Heritage history card
                OrnivaCard(
                  gradient: ext.heroGradient,
                  padding: OrnivaSpacing.cardPaddingLarge,
                  borderColor: ext.goldAccent.withValues(alpha: 0.42),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'REGIONAL HERITAGE',
                        style: OrnivaTypography.overline(color: ext.goldText),
                      ),
                      const SizedBox(height: OrnivaSpacing.xs + 2),
                      Text(
                        heritage.motto,
                        style: context.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: OrnivaSpacing.sm),
                      Text(
                        heritage.history,
                        style:
                            context.textTheme.bodyMedium?.copyWith(height: 1.6),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: OrnivaSpacing.xxl),
                const OrnivaSectionHeader(
                  overline: 'Iconic Craft Forms',
                  title: 'Signature Ornaments',
                ),
                const SizedBox(height: OrnivaSpacing.md),

                for (final ornament in heritage.signatureOrnaments) ...<Widget>[
                  OrnivaCard(
                    padding: const EdgeInsets.all(OrnivaSpacing.md),
                    borderRadius: OrnivaRadius.cardLarge,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        OrnivaJewelleryImage(
                          assetPath: ornament.imageAsset,
                          width: 82,
                          height: 86,
                          borderRadius: OrnivaRadius.card,
                          fallbackIconSize: 28,
                          semanticLabel: ornament.name,
                        ),
                        const SizedBox(width: OrnivaSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                ornament.technique.toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: OrnivaTypography.hallmark(
                                  color: ext.goldText,
                                ).copyWith(fontSize: 8.8),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                ornament.name,
                                style: context.textTheme.headlineSmall
                                    ?.copyWith(fontSize: 19),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                ornament.description,
                                style: context.textTheme.bodySmall?.copyWith(
                                  height: 1.44,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: OrnivaSpacing.md),
                ],

                if (matching.isNotEmpty) ...<Widget>[
                  const SizedBox(height: OrnivaSpacing.lg),
                  OrnivaSectionHeader(
                    overline: 'In The Archive',
                    title: '${heritage.stateName} Pieces',
                  ),
                  const SizedBox(height: OrnivaSpacing.md),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: matching.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: OrnivaSpacing.md,
                      crossAxisSpacing: OrnivaSpacing.md,
                      childAspectRatio:
                          MediaQuery.sizeOf(context).width < 400 ? 0.50 : 0.56,
                    ),
                    itemBuilder: (context, index) {
                      final item = matching[index];
                      final prefix = 'state_${heritage.id}';
                      return OrnivaCatalogueCard(
                        item: item,
                        heroPrefix: prefix,
                        isSaved: savedIds.contains(item.id),
                        onWishlistTap: () => onToggleSave(item.id),
                        onTap: () => onOpenItem(
                          item,
                          heroTag: '${prefix}_${item.id}',
                        ),
                      );
                    },
                  ),
                ],
              ]),
            ),
          ),
        ],
      ),
    );
  }
}
