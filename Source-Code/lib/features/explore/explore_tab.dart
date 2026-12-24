import 'package:material_ui/material_ui.dart';

import '../../core/design_system.dart';
import '../../models/jewellery_item.dart';

/// Explore tab — searchable, filterable traditional jewellery catalogue whose
/// query, selected category chip, and scroll offset stay intact across tab
/// switches inside [IndexedStack].
class ExploreTab extends StatefulWidget {
  const ExploreTab({
    super.key,
    required this.savedIds,
    required this.onToggleSave,
    required this.onOpenItem,
    this.externalCategory,
    this.externalQuery,
    this.filterRequestId = 0,
  });

  final Set<String> savedIds;
  final ValueChanged<String> onToggleSave;
  final ValueChanged<JewelleryItem> onOpenItem;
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

  static const List<String> _categories = <String>[
    'All',
    'Bridal',
    'Polki',
    'Kundan',
    'Temple',
    'Bangles',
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
    return OrnivaCatalogue.items.where((item) {
      final matchesCategory = category == 'All' || item.category == category;
      final matchesQuery = normalized.isEmpty ||
          item.name.toLowerCase().contains(normalized) ||
          item.category.toLowerCase().contains(normalized) ||
          item.origin.toLowerCase().contains(normalized);
      return matchesCategory && matchesQuery;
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
                    'Traditional Collections',
                    style: context.textTheme.headlineLarge,
                  ),
                  const SizedBox(height: OrnivaSpacing.lg),
                  OrnivaSearchBar(
                    controller: _searchController,
                    onChanged: (value) => setState(() => _query = value),
                  ),
                  const SizedBox(height: OrnivaSpacing.md),
                  OrnivaChipGroup(
                    items: _categories,
                    selectedIndex: _selectedCategoryIndex,
                    onSelected: (index) =>
                        setState(() => _selectedCategoryIndex = index),
                  ),
                  const SizedBox(height: OrnivaSpacing.md),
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
                      artwork: item.imageAsset != null
                          ? ClipRRect(
                              borderRadius: OrnivaRadius.card,
                              child: Image.asset(
                                item.imageAsset!,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: double.infinity,
                                errorBuilder: (_, _, _) => DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: ext.heroGradient,
                                  ),
                                  child: Icon(
                                    OrnivaIcons.gem,
                                    color: ext.goldAccent,
                                  ),
                                ),
                              ),
                            )
                          : null,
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
