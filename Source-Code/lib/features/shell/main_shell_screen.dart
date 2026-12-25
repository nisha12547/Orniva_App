import 'package:material_ui/material_ui.dart';

import '../../core/design_system.dart';
import '../../core/storage/orniva_preferences.dart';
import '../../models/jewellery_item.dart';
import '../../models/personal_collection.dart';
import '../../models/user_profile.dart';
import '../../widgets/orniva_collection_picker_sheet.dart';
import '../catalogue/jewellery_detail_screen.dart';
import '../categories/category_collection_screen.dart';
import '../collections/personal_collection_detail_screen.dart';
import '../comparison/jewellery_comparison_screen.dart';
import '../design_studio/design_studio_tab.dart';
import '../design_studio/my_designs_gallery_screen.dart';
import '../explore/explore_tab.dart';
import '../facts/jewellery_facts_screen.dart';
import '../history/recently_viewed_screen.dart';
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
  Set<String> _savedFactIds = <String>{};
  List<PersonalCollection> _collections =
      PersonalCollection.starterCollections;
  List<CreatedDesign> _createdDesigns = const <CreatedDesign>[];
  OrnivaUserPreferences _userPreferences = const OrnivaUserPreferences();
  QuizAchievements _quizAchievements = const QuizAchievements();
  String? _profilePhotoBase64;
  List<String> _recentlyViewedIds = <String>[
    'noor-polki-pendant',
    'rajwada-choker',
  ];
  String _patronName = 'Guest';

  // External filter request forwarded from Home -> Explore.
  int _exploreFilterRequestId = 0;
  String? _exploreExternalCategory;
  String? _exploreExternalQuery;

  // Saved design reopen request forwarded from My Designs -> Design Studio.
  CreatedDesign? _designToEdit;
  int _designEditRequestId = 0;

  @override
  void initState() {
    super.initState();
    _hydrateLocalState();
  }

  Future<void> _hydrateLocalState() async {
    final name = await widget.preferences.getPatronName();
    final recent = await widget.preferences.getRecentlyViewedIds();
    final favourites = await widget.preferences.getFavouriteIds();
    final collections = await widget.preferences.getPersonalCollections();
    final photo = await widget.preferences.getProfilePhotoBase64();
    final userPrefs = await widget.preferences.getUserPreferences();
    final designs = await widget.preferences.getCreatedDesigns();
    final quiz = await widget.preferences.getQuizAchievements();
    final savedFacts = await widget.preferences.getSavedFactIds();
    if (!mounted) return;
    setState(() {
      _patronName = name;
      if (recent != null) {
        _recentlyViewedIds = recent;
      }
      if (favourites != null) {
        _savedIds = favourites.toSet();
      }
      if (collections != null) {
        _collections = collections;
      }
      _profilePhotoBase64 = photo;
      _userPreferences = userPrefs;
      _createdDesigns = designs;
      _quizAchievements = quiz;
      _savedFactIds = savedFacts.toSet();
    });
  }

  void _updateProfilePhoto(String? base64Data) {
    setState(() => _profilePhotoBase64 = base64Data);
    widget.preferences.setProfilePhotoBase64(base64Data);
  }

  void _updateUserPreferences(OrnivaUserPreferences next) {
    setState(() => _userPreferences = next);
    widget.preferences.setUserPreferences(next);
  }

  void _saveCreatedDesign(CreatedDesign design) {
    final existingIdx = _createdDesigns.indexWhere((d) => d.id == design.id);
    final updated = <CreatedDesign>[
      design,
      if (existingIdx >= 0)
        ..._createdDesigns.where((d) => d.id != design.id)
      else
        ..._createdDesigns,
    ];
    setState(() => _createdDesigns = updated);
    widget.preferences.setCreatedDesigns(updated);
  }

  void _reopenDesignForEdit(CreatedDesign design) {
    setState(() {
      _designToEdit = design;
      _designEditRequestId++;
      _currentIndex = 2;
    });
  }

  void _openMyDesignsGallery() {
    Navigator.of(context).push(
      ornivaSilkRoute<void>(
        MyDesignsGalleryScreen(
          getDesigns: () => _createdDesigns,
          onEditDesign: _reopenDesignForEdit,
          onDeleteDesign: _deleteCreatedDesign,
          onCreateNew: () => _selectTab(2),
        ),
      ),
    );
  }

  void _deleteCreatedDesign(String id) {
    final updated = _createdDesigns.where((d) => d.id != id).toList();
    setState(() => _createdDesigns = updated);
    widget.preferences.setCreatedDesigns(updated);
  }

  Future<void> _recordQuizCompleted(int score) async {
    final updated = await widget.preferences.recordQuizResult(score);
    if (!mounted) return;
    setState(() => _quizAchievements = updated);
  }

  void _saveCollections(List<PersonalCollection> next) {
    setState(() => _collections = next);
    widget.preferences.setPersonalCollections(next);
  }

  void _createCollection(String name) {
    final id = 'col_${DateTime.now().microsecondsSinceEpoch}';
    final created = PersonalCollection(
      id: id,
      name: name.trim(),
      itemIds: const <String>[],
      createdAtIso: DateTime.now().toIso8601String(),
    );
    _saveCollections(<PersonalCollection>[created, ..._collections]);
  }

  void _renameCollection(String id, String newName) {
    final updated = _collections
        .map((c) => c.id == id ? c.copyWith(name: newName.trim()) : c)
        .toList();
    _saveCollections(updated);
  }

  void _deleteCollection(String id) {
    _saveCollections(_collections.where((c) => c.id != id).toList());
  }

  void _toggleItemInCollection(String collectionId, String itemId) {
    final updated = _collections.map((c) {
      if (c.id != collectionId) return c;
      final ids = List<String>.from(c.itemIds);
      if (!ids.remove(itemId)) {
        ids.insert(0, itemId);
      }
      return c.copyWith(itemIds: ids);
    }).toList();
    _saveCollections(updated);
  }

  PersonalCollection? _findCollection(String id) {
    for (final col in _collections) {
      if (col.id == id) return col;
    }
    return null;
  }

  void _openPersonalCollection(PersonalCollection col) {
    Navigator.of(context).push(
      ornivaSilkRoute<void>(
        PersonalCollectionDetailScreen(
          collectionId: col.id,
          getCollection: _findCollection,
          onRename: _renameCollection,
          onDelete: _deleteCollection,
          onToggleItem: _toggleItemInCollection,
          onOpenItem: _openItemDetail,
        ),
      ),
    );
  }

  void _openAddToCollectionSheet(JewelleryItem item) {
    showAddToCollectionSheet(
      context: context,
      item: item,
      getCollections: () => _collections,
      onCreateCollection: _createCollection,
      onToggleMembership: _toggleItemInCollection,
    );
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

  void _toggleSaveFact(String factId) {
    final updated = Set<String>.from(_savedFactIds);
    if (!updated.add(factId)) {
      updated.remove(factId);
    }
    setState(() => _savedFactIds = updated);
    widget.preferences.setSavedFactIds(updated.toList());
  }

  void _openJewelleryFacts() {
    Navigator.of(context).push(
      ornivaSilkRoute<void>(
        JewelleryFactsScreen(
          getSavedFactIds: () => _savedFactIds,
          onToggleSaveFact: _toggleSaveFact,
        ),
      ),
    );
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
    ].take(20).toList();
    setState(() => _recentlyViewedIds = updated);
    widget.preferences.setRecentlyViewedIds(updated);
  }

  void _removeRecentlyViewed(String itemId) {
    final updated = _recentlyViewedIds.where((id) => id != itemId).toList();
    setState(() => _recentlyViewedIds = updated);
    widget.preferences.setRecentlyViewedIds(updated);
  }

  void _clearRecentlyViewed() {
    setState(() => _recentlyViewedIds = <String>[]);
    widget.preferences.setRecentlyViewedIds(const <String>[]);
  }

  void _openRecentlyViewedHistory() {
    Navigator.of(context).push(
      ornivaSilkRoute<void>(
        RecentlyViewedScreen(
          getRecentlyViewedIds: () => _recentlyViewedIds,
          savedIds: _savedIds,
          onToggleSave: _toggleSaved,
          onOpenItem: _openItemDetail,
          onRemoveHistoryItem: _removeRecentlyViewed,
          onClearHistory: _clearRecentlyViewed,
          onExplore: () => _selectTab(1),
        ),
      ),
    );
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
          onAddToCollection: _openAddToCollectionSheet,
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
            onOpenHistory: _openRecentlyViewedHistory,
            onClearRecentlyViewed: _clearRecentlyViewed,
            onSearchSubmit: _openSearchScreen,
            onSelectCategory: (category) =>
                _openExploreWithFilter(category: category, query: ''),
            onOpenCategory: _openCategoryCollection,
            onOpenExplore: () => _selectTab(1),
            onOpenStudio: () => _selectTab(2),
            onOpenRegional: _openRegionalExplorer,
            onOpenComparison: () => _openComparison(),
            savedFactIds: _savedFactIds,
            onToggleSaveFact: _toggleSaveFact,
            onOpenFacts: _openJewelleryFacts,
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
          DesignStudioTab(
            onSaveDesign: _saveCreatedDesign,
            onOpenMyDesigns: _openMyDesignsGallery,
            myDesignsCount: _createdDesigns.length,
            designToEdit: _designToEdit,
            editRequestId: _designEditRequestId,
          ),
          SavedTab(
            savedIds: _savedIds,
            collections: _collections,
            onToggleSave: _toggleSaved,
            onClearAll: _clearAllSaved,
            onOpenItem: _openItemDetail,
            onOpenExplore: () => _selectTab(1),
            onCreateCollection: _createCollection,
            onRenameCollection: _renameCollection,
            onDeleteCollection: _deleteCollection,
            onOpenCollection: _openPersonalCollection,
            onOpenRegional: _openRegionalExplorer,
            onComparePair: (first, second) => _openComparison(first, second),
          ),
          ProfileTab(
            preferences: widget.preferences,
            isDarkMode: widget.isDarkMode,
            onToggleTheme: widget.onToggleTheme,
            savedCount: _savedIds.length,
            collectionsCount: _collections.length,
            createdDesigns: _createdDesigns,
            quizAchievements: _quizAchievements,
            userPreferences: _userPreferences,
            viewedCount: _recentlyViewedIds.length,
            patronName: _patronName,
            profilePhotoBase64: _profilePhotoBase64,
            onUpdateName: _updatePatronName,
            onUpdatePhoto: _updateProfilePhoto,
            onUpdateUserPreferences: _updateUserPreferences,
            onDeleteDesign: _deleteCreatedDesign,
            onQuizCompleted: _recordQuizCompleted,
            onOpenSaved: () => _selectTab(3),
            onOpenStudio: () => _selectTab(2),
            onOpenMyDesigns: _openMyDesignsGallery,
            onEditDesign: _reopenDesignForEdit,
            onOpenHistory: _openRecentlyViewedHistory,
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
