import 'package:material_ui/material_ui.dart';

import '../../core/design_system.dart';
import '../../models/jewellery_item.dart';

/// Dedicated collection page opened when tapping any of the 9 **ORNIVA**
/// jewellery categories.
class CategoryCollectionScreen extends StatefulWidget {
  const CategoryCollectionScreen({
    super.key,
    required this.category,
    required this.savedIds,
    required this.onToggleSave,
    required this.onOpenItem,
  });

  final JewelleryCategory category;
  final Set<String> savedIds;
  final ValueChanged<String> onToggleSave;
  final ValueChanged<JewelleryItem> onOpenItem;

  @override
  State<CategoryCollectionScreen> createState() =>
      _CategoryCollectionScreenState();
}

class _CategoryCollectionScreenState extends State<CategoryCollectionScreen> {
  int _selectedFilter = 0;
  static const List<String> _filters = <String>['All', '22K BIS', '18K GOLD'];

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final allItems = OrnivaCatalogue.itemsForCategory(widget.category.name);
    final activeFilter = _filters[_selectedFilter];
    final items = activeFilter == 'All'
        ? allItems
        : allItems.where((i) => i.hallmark == activeFilter).toList();

    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: OrnivaSpacing.md),
          child: Center(
            child: OrnivaIconButton(
              size: 38,
              icon: OrnivaIcons.arrowBack,
              onPressed: () => Navigator.of(context).pop(),
              tooltip: 'Back',
            ),
          ),
        ),
        title: Text(widget.category.name.toUpperCase()),
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: <Widget>[
          // Hero photograph banner with editorial copy
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              OrnivaSpacing.xl,
              OrnivaSpacing.sm,
              OrnivaSpacing.xl,
              OrnivaSpacing.lg,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SizedBox(
                    height: 220,
                    width: double.infinity,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: OrnivaRadius.cardLarge,
                        border: Border.all(
                          color: ext.goldAccent.withValues(alpha: 0.45),
                          width: OrnivaBorder.hairline,
                        ),
                        boxShadow: OrnivaShadows.elevated(context),
                      ),
                      child: ClipRRect(
                        borderRadius: OrnivaRadius.cardLarge,
                        child: Stack(
                          fit: StackFit.expand,
                          children: <Widget>[
                            OrnivaJewelleryImage(
                              assetPath: widget.category.imageAsset,
                              fallbackIconSize: 48,
                              semanticLabel: widget.category.name,
                            ),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: <Color>[
                                    OrnivaColors.espresso
                                        .withValues(alpha: 0.08),
                                    OrnivaColors.espresso
                                        .withValues(alpha: 0.80),
                                  ],
                                ),
                              ),
                            ),
                            Positioned(
                              top: OrnivaSpacing.md,
                              left: OrnivaSpacing.md,
                              child: OrnivaBadge(label: widget.category.tagline),
                            ),
                            Positioned(
                              left: OrnivaSpacing.lg,
                              right: OrnivaSpacing.lg,
                              bottom: OrnivaSpacing.lg,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    widget.category.name,
                                    style: context.textTheme.displaySmall
                                        ?.copyWith(
                                      color: OrnivaColors.pureIvory,
                                      fontSize: 28,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    widget.category.originHint.toUpperCase(),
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
                  ),
                  const SizedBox(height: OrnivaSpacing.lg),
                  Text(
                    widget.category.description,
                    style: context.textTheme.bodyMedium?.copyWith(height: 1.55),
                  ),
                  const SizedBox(height: OrnivaSpacing.lg),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: OrnivaChipGroup(
                          items: _filters,
                          selectedIndex: _selectedFilter,
                          onSelected: (index) =>
                              setState(() => _selectedFilter = index),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: OrnivaSpacing.md),
                  Text(
                    '${items.length} ${items.length == 1 ? 'creation' : 'creations'} in ${widget.category.name}',
                    style: context.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),

          if (items.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: OrnivaSpacing.screenPadding,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        OrnivaIcons.gem,
                        size: 38,
                        color: ext.goldAccent,
                      ),
                      const SizedBox(height: OrnivaSpacing.sm),
                      Text(
                        'No pieces for this purity filter',
                        style: context.textTheme.headlineSmall,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: OrnivaSpacing.md),
                      OrnivaSecondaryButton(
                        label: 'Show All',
                        expand: false,
                        onPressed: () => setState(() => _selectedFilter = 0),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                OrnivaSpacing.xl,
                0,
                OrnivaSpacing.xl,
                OrnivaSpacing.xxxl,
              ),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 260,
                  mainAxisSpacing: OrnivaSpacing.md,
                  crossAxisSpacing: OrnivaSpacing.md,
                  childAspectRatio: 0.67,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final item = items[index];
                    return OrnivaJewelleryCard(
                      name: item.name,
                      category: item.origin,
                      price: item.priceLabel,
                      weightLabel: item.weightLabel,
                      hallmark: item.hallmark,
                      isWishlisted: widget.savedIds.contains(item.id),
                      onWishlistTap: () {
                        widget.onToggleSave(item.id);
                        setState(() {});
                      },
                      onTap: () => widget.onOpenItem(item),
                      artwork: OrnivaJewelleryImage(
                        assetPath: item.imageAsset,
                        borderRadius: OrnivaRadius.card,
                        width: double.infinity,
                        height: double.infinity,
                        fallbackIconSize: 38,
                        semanticLabel: item.name,
                      ),
                    );
                  },
                  childCount: items.length,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
