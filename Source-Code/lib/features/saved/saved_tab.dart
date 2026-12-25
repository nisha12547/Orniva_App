import 'package:material_ui/material_ui.dart';

import '../../core/design_system.dart';
import '../../models/jewellery_item.dart';
import '../../models/personal_collection.dart';
import '../../widgets/orniva_collection_picker_sheet.dart';

/// Saved tab combining locally persisted **Favourites** (Grid & List views)
/// and user-created **Personal Jewellery Collections** with photo collage
/// thumbnails, item counts, create, rename, add/remove, and delete controls.
class SavedTab extends StatefulWidget {
  const SavedTab({
    super.key,
    required this.savedIds,
    required this.collections,
    required this.onToggleSave,
    required this.onClearAll,
    required this.onOpenItem,
    required this.onOpenExplore,
    required this.onCreateCollection,
    required this.onRenameCollection,
    required this.onDeleteCollection,
    required this.onOpenCollection,
    this.onOpenRegional,
    this.onComparePair,
  });

  final Set<String> savedIds;
  final List<PersonalCollection> collections;
  final ValueChanged<String> onToggleSave;
  final VoidCallback onClearAll;
  final void Function(JewelleryItem item, {String? heroTag}) onOpenItem;
  final VoidCallback onOpenExplore;
  final ValueChanged<String> onCreateCollection;
  final void Function(String id, String newName) onRenameCollection;
  final ValueChanged<String> onDeleteCollection;
  final ValueChanged<PersonalCollection> onOpenCollection;
  final VoidCallback? onOpenRegional;
  final void Function(JewelleryItem first, JewelleryItem second)? onComparePair;

  @override
  State<SavedTab> createState() => _SavedTabState();
}

class _SavedTabState extends State<SavedTab> {
  int _section = 0; // 0 = Favourites, 1 = Collections
  bool _isGridView = false;

