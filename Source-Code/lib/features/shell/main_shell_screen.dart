import 'package:material_ui/material_ui.dart';

import '../../core/design_system.dart';
import '../../core/storage/orniva_preferences.dart';
import '../../models/jewellery_item.dart';
import '../catalogue/jewellery_detail_screen.dart';
import '../categories/category_collection_screen.dart';
import '../comparison/jewellery_comparison_screen.dart';
import '../design_studio/design_studio_tab.dart';
import '../explore/explore_tab.dart';
import '../home/home_tab.dart';
import '../profile/profile_tab.dart';
import '../regional/regional_explorer_screen.dart';
import '../saved/saved_tab.dart';
import '../search/jewellery_search_screen.dart';
import '../splash/splash_screen.dart';

/// Root 5-tab navigation shell for **ORNIVA**.
///
/// Uses [IndexedStack] so every tab (`Home`, `Explore`, `Design Studio`,
/// `Saved`, `Profile`) preserves its scroll offset, search query, active
/// filters, and selections whenever the user switches tabs.
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({
    super.key,
    required this.preferences,
    required this.isDarkMode,
    required this.onToggleTheme,
    this.initialIndex = 0,
  });

  final OrnivaPreferences preferences;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final int initialIndex;

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  late int _currentIndex = widget.initialIndex;

  // Shared offline state persisted locally & synced across all tabs.
  Set<String> _savedIds = <String>{'maharani-haar'};
  List<String> _recentlyViewedIds = <String>[
    'noor-polki-pendant',
    'rajwada-choker',
  ];
  String _patronName = 'Guest';

  // External filter request forwarded from Home -> Explore.
  int _exploreFilterRequestId = 0;
  String? _exploreExternalCategory;
  String? _exploreExternalQuery;

  @override
  void initState() {
    super.initState();
    _hydrateLocalState();
  }

  Future<void> _hydrateLocalState() async {
    final name = await widget.preferences.getPatronName();
    final recent = await widget.preferences.getRecentlyViewedIds();
    final favourites = await widget.preferences.getFavouriteIds();
    if (!mounted) return;
    setState(() {
      _patronName = name;
      if (recent.isNotEmpty) {
        _recentlyViewedIds = recent;
      }
      if (favourites != null) {
        _savedIds = favourites.toSet();
      }
    });
  }

  void _selectTab(int index) {
    if (_currentIndex == index) return;
    setState(() => _currentIndex = index);
  }

  void _toggleSaved(String itemId) {
    final updated = Set<String>.from(_savedIds);
    if (!updated.add(itemId)) {
      updated.remove(itemId);
    }
    setState(() => _savedIds = updated);
    widget.preferences.setFavouriteIds(updated.toList());
  }

  void _clearAllSaved() {
    setState(() => _savedIds = <String>{});
    widget.preferences.setFavouriteIds(const <String>[]);
  }

  void _updatePatronName(String name) {
    final cleaned = name.trim().isEmpty ? 'Guest' : name.trim();
    setState(() => _patronName = cleaned);
    widget.preferences.setPatronName(cleaned);
  }

  void _recordRecentlyViewed(String itemId) {
    final updated = <String>[
      itemId,
      ..._recentlyViewedIds.where((id) => id != itemId),
    ].take(6).toList();
    setState(() => _recentlyViewedIds = updated);
    widget.preferences.setRecentlyViewedIds(updated);
  }

  void _clearRecentlyViewed() {
    setState(() => _recentlyViewedIds = <String>[]);
    widget.preferences.setRecentlyViewedIds(const <String>[]);
  }

  void _openItemDetail(JewelleryItem item, {String? heroTag}) {
    _recordRecentlyViewed(item.id);
    Navigator.of(context).push(
      ornivaSilkRoute<void>(
        JewelleryDetailScreen(
          item: item,
          isSaved: _savedIds.contains(item.id),
          savedIds: _savedIds,
          onToggleSave: _toggleSaved,
          onCustomizeInStudio: () => _selectTab(2),
          onOpenRelated: (other) => _recordRecentlyViewed(other.id),
          onCompare: _openComparison,
          heroTag: heroTag,
        ),
      ),
    );
  }

  void _openCategoryCollection(JewelleryCategory category) {
    Navigator.of(context).push(
      ornivaSilkRoute<void>(
        CategoryCollectionScreen(
          category: category,
          savedIds: _savedIds,
          onToggleSave: _toggleSaved,
          onOpenItem: _openItemDetail,
        ),
      ),
    );
  }

  void _openComparison([JewelleryItem? firstItem, JewelleryItem? secondItem]) {
    Navigator.of(context).push(
      ornivaSilkRoute<void>(
        JewelleryComparisonScreen(
          savedIds: _savedIds,
          onToggleSave: _toggleSaved,
          onOpenItem: _openItemDetail,
          initialFirstItem: firstItem,
          initialSecondItem: secondItem,
        ),
      ),
    );
  }

  void _openRegionalExplorer() {
    Navigator.of(context).push(
      ornivaSilkRoute<void>(
        RegionalExplorerScreen(
          savedIds: _savedIds,
          onToggleSave: _toggleSaved,
          onOpenItem: _openItemDetail,
        ),
      ),
    );
  }

  void _openSearchScreen([String initialQuery = '']) {
    Navigator.of(context).push(
      ornivaSilkRoute<void>(
        JewellerySearchScreen(
          preferences: widget.preferences,
          savedIds: _savedIds,
          onToggleSave: _toggleSaved,
          onOpenItem: _openItemDetail,
          initialQuery: initialQuery,
        ),
      ),
    );
  }

  void _openExploreWithFilter({String? category, String? query}) {
    setState(() {
      _exploreExternalCategory = category;
      _exploreExternalQuery = query;
      _exploreFilterRequestId++;
      _currentIndex = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: <Widget>[
          HomeTab(
            patronName: _patronName,
            onUpdatePatronName: _updatePatronName,
            savedIds: _savedIds,
            recentlyViewedIds: _recentlyViewedIds,
            onToggleSave: _toggleSaved,
            onOpenItem: _openItemDetail,
            onClearRecentlyViewed: _clearRecentlyViewed,
            onSearchSubmit: _openSearchScreen,
            onSelectCategory: (category) =>
                _openExploreWithFilter(category: category, query: ''),
            onOpenCategory: _openCategoryCollection,
            onOpenExplore: () => _selectTab(1),
            onOpenStudio: () => _selectTab(2),
            onOpenRegional: _openRegionalExplorer,
            onOpenComparison: () => _openComparison(),
            isDarkMode: widget.isDarkMode,
            onToggleTheme: widget.onToggleTheme,
          ),
          ExploreTab(
            savedIds: _savedIds,
            onToggleSave: _toggleSaved,
            onOpenItem: _openItemDetail,
            onOpenCategory: _openCategoryCollection,
            externalCategory: _exploreExternalCategory,
            externalQuery: _exploreExternalQuery,
            filterRequestId: _exploreFilterRequestId,
          ),
          const DesignStudioTab(),
          SavedTab(
            savedIds: _savedIds,
            onToggleSave: _toggleSaved,
            onClearAll: _clearAllSaved,
            onOpenItem: _openItemDetail,
            onOpenExplore: () => _selectTab(1),
            onOpenRegional: _openRegionalExplorer,
            onComparePair: (first, second) => _openComparison(first, second),
          ),
          ProfileTab(
            preferences: widget.preferences,
            isDarkMode: widget.isDarkMode,
            onToggleTheme: widget.onToggleTheme,
            savedCount: _savedIds.length,
            patronName: _patronName,
            onOpenRegional: _openRegionalExplorer,
            onOpenComparison: () => _openComparison(),
          ),
        ],
      ),
      bottomNavigationBar: OrnivaBottomNavBar(
        currentIndex: _currentIndex,
        savedCount: _savedIds.length,
        onTap: _selectTab,
      ),
    );
  }
}
