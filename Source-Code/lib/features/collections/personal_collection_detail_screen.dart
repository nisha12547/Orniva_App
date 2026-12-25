import 'package:material_ui/material_ui.dart';

import '../../core/design_system.dart';
import '../../models/jewellery_item.dart';
import '../../models/personal_collection.dart';
import '../../widgets/orniva_collection_picker_sheet.dart';

/// Detail view for one user-created **Personal Jewellery Collection**.
///
/// Supports adding ornaments, removing items (with Undo), renaming, and
/// deleting the collection — all persisted locally on-device.
class PersonalCollectionDetailScreen extends StatefulWidget {
  const PersonalCollectionDetailScreen({
    super.key,
    required this.collectionId,
    required this.getCollection,
    required this.onRename,
    required this.onDelete,
    required this.onToggleItem,
    required this.onOpenItem,
  });

  final String collectionId;
  final PersonalCollection? Function(String id) getCollection;
  final void Function(String id, String newName) onRename;
  final ValueChanged<String> onDelete;
  final void Function(String collectionId, String itemId) onToggleItem;
  final void Function(JewelleryItem item, {String? heroTag}) onOpenItem;

  @override
  State<PersonalCollectionDetailScreen> createState() =>
      _PersonalCollectionDetailScreenState();
}

class _PersonalCollectionDetailScreenState
    extends State<PersonalCollectionDetailScreen> {
  Future<void> _rename(PersonalCollection collection) async {
    final newName = await showCollectionNameDialog(
      context: context,
      title: 'Rename Collection',
      confirmLabel: 'Save',
      initialValue: collection.name,
    );
    if (newName == null || !mounted) return;
    widget.onRename(collection.id, newName);
    setState(() {});
  }

  Future<void> _confirmDelete(PersonalCollection collection) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete collection?'),
          content: Text(
            'Delete "${collection.name}"? The ornaments remain available in the ORNIVA catalogue.',
          ),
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
      widget.onDelete(collection.id);
      Navigator.of(context).pop();
    }
  }

  Future<void> _openAddJewellerySheet(PersonalCollection collection) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return _AddItemsPickerSheet(
          collectionId: collection.id,
          getCollection: () => widget.getCollection(widget.collectionId),
          onToggleItem: (itemId) {
            widget.onToggleItem(collection.id, itemId);
            setState(() {});
          },
        );
      },
    );
  }

  void _removeWithUndo(PersonalCollection collection, JewelleryItem item) {
    widget.onToggleItem(collection.id, item.id);
    setState(() {});
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Removed ${item.name} from ${collection.name}'),
          duration: const Duration(seconds: 3),
          action: SnackBarAction(
            label: 'UNDO',
            onPressed: () {
              widget.onToggleItem(collection.id, item.id);
              if (mounted) setState(() {});
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final collection = widget.getCollection(widget.collectionId);
    if (collection == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Collection not found')),
      );
    }

    final items = collection.items;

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
        title: Text(
          collection.name.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: <Widget>[
          IconButton(
            icon: Icon(Icons.edit_outlined, color: ext.goldText),
            tooltip: 'Rename collection',
            onPressed: () => _rename(collection),
          ),
          IconButton(
            icon: Icon(Icons.delete_outline_rounded, color: ext.secondaryText),
            tooltip: 'Delete collection',
            onPressed: () => _confirmDelete(collection),
          ),
        ],
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: <Widget>[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              OrnivaSpacing.xl,
              OrnivaSpacing.sm,
              OrnivaSpacing.xl,
              OrnivaSpacing.lg,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                children: <Widget>[
                  OrnivaCard(
                    gradient: ext.heroGradient,
                    elevated: true,
                    padding: OrnivaSpacing.cardPaddingLarge,
                    borderColor: ext.goldAccent.withValues(alpha: 0.42),
                    child: Row(
                      children: <Widget>[
                        OrnivaCollectionThumbnail(
                          assets: collection.thumbnailAssets,
                          size: 88,
                        ),
                        const SizedBox(width: OrnivaSpacing.lg),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'PERSONAL COLLECTION',
                                style: OrnivaTypography.overline(
                                  color: ext.goldText,
                                ).copyWith(fontSize: 9.2),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                collection.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: context.textTheme.headlineSmall,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${collection.itemCount} ${collection.itemCount == 1 ? 'item' : 'items'} • ${OrnivaCatalogue.formatInr(collection.totalValuationInr)}',
                                style: context.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: OrnivaSpacing.lg),
                  OrnivaGoldButton(
                    label: 'Add Jewellery',
                    icon: Icons.add_rounded,
                    onPressed: () => _openAddJewellerySheet(collection),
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
                        'This collection is empty',
                        style: context.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: OrnivaSpacing.xs),
                      Text(
                        'Tap "Add Jewellery" above to curate traditional ornaments here.',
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
                0,
                OrnivaSpacing.xl,
                OrnivaSpacing.xxxl,
              ),
              sliver: SliverList.separated(
                itemCount: items.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: OrnivaSpacing.md),
                itemBuilder: (context, index) {
                  final item = items[index];
                  final heroTag = 'col_${collection.id}_${item.id}';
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
                            width: 78,
                            height: 84,
                            borderRadius: OrnivaRadius.card,
                            fallbackIconSize: 26,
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
                                style: OrnivaTypography.hallmark(
                                  color: ext.goldText,
                                ).copyWith(fontSize: 8.8),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                item.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.textTheme.headlineSmall
                                    ?.copyWith(fontSize: 18.5),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${item.priceLabel}  •  ${item.weightLabel}',
                                style: OrnivaTypography.priceTagSmall(
                                  color: context.colorScheme.onSurface,
                                ).copyWith(fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                        OrnivaIconButton(
                          size: 34,
                          icon: OrnivaIcons.close,
                          iconColor: ext.secondaryText,
                          tooltip: 'Remove from collection',
                          onPressed: () => _removeWithUndo(collection, item),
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

class _AddItemsPickerSheet extends StatefulWidget {
  const _AddItemsPickerSheet({
    required this.collectionId,
    required this.getCollection,
    required this.onToggleItem,
  });

  final String collectionId;
  final PersonalCollection? Function() getCollection;
  final ValueChanged<String> onToggleItem;

  @override
  State<_AddItemsPickerSheet> createState() => _AddItemsPickerSheetState();
}

class _AddItemsPickerSheetState extends State<_AddItemsPickerSheet> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final col = widget.getCollection();
    final idsInCollection = col?.itemIds.toSet() ?? const <String>{};
    final normalized = _query.trim().toLowerCase();
    final items = OrnivaCatalogue.items.where((item) {
      if (normalized.isEmpty) return true;
      return item.name.toLowerCase().contains(normalized) ||
          item.category.toLowerCase().contains(normalized) ||
          item.region.toLowerCase().contains(normalized);
    }).toList();

    return SafeArea(
      top: false,
      child: Container(
        height: MediaQuery.sizeOf(context).height * 0.78,
        decoration: BoxDecoration(
          color: ext.cardSurface,
          borderRadius: OrnivaRadius.sheet,
          border: Border.all(
            color: ext.hairlineBorder,
            width: OrnivaBorder.hairline,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            OrnivaSpacing.xl,
            OrnivaSpacing.md,
            OrnivaSpacing.xl,
            OrnivaSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: ext.hairlineBorder,
                    borderRadius: OrnivaRadius.chip,
                  ),
                ),
              ),
              const SizedBox(height: OrnivaSpacing.md),
              Text(
                'ADD OR REMOVE ORNAMENTS',
                style: OrnivaTypography.overline(color: ext.goldText),
              ),
              const SizedBox(height: 2),
              Text(
                col?.name ?? 'Collection',
                style: context.textTheme.headlineSmall,
              ),
              const SizedBox(height: OrnivaSpacing.md),
              OrnivaSearchBar(
                controller: _searchController,
                hintText: 'Filter by name, category or region…',
                onChanged: (value) => setState(() => _query = value),
              ),
              const SizedBox(height: OrnivaSpacing.md),
              Expanded(
                child: ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  itemCount: items.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: OrnivaSpacing.sm),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final selected = idsInCollection.contains(item.id);
                    return OrnivaCard(
                      onTap: () {
                        widget.onToggleItem(item.id);
                        setState(() {});
                      },
                      padding: const EdgeInsets.all(OrnivaSpacing.sm + 2),
                      borderColor: selected ? ext.goldAccent : null,
                      child: Row(
                        children: <Widget>[
                          OrnivaJewelleryImage(
                            assetPath: item.imageAsset,
                            width: 54,
                            height: 54,
                            borderRadius: OrnivaRadius.input,
                            fallbackIconSize: 22,
                            semanticLabel: item.name,
                          ),
                          const SizedBox(width: OrnivaSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  item.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.textTheme.titleSmall,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${item.category} • ${item.priceLabel}',
                                  style: context.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            selected
                                ? Icons.check_circle_rounded
                                : Icons.add_circle_outline_rounded,
                            color: selected ? ext.goldText : ext.mutedText,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
