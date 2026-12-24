import 'package:material_ui/material_ui.dart';

import '../../core/design_system.dart';
import '../../models/jewellery_item.dart';

/// Saved / Favourites tab with **Grid & List views**, local persistence across
/// restarts, undo-able removal, quick compare shortcut, and rich empty states.
class SavedTab extends StatefulWidget {
  const SavedTab({
    super.key,
    required this.savedIds,
    required this.onToggleSave,
    required this.onClearAll,
    required this.onOpenItem,
    required this.onOpenExplore,
    this.onOpenRegional,
    this.onComparePair,
  });

  final Set<String> savedIds;
  final ValueChanged<String> onToggleSave;
  final VoidCallback onClearAll;
  final void Function(JewelleryItem item, {String? heroTag}) onOpenItem;
  final VoidCallback onOpenExplore;
  final VoidCallback? onOpenRegional;
  final void Function(JewelleryItem first, JewelleryItem second)? onComparePair;

  @override
  State<SavedTab> createState() => _SavedTabState();
}

class _SavedTabState extends State<SavedTab> {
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
          if (savedItems.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: OrnivaSpacing.md),
              child: Center(
                child: OrnivaTextButton(
                  label: 'Clear',
                  onPressed: () => _confirmClearAll(savedItems.length),
                ),
              ),
            ),
        ],
      ),
      body: savedItems.isEmpty
          ? _EmptyFavouritesView(
              onOpenExplore: widget.onOpenExplore,
              onOpenRegional: widget.onOpenRegional,
            )
          : CustomScrollView(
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
                        // Summary card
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

                        // View switcher (List / Grid) + Compare shortcut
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
                                    _ViewTogglePill(
                                      label: 'List',
                                      icon: Icons.view_agenda_outlined,
                                      selected: !_isGridView,
                                      onTap: () =>
                                          setState(() => _isGridView = false),
                                    ),
                                    _ViewTogglePill(
                                      label: 'Grid',
                                      icon: Icons.grid_view_rounded,
                                      selected: _isGridView,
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

                // Grid View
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
                // List View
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
                          onTap: () => widget.onOpenItem(
                            item,
                            heroTag: heroTag,
                          ),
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
            ),
    );
  }
}

class _ViewTogglePill extends StatelessWidget {
  const _ViewTogglePill({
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
        pressedScale: 0.96,
        child: AnimatedContainer(
          duration: OrnivaMotion.quick,
          padding: const EdgeInsets.symmetric(vertical: 8),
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
              Icon(icon, size: 15, color: fg),
              const SizedBox(width: 6),
              Text(
                label.toUpperCase(),
                style: OrnivaTypography.hallmark(color: fg).copyWith(
                  fontSize: 9.8,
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