  void _removeWithUndo(JewelleryItem item) {
    widget.onToggleSave(item.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Removed ${item.name} from Favourites'),
          duration: const Duration(seconds: 3),
          action: SnackBarAction(
            label: 'UNDO',
            onPressed: () => widget.onToggleSave(item.id),
          ),
        ),
      );
  }

  Future<void> _createCollection() async {
    final name = await showCollectionNameDialog(
      context: context,
      title: 'Create Collection',
      confirmLabel: 'Create',
    );
    if (name == null || !mounted) return;
    widget.onCreateCollection(name);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Created "$name"'),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Future<void> _renameCollection(PersonalCollection col) async {
    final newName = await showCollectionNameDialog(
      context: context,
      title: 'Rename Collection',
      confirmLabel: 'Save',
      initialValue: col.name,
    );
    if (newName == null || !mounted) return;
    widget.onRenameCollection(col.id, newName);
  }

  Future<void> _deleteCollection(PersonalCollection col) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete collection?'),
          content: Text('Delete "${col.name}" from your saved collections?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (confirmed == true && mounted) {
      widget.onDeleteCollection(col.id);
    }
  }

  Future<void> _confirmClearAll(int count) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Clear all favourites?'),
          content: Text(
            'Remove all $count saved ${count == 1 ? 'creation' : 'creations'} from your local Jewellery Box?',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Clear All'),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      widget.onClearAll();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final savedItems = OrnivaCatalogue.items
        .where((item) => widget.savedIds.contains(item.id))
        .toList();
    final totalInr =
        savedItems.fold<int>(0, (sum, item) => sum + item.priceInr);
    final width = MediaQuery.sizeOf(context).width;
    final cardAspectRatio = width < 400 ? 0.50 : 0.56;

    return Scaffold(
      appBar: AppBar(
        title: const Text('SAVED'),
        actions: <Widget>[
          if (_section == 0 && savedItems.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: OrnivaSpacing.md),
              child: Center(
                child: OrnivaTextButton(
                  label: 'Clear',
                  onPressed: () => _confirmClearAll(savedItems.length),
                ),
              ),
            )
          else if (_section == 1)
            Padding(
              padding: const EdgeInsets.only(right: OrnivaSpacing.md),
              child: Center(
                child: OrnivaTextButton(
                  label: '+ New',
                  onPressed: _createCollection,
                ),
              ),
            ),
        ],
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: <Widget>[
          // Top Favourites / Collections switcher
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              OrnivaSpacing.xl,
              OrnivaSpacing.sm,
              OrnivaSpacing.xl,
              OrnivaSpacing.md,
            ),
            sliver: SliverToBoxAdapter(
              child: Container(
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
                    _SectionPill(
                      label: 'Favourites (${savedItems.length})',
                      icon: OrnivaIcons.wishlist,
                      selected: _section == 0,
                      onTap: () => setState(() => _section = 0),
                    ),
                    _SectionPill(
                      label: 'Collections (${widget.collections.length})',
                      icon: Icons.collections_bookmark_outlined,
                      selected: _section == 1,
                      onTap: () => setState(() => _section = 1),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── SECTION 0: FAVOURITES ──────────────────────────────────────────
          if (_section == 0) ...<Widget>[
            if (savedItems.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _EmptyFavouritesView(
                  onOpenExplore: widget.onOpenExplore,
                  onOpenRegional: widget.onOpenRegional,
                ),
              )
            else ...<Widget>[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  OrnivaSpacing.xl,
                  0,
                  OrnivaSpacing.xl,
                  OrnivaSpacing.md,
                ),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      OrnivaCard(
                        gradient: ext.heroGradient,
                        elevated: true,
                        borderColor: ext.goldAccent.withValues(alpha: 0.42),
                        padding: OrnivaSpacing.cardPaddingLarge,
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    'FAVOURITES COLLECTION',
                                    style: OrnivaTypography.overline(
                                      color: ext.goldText,
                                    ),
                                  ),
                                  const SizedBox(height: OrnivaSpacing.xs),
                                  Text(
                                    OrnivaCatalogue.formatInr(totalInr),
                                    style: OrnivaTypography.priceTag(
                                      fontSize: 28,
                                      color: context.colorScheme.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${savedItems.length} ${savedItems.length == 1 ? 'piece' : 'pieces'} • Saved locally',
                                    style: context.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            const OrnivaBadge(
                              label: 'PERSISTED',
                              icon: OrnivaIcons.certificate,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: OrnivaSpacing.lg),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(3),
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
                                  _SectionPill(
                                    label: 'List',
                                    icon: Icons.view_agenda_outlined,
                                    selected: !_isGridView,
                                    compact: true,
                                    onTap: () =>
                                        setState(() => _isGridView = false),
                                  ),
                                  _SectionPill(
                                    label: 'Grid',
                                    icon: Icons.grid_view_rounded,
                                    selected: _isGridView,
                                    compact: true,
                                    onTap: () =>
                                        setState(() => _isGridView = true),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (savedItems.length >= 2 &&
                              widget.onComparePair != null) ...<Widget>[
                            const SizedBox(width: OrnivaSpacing.sm),
                            OrnivaIconButton(
                              size: 42,
                              icon: Icons.compare_arrows_rounded,
                              iconColor: ext.goldText,
                              tooltip: 'Compare top 2 saved',
                              onPressed: () => widget.onComparePair!(
                                savedItems[0],
                                savedItems[1],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (_isGridView)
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
                        final item = savedItems[index];
                        const prefix = 'saved_grid';
                        return OrnivaCatalogueCard(
                          item: item,
                          heroPrefix: prefix,
                          isSaved: true,
                          onWishlistTap: () => _removeWithUndo(item),
                          onTap: () => widget.onOpenItem(
                            item,
                            heroTag: '${prefix}_${item.id}',
                          ),
                        );
                      },
                      childCount: savedItems.length,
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
                  sliver: SliverList.separated(
                    itemCount: savedItems.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: OrnivaSpacing.md),
                    itemBuilder: (context, index) {
                      final item = savedItems[index];
                      final heroTag = 'saved_list_${item.id}';
                      return OrnivaCard(
                        onTap: () => widget.onOpenItem(item, heroTag: heroTag),
                        padding: const EdgeInsets.all(OrnivaSpacing.md),
                        borderRadius: OrnivaRadius.cardLarge,
                        child: Row(
                          children: <Widget>[
                            Hero(
                              tag: heroTag,
                              child: OrnivaJewelleryImage(
                                assetPath: item.imageAsset,
                                width: 82,
                                height: 90,
                                borderRadius: OrnivaRadius.card,
                                fallbackIconSize: 28,
                                semanticLabel: item.name,
                              ),
                            ),
                            const SizedBox(width: OrnivaSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    '${item.category.toUpperCase()} • ${item.region.toUpperCase()}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: OrnivaTypography.overline(
                                      color: ext.goldText,
                                    ).copyWith(fontSize: 9.0),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    item.name,
                                    style: context.textTheme.headlineSmall
                                        ?.copyWith(fontSize: 19),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    item.material,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    '${item.priceLabel}  •  ${item.weightLabel}',
                                    style: OrnivaTypography.priceTagSmall(
                                      color: context.colorScheme.onSurface,
                                    ).copyWith(fontSize: 13),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: OrnivaSpacing.xs),
                            OrnivaIconButton(
                              size: 36,
                              icon: OrnivaIcons.wishlistFilled,
                              iconColor: OrnivaColors.rubyError,
                              tooltip: 'Remove from saved',
                              onPressed: () => _removeWithUndo(item),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
            ],
          ]
          // ── SECTION 1: PERSONAL COLLECTIONS ───────────────────────────────
          else ...<Widget>[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                OrnivaSpacing.xl,
                0,
                OrnivaSpacing.xl,
                OrnivaSpacing.md,
              ),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'YOUR CURATED BOXES',
                      style: OrnivaTypography.overline(color: ext.goldText),
                    ),
                    const SizedBox(height: OrnivaSpacing.xs),
                    Text(
                      'Personal Collections',
                      style: context.textTheme.headlineLarge,
                    ),
                    const SizedBox(height: OrnivaSpacing.md),
                    OrnivaGoldButton(
                      label: 'Create New Collection',
                      icon: Icons.add_rounded,
                      onPressed: _createCollection,
                    ),
                  ],
                ),
              ),
            ),
            if (widget.collections.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: OrnivaSpacing.screenPadding,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.collections_bookmark_outlined,
                          size: 42,
                          color: ext.goldAccent,
                        ),
                        const SizedBox(height: OrnivaSpacing.md),
                        Text(
                          'No collections yet',
                          style: context.textTheme.headlineSmall,
                        ),
                        const SizedBox(height: OrnivaSpacing.xs),
                        Text(
                          'Create custom trousseaus, festive lists, or gift boards saved locally.',
                          style: context.textTheme.bodyMedium,
                          textAlign: TextAlign.center,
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
                sliver: SliverList.separated(
                  itemCount: widget.collections.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: OrnivaSpacing.md),
                  itemBuilder: (context, index) {
                    final col = widget.collections[index];
                    return OrnivaCard(
                      onTap: () => widget.onOpenCollection(col),
                      padding: const EdgeInsets.all(OrnivaSpacing.md),
                      borderRadius: OrnivaRadius.cardLarge,
                      child: Row(
                        children: <Widget>[
                          OrnivaCollectionThumbnail(
                            assets: col.thumbnailAssets,
                            size: 86,
                          ),
                          const SizedBox(width: OrnivaSpacing.md + 2),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                OrnivaBadge(
                                  label:
                                      '${col.itemCount} ${col.itemCount == 1 ? 'ITEM' : 'ITEMS'}',
                                  tone: OrnivaBadgeTone.champagne,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  col.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.textTheme.headlineSmall
                                      ?.copyWith(fontSize: 20),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  col.itemCount == 0
                                      ? 'Tap to add ornaments'
                                      : OrnivaCatalogue.formatInr(
                                          col.totalValuationInr,
                                        ),
                                  style: context.textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          PopupMenuButton<String>(
                            icon: Icon(
                              Icons.more_vert_rounded,
                              color: ext.mutedText,
                            ),
                            onSelected: (value) {
                              if (value == 'rename') {
                                _renameCollection(col);
                              } else if (value == 'delete') {
                                _deleteCollection(col);
                              }
                            },
                            itemBuilder: (_) => const <PopupMenuEntry<String>>[
                              PopupMenuItem<String>(
                                value: 'rename',
                                child: Text('Rename'),
                              ),
                              PopupMenuItem<String>(
                                value: 'delete',
                                child: Text('Delete'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _SectionPill extends StatelessWidget {
  const _SectionPill({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.compact = false,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final fg = selected
        ? (context.isDarkMode ? OrnivaColors.espresso : OrnivaColors.pureIvory)
        : ext.secondaryText;

    return Expanded(
      child: OrnivaScaleTap(
        onTap: onTap,
        pressedScale: 0.96,
        child: AnimatedContainer(
          duration: OrnivaMotion.quick,
          padding: EdgeInsets.symmetric(vertical: compact ? 8 : 10),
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
              Icon(icon, size: compact ? 15 : 15, color: fg),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: OrnivaTypography.hallmark(color: fg).copyWith(
                    fontSize: compact ? 9.5 : 9.2,
                    letterSpacing: 0.7,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyFavouritesView extends StatelessWidget {
  const _EmptyFavouritesView({
    required this.onOpenExplore,
    this.onOpenRegional,
  });

  final VoidCallback onOpenExplore;
  final VoidCallback? onOpenRegional;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    return Center(
      child: SingleChildScrollView(
        padding: OrnivaSpacing.screenPadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: ext.heroGradient,
                border: Border.all(
                  color: ext.goldAccent.withValues(alpha: 0.48),
                  width: OrnivaBorder.thin,
                ),
                boxShadow: OrnivaShadows.soft(context),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  OrnivaLogoEmblem(
                    size: 66,
                    color: ext.goldAccent.withValues(alpha: 0.35),
                  ),
                  Icon(
                    OrnivaIcons.wishlist,
                    size: 32,
                    color: ext.goldText,
                  ),
                ],
              ),
            ),
            const SizedBox(height: OrnivaSpacing.xl),
            Text(
              'YOUR JEWELLERY BOX',
              style: OrnivaTypography.overline(color: ext.goldText),
            ),
            const SizedBox(height: OrnivaSpacing.xs),
            Text(
              'No Favourites Saved Yet',
              style: context.textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: OrnivaSpacing.sm),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 300),
              child: Text(
                'Tap the heart on any ornament across Home, Explore, or Regional Atlas to save it locally on this device.',
                style: context.textTheme.bodyMedium?.copyWith(height: 1.5),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: OrnivaSpacing.xl),
            OrnivaGoldButton(
              label: 'Explore Catalogue',
              trailingIcon: OrnivaIcons.arrowRight,
              expand: false,
              onPressed: onOpenExplore,
            ),
            if (onOpenRegional != null) ...<Widget>[
              const SizedBox(height: OrnivaSpacing.md),
              OrnivaSecondaryButton(
                label: 'Browse By Indian State',
                icon: Icons.public_outlined,
                expand: false,
                onPressed: onOpenRegional,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
