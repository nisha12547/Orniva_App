import 'package:material_ui/material_ui.dart';

import '../../core/design_system.dart';
import '../../core/utils/orniva_filters.dart';
import '../../core/utils/orniva_search.dart';
import '../../models/jewellery_item.dart';
import '../../widgets/orniva_filter_sheet.dart';

/// Explore tab — toggles seamlessly between the complete **2-column Jewellery
/// Catalogue** (with multi-select filters & sorting) and all **9 traditional
/// Jewellery Categories**, preserving state across tab switches.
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
  OrnivaFilterState _filterState = const OrnivaFilterState();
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

  List<JewelleryItem> _computeResults(OrnivaFilterState state) {
    final quickCategory = _categories[_selectedCategoryIndex];
    final normalized = _query.trim();
    var base = OrnivaCatalogue.itemsForCategory(quickCategory);
    if (normalized.isNotEmpty) {
      final matchedIds =
          OrnivaSearch.search(normalized).map((r) => r.item.id).toSet();
      base = base.where((item) => matchedIds.contains(item.id)).toList();
    }
    return state.apply(base);
  }

  void _openFilterSheet() {
    showOrnivaFilterSheet(
      context: context,
      initialState: _filterState,
      onChanged: (next) => setState(() => _filterState = next),
      resultCountFor: (candidate) => _computeResults(candidate).length,
    );
  }

  void _cycleSort() {
    const options = OrnivaSortOption.values;
    final nextIdx = (options.indexOf(_filterState.sort) + 1) % options.length;
    setState(() => _filterState = _filterState.copyWith(sort: options[nextIdx]));
  }

  void _clearAllSelections() {
    _searchController.clear();
    setState(() {
      _query = '';
      _selectedCategoryIndex = 0;
      _filterState = _filterState.clearAll();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = _computeResults(_filterState);
    final ext = context.ornivaColors;
    final width = MediaQuery.sizeOf(context).width;
    final double cardAspectRatio = width < 400 ? 0.50 : 0.56;
    final activeChipEntries = _buildActiveChips();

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

                  // Animated Catalogue / Categories switcher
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
                      onFilterTap: _openFilterSheet,
                    ),
                    const SizedBox(height: OrnivaSpacing.md),
                    OrnivaChipGroup(
                      items: _categories,
                      selectedIndex: _selectedCategoryIndex,
                      onSelected: (index) =>
                          setState(() => _selectedCategoryIndex = index),
                    ),
                    const SizedBox(height: OrnivaSpacing.md),

                    // Filters & Sort toolbar
                    Row(
                      children: <Widget>[
                        OrnivaScaleTap(
                          onTap: _openFilterSheet,
                          pressedScale: 0.96,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 13,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: _filterState.hasActiveFilters
                                  ? ext.goldTint
                                  : ext.cardSurface,
                              borderRadius: OrnivaRadius.chip,
                              border: Border.all(
                                color: _filterState.hasActiveFilters
                                    ? ext.goldAccent
                                    : ext.hairlineBorder,
                                width: OrnivaBorder.hairline,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Icon(
                                  OrnivaIcons.filter,
                                  size: 15,
                                  color: ext.goldText,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  _filterState.hasActiveFilters
                                      ? 'FILTERS (${_filterState.activeFilterCount})'
                                      : 'FILTERS',
                                  style: OrnivaTypography.hallmark(
                                    color: ext.goldText,
                                  ).copyWith(fontSize: 9.8),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: OrnivaSpacing.sm),
                        Flexible(
                          child: OrnivaScaleTap(
                            onTap: _cycleSort,
                            pressedScale: 0.96,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: ext.cardSurface,
                                borderRadius: OrnivaRadius.chip,
                                border: Border.all(
                                  color: ext.hairlineBorder,
                                  width: OrnivaBorder.hairline,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Icon(
                                    Icons.swap_vert_rounded,
                                    size: 15,
                                    color: ext.secondaryText,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      _filterState.sort.label.toUpperCase(),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: OrnivaTypography.hallmark(
                                        color: ext.secondaryText,
                                      ).copyWith(fontSize: 9.4),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: OrnivaSpacing.xs),
                        if (_filterState.hasActiveFilters ||
                            _query.trim().isNotEmpty ||
                            _selectedCategoryIndex != 0)
                          OrnivaTextButton(
                            label: 'Clear',
                            onPressed: _clearAllSelections,
                          ),
                      ],
                    ),

                    // Removable active multi-filter pills
                    if (activeChipEntries.isNotEmpty) ...<Widget>[
                      const SizedBox(height: OrnivaSpacing.sm),
                      Wrap(
                        spacing: OrnivaSpacing.xs + 2,
                        runSpacing: OrnivaSpacing.xs + 2,
                        children: activeChipEntries,
                      ),
                    ],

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
          // View Mode 0: Empty filtered state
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
                        'Try adjusting your filters or clear all selections.',
                        style: context.textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: OrnivaSpacing.lg),
                      OrnivaSecondaryButton(
                        label: 'Clear All Filters',
                        expand: false,
                        onPressed: _clearAllSelections,
                      ),
                    ],
                  ),
                ),
              ),
            )
          // View Mode 0: Live-filtered & sorted 2-column catalogue grid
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

  List<Widget> _buildActiveChips() {
    final ext = context.ornivaColors;
    final chips = <Widget>[];

    void addChip(String label, VoidCallback onRemove) {
      chips.add(
        GestureDetector(
          onTap: onRemove,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: ext.goldTint,
              borderRadius: OrnivaRadius.chip,
              border: Border.all(
                color: ext.goldAccent.withValues(alpha: 0.45),
                width: OrnivaBorder.hairline,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  label,
                  style: context.textTheme.labelSmall?.copyWith(
                    color: ext.goldText,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(OrnivaIcons.close, size: 12, color: ext.goldText),
              ],
            ),
          ),
        ),
      );
    }

    for (final c in _filterState.categories) {
      addChip(
        c,
        () => setState(() => _filterState = _filterState.toggleCategory(c)),
      );
    }
    for (final m in _filterState.materials) {
      addChip(
        m,
        () => setState(() => _filterState = _filterState.toggleMaterial(m)),
      );
    }
    for (final r in _filterState.regions) {
      addChip(
        r,
        () => setState(() => _filterState = _filterState.toggleRegion(r)),
      );
    }
    for (final o in _filterState.occasions) {
      addChip(
        o,
        () => setState(() => _filterState = _filterState.toggleOccasion(o)),
      );
    }
    return chips;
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
