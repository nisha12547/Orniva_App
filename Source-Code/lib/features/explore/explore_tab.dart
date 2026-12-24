import 'package:material_ui/material_ui.dart';

import '../../core/design_system.dart';
import '../../core/utils/orniva_search.dart';
import '../../models/jewellery_item.dart';

/// Explore tab — toggles seamlessly between the complete **2-column Jewellery
/// Catalogue** and all **9 traditional Jewellery Categories**, preserving
/// search query, active filter, and view mode across tab switches.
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
  final void Function(JewelleryItem item, {String? heroTag}) onOpenItem;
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
  int _viewMode = 0; // 0 = Catalogue (2-col grid), 1 = Categories (9 cards)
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
      _viewMode = 0;
    }
  }

  List<JewelleryItem> get _filteredItems {
    final category = _categories[_selectedCategoryIndex];
    final normalized = _query.trim();
    final base = OrnivaCatalogue.itemsForCategory(category);
    if (normalized.isEmpty) return base;
    final matchedIds = OrnivaSearch.search(normalized)
        .map((r) => r.item.id)
        .toSet();
    return base.where((item) => matchedIds.contains(item.id)).toList();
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
    final width = MediaQuery.sizeOf(context).width;
    // Balanced 2-column aspect ratio tuned so card content never overflows
    final double cardAspectRatio = width < 400 ? 0.50 : 0.56;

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
                    'ORNIVA ARCHIVE',
                    style: OrnivaTypography.overline(color: ext.goldText),
                  ),
                  const SizedBox(height: OrnivaSpacing.xs),
                  Text(
                    _viewMode == 0
                        ? 'Jewellery Catalogue'
                        : 'Jewellery Categories',
                    style: context.textTheme.headlineLarge,
                  ),
                  const SizedBox(height: OrnivaSpacing.lg),

                  // Sleek animated Catalogue / Categories switcher
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: ext.subtleSurface,
                      borderRadius: OrnivaRadius.button,
                      border: Border.all(
                        color: ext.hairlineBorder,
                        width: OrnivaBorder.hairline,
                      ),
                    ),
                    child: Row(
                      children: <Widget>[
                        _ModePill(
                          label: 'Catalogue',
                          icon: OrnivaIcons.collection,
                          selected: _viewMode == 0,
                          onTap: () => setState(() => _viewMode = 0),
                        ),
                        _ModePill(
                          label: 'Categories',
                          icon: OrnivaIcons.gem,
                          selected: _viewMode == 1,
                          onTap: () => setState(() => _viewMode = 1),
                        ),
                      ],
                    ),
                  ),

                  if (_viewMode == 0) ...<Widget>[
                    const SizedBox(height: OrnivaSpacing.md),
                    OrnivaSearchBar(
                      controller: _searchController,
                      hintText: 'Search name, category, material, region…',
                      onChanged: (value) => setState(() => _query = value),
                      onFilterTap: _query.trim().isNotEmpty
                          ? () {
                              _searchController.clear();
                              setState(() => _query = '');
                            }
                          : null,
                    ),
                    const SizedBox(height: OrnivaSpacing.md),
                    OrnivaChipGroup(
                      items: _categories,
                      selectedIndex: _selectedCategoryIndex,
                      onSelected: (index) =>
                          setState(() => _selectedCategoryIndex = index),
                    ),
                    const SizedBox(height: OrnivaSpacing.md),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            _categories[_selectedCategoryIndex] == 'All'
                                ? 'All Traditional Ornaments'
                                : _categories[_selectedCategoryIndex],
                            style: context.textTheme.titleSmall,
                          ),
                        ),
                        Text(
                          '${items.length} ${items.length == 1 ? 'creation' : 'creations'}',
                          style: context.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),

          // View Mode 1: All 9 clickable category showcase cards
          if (_viewMode == 1)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                OrnivaSpacing.xl,
                OrnivaSpacing.xs,
                OrnivaSpacing.xl,
                OrnivaSpacing.xxxl,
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
            )
          // View Mode 0: Empty search state
          else if (items.isEmpty)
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
          // View Mode 0: Complete attractive 2-column catalogue grid
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                OrnivaSpacing.xl,
                OrnivaSpacing.xs,
                OrnivaSpacing.xl,
                OrnivaSpacing.xxxl,
              ),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: OrnivaSpacing.md,
                  crossAxisSpacing: OrnivaSpacing.md,
                  childAspectRatio: cardAspectRatio,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final item = items[index];
                    const prefix = 'explore_cat';
                    return OrnivaCatalogueCard(
                      item: item,
                      heroPrefix: prefix,
                      isSaved: widget.savedIds.contains(item.id),
                      onWishlistTap: () => widget.onToggleSave(item.id),
                      onTap: () => widget.onOpenItem(
                        item,
                        heroTag: '${prefix}_${item.id}',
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

class _ModePill extends StatelessWidget {
  const _ModePill({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final fg = selected
        ? (context.isDarkMode ? OrnivaColors.espresso : OrnivaColors.pureIvory)
        : ext.secondaryText;

    return Expanded(
      child: OrnivaScaleTap(
        onTap: onTap,
        pressedScale: 0.97,
        child: AnimatedContainer(
          duration: OrnivaMotion.standard,
          curve: OrnivaMotion.silkOut,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected
                ? (context.isDarkMode
                    ? OrnivaColors.darkChampagne
                    : OrnivaColors.richBrown)
                : Colors.transparent,
            borderRadius: OrnivaRadius.button,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(icon, size: 16, color: fg),
              const SizedBox(width: 6),
              Text(
                label.toUpperCase(),
                style: OrnivaTypography.hallmark(color: fg).copyWith(
                  fontSize: 10.5,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
        ),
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
