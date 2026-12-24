import 'package:material_ui/material_ui.dart';

import '../../core/design_system.dart';
import '../../models/jewellery_item.dart';

/// Explore tab — showcases all **9 ORNIVA jewellery categories** with genuine
/// photographs and descriptions, plus live search and filter chips across the
/// full curated collection.
class ExploreTab extends StatefulWidget {
  const ExploreTab({
    super.key,
    required this.savedIds,
    required this.onToggleSave,
    required this.onOpenItem,
    required this.onOpenCategory,
    this.externalCategory,
    this.externalQuery,
    this.filterRequestId = 0,
  });

  final Set<String> savedIds;
  final ValueChanged<String> onToggleSave;
  final ValueChanged<JewelleryItem> onOpenItem;
  final ValueChanged<JewelleryCategory> onOpenCategory;
  final String? externalCategory;
  final String? externalQuery;
  final int filterRequestId;

  @override
  State<ExploreTab> createState() => _ExploreTabState();
}

class _ExploreTabState extends State<ExploreTab> {
  final TextEditingController _searchController = TextEditingController();
  int _selectedCategoryIndex = 0;
  String _query = '';

  static final List<String> _categories = <String>[
    'All',
    ...OrnivaCatalogue.categories.map((c) => c.name),
  ];

  @override
  void didUpdateWidget(covariant ExploreTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.filterRequestId != oldWidget.filterRequestId) {
      if (widget.externalCategory != null) {
        final idx = _categories.indexOf(widget.externalCategory!);
        _selectedCategoryIndex = idx >= 0 ? idx : 0;
      }
      if (widget.externalQuery != null) {
        _query = widget.externalQuery!;
        _searchController.text = _query;
      }
    }
  }

  List<JewelleryItem> get _filteredItems {
    final category = _categories[_selectedCategoryIndex];
    final normalized = _query.trim().toLowerCase();
    final base = OrnivaCatalogue.itemsForCategory(category);
    if (normalized.isEmpty) return base;
    return base.where((item) {
      return item.name.toLowerCase().contains(normalized) ||
          item.category.toLowerCase().contains(normalized) ||
          item.origin.toLowerCase().contains(normalized) ||
          item.craftTechnique.toLowerCase().contains(normalized);
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredItems;
    final ext = context.ornivaColors;
    final showCategoryDirectory =
        _selectedCategoryIndex == 0 && _query.trim().isEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('EXPLORE'),
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: <Widget>[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              OrnivaSpacing.xl,
              OrnivaSpacing.sm,
              OrnivaSpacing.xl,
              OrnivaSpacing.md,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'CURATED ARCHIVE',
                    style: OrnivaTypography.overline(color: ext.goldText),
                  ),
                  const SizedBox(height: OrnivaSpacing.xs),
                  Text(
                    'Jewellery Categories',
                    style: context.textTheme.headlineLarge,
                  ),
                  const SizedBox(height: OrnivaSpacing.lg),
                  OrnivaSearchBar(
                    controller: _searchController,
                    hintText: 'Search necklaces, jhumkas, nath, anklets…',
                    onChanged: (value) => setState(() => _query = value),
                  ),
                  const SizedBox(height: OrnivaSpacing.md),
                  OrnivaChipGroup(
                    items: _categories,
                    selectedIndex: _selectedCategoryIndex,
                    onSelected: (index) =>
                        setState(() => _selectedCategoryIndex = index),
                  ),
                ],
              ),
            ),
          ),

          // All 9 clickable category showcase cards with real photos & copy
          if (showCategoryDirectory)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                OrnivaSpacing.xl,
                OrnivaSpacing.xs,
                OrnivaSpacing.xl,
                OrnivaSpacing.xxl,
              ),
              sliver: SliverList.separated(
                itemCount: OrnivaCatalogue.categories.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: OrnivaSpacing.md),
                itemBuilder: (context, index) {
                  final cat = OrnivaCatalogue.categories[index];
                  final count =
                      OrnivaCatalogue.itemsForCategory(cat.name).length;
                  return _CategoryShowcaseCard(
                    category: cat,
                    pieceCount: count,
                    onTap: () => widget.onOpenCategory(cat),
                  );
                },
              ),
            ),

          // Section header above filtered creations grid
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              OrnivaSpacing.xl,
              OrnivaSpacing.xs,
              OrnivaSpacing.xl,
              OrnivaSpacing.md,
            ),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      showCategoryDirectory
                          ? 'All Creations'
                          : _categories[_selectedCategoryIndex],
                      style: context.textTheme.headlineMedium,
                    ),
                  ),
                  Text(
                    '${items.length} ${items.length == 1 ? 'creation' : 'creations'}',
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
                        size: 40,
                        color: ext.goldAccent.withValues(alpha: 0.7),
                      ),
                      const SizedBox(height: OrnivaSpacing.md),
                      Text(
                        'No matching creations',
                        style: context.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: OrnivaSpacing.xs),
                      Text(
                        'Try a different search term or reset your filter.',
                        style: context.textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: OrnivaSpacing.lg),
                      OrnivaSecondaryButton(
                        label: 'Reset Filters',
                        expand: false,
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _query = '';
                            _selectedCategoryIndex = 0;
                          });
                        },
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
                OrnivaSpacing.xs,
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
                      category: item.category,
                      price: item.priceLabel,
                      weightLabel: item.weightLabel,
                      hallmark: item.hallmark,
                      isWishlisted: widget.savedIds.contains(item.id),
                      onWishlistTap: () => widget.onToggleSave(item.id),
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

/// Editorial horizontal card representing one clickable jewellery category.
class _CategoryShowcaseCard extends StatelessWidget {
  const _CategoryShowcaseCard({
    required this.category,
    required this.pieceCount,
    required this.onTap,
  });

  final JewelleryCategory category;
  final int pieceCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    return OrnivaCard(
      onTap: onTap,
      padding: const EdgeInsets.all(OrnivaSpacing.md),
      borderRadius: OrnivaRadius.cardLarge,
      child: Row(
        children: <Widget>[
          OrnivaJewelleryImage(
            assetPath: category.imageAsset,
            width: 88,
            height: 98,
            borderRadius: OrnivaRadius.card,
            fallbackIconSize: 32,
            semanticLabel: category.name,
          ),
          const SizedBox(width: OrnivaSpacing.md + 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        category.tagline,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: OrnivaTypography.hallmark(color: ext.goldText)
                            .copyWith(fontSize: 9, letterSpacing: 1.2),
                      ),
                    ),
                    const SizedBox(width: OrnivaSpacing.xs),
                    OrnivaBadge(
                      label: '$pieceCount',
                      tone: OrnivaBadgeTone.champagne,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  category.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.headlineSmall?.copyWith(
                    fontSize: 20,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  category.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodySmall?.copyWith(height: 1.38),
                ),
              ],
            ),
          ),
          const SizedBox(width: OrnivaSpacing.xs),
          Icon(
            OrnivaIcons.chevronRight,
            size: 20,
            color: ext.goldText,
          ),
        ],
      ),
    );
  }
}
