import 'package:material_ui/material_ui.dart';

import '../core/design_system.dart';
import '../models/jewellery_item.dart';
import '../models/personal_collection.dart';

/// Shared dialog prompting for a new or renamed collection name.
Future<String?> showCollectionNameDialog({
  required BuildContext context,
  required String title,
  required String confirmLabel,
  String initialValue = '',
}) {
  return showDialog<String>(
    context: context,
    builder: (dialogContext) {
      return _CollectionNameDialog(
        title: title,
        confirmLabel: confirmLabel,
        initialValue: initialValue,
      );
    },
  );
}

class _CollectionNameDialog extends StatefulWidget {
  const _CollectionNameDialog({
    required this.title,
    required this.confirmLabel,
    required this.initialValue,
  });

  final String title;
  final String confirmLabel;
  final String initialValue;

  @override
  State<_CollectionNameDialog> createState() => _CollectionNameDialogState();
}

class _CollectionNameDialogState extends State<_CollectionNameDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialValue,
  );
  String? _errorText;

  void _submit() {
    final clean = _controller.text.trim();
    if (clean.isEmpty) {
      setState(() => _errorText = 'Please enter a collection name');
      return;
    }
    Navigator.of(context).pop(clean);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          labelText: 'Collection Name',
          hintText: 'e.g. Diwali Classics',
          errorText: _errorText,
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: _submit,
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}

/// Thumbnail mosaic rendering 0, 1, 2, 3, or 4 genuine jewellery photographs.
class OrnivaCollectionThumbnail extends StatelessWidget {
  const OrnivaCollectionThumbnail({
    super.key,
    required this.assets,
    this.size = 86,
    this.borderRadius,
  });

  final List<String> assets;
  final double size;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final radius = borderRadius ?? OrnivaRadius.card;

    if (assets.isEmpty) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: ext.heroGradient,
          borderRadius: radius,
          border: Border.all(
            color: ext.goldAccent.withValues(alpha: 0.42),
            width: OrnivaBorder.hairline,
          ),
        ),
        child: Center(
          child: OrnivaLogoEmblem(
            size: size * 0.50,
            color: ext.goldAccent.withValues(alpha: 0.65),
          ),
        ),
      );
    }

    if (assets.length == 1) {
      return OrnivaJewelleryImage(
        assetPath: assets.first,
        width: size,
        height: size,
        borderRadius: radius,
        fallbackIconSize: size * 0.36,
      );
    }

    // 2×2 luxury photo collage grid
    final cells = <String>[
      assets[0],
      assets[1],
      assets.length > 2 ? assets[2] : assets[1],
      assets.length > 3 ? assets[3] : assets[0],
    ];

    return ClipRRect(
      borderRadius: radius,
      child: SizedBox(
        width: size,
        height: size,
        child: Column(
          children: <Widget>[
            Expanded(
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: OrnivaJewelleryImage(
                      assetPath: cells[0],
                      fallbackIconSize: size * 0.2,
                    ),
                  ),
                  const SizedBox(width: 1.5),
                  Expanded(
                    child: OrnivaJewelleryImage(
                      assetPath: cells[1],
                      fallbackIconSize: size * 0.2,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 1.5),
            Expanded(
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: OrnivaJewelleryImage(
                      assetPath: cells[2],
                      fallbackIconSize: size * 0.2,
                    ),
                  ),
                  const SizedBox(width: 1.5),
                  Expanded(
                    child: OrnivaJewelleryImage(
                      assetPath: cells[3],
                      fallbackIconSize: size * 0.2,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Modal sheet letting the user add/remove an ornament across personal
/// collections or create a new collection on the spot.
Future<void> showAddToCollectionSheet({
  required BuildContext context,
  required JewelleryItem item,
  required List<PersonalCollection> Function() getCollections,
  required ValueChanged<String> onCreateCollection,
  required void Function(String collectionId, String itemId) onToggleMembership,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      return _AddToCollectionSheet(
        item: item,
        getCollections: getCollections,
        onCreateCollection: onCreateCollection,
        onToggleMembership: onToggleMembership,
      );
    },
  );
}

class _AddToCollectionSheet extends StatefulWidget {
  const _AddToCollectionSheet({
    required this.item,
    required this.getCollections,
    required this.onCreateCollection,
    required this.onToggleMembership,
  });

  final JewelleryItem item;
  final List<PersonalCollection> Function() getCollections;
  final ValueChanged<String> onCreateCollection;
  final void Function(String collectionId, String itemId) onToggleMembership;

  @override
  State<_AddToCollectionSheet> createState() => _AddToCollectionSheetState();
}

class _AddToCollectionSheetState extends State<_AddToCollectionSheet> {
  Future<void> _createNew() async {
    final name = await showCollectionNameDialog(
      context: context,
      title: 'New Collection',
      confirmLabel: 'Create',
    );
    if (name == null || !mounted) return;
    widget.onCreateCollection(name);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final collections = widget.getCollections();

    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.72,
        ),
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
            mainAxisSize: MainAxisSize.min,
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
              Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'PERSONAL COLLECTIONS',
                          style: OrnivaTypography.overline(color: ext.goldText),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Add ${widget.item.name}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.headlineSmall,
                        ),
                      ],
                    ),
                  ),
                  OrnivaTextButton(
                    label: '+ New',
                    onPressed: _createNew,
                  ),
                ],
              ),
              const SizedBox(height: OrnivaSpacing.md),
              if (collections.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: OrnivaSpacing.xl,
                  ),
                  child: Center(
                    child: OrnivaGoldButton(
                      label: 'Create First Collection',
                      icon: Icons.add_rounded,
                      expand: false,
                      onPressed: _createNew,
                    ),
                  ),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const BouncingScrollPhysics(),
                    itemCount: collections.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: OrnivaSpacing.sm),
                    itemBuilder: (context, index) {
                      final col = collections[index];
                      final contains = col.itemIds.contains(widget.item.id);
                      return OrnivaCard(
                        onTap: () {
                          widget.onToggleMembership(col.id, widget.item.id);
                          setState(() {});
                        },
                        padding: const EdgeInsets.all(OrnivaSpacing.sm + 2),
                        borderColor: contains ? ext.goldAccent : null,
                        child: Row(
                          children: <Widget>[
                            OrnivaCollectionThumbnail(
                              assets: col.thumbnailAssets,
                              size: 50,
                              borderRadius: OrnivaRadius.input,
                            ),
                            const SizedBox(width: OrnivaSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    col.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.textTheme.titleSmall,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${col.itemCount} ${col.itemCount == 1 ? 'item' : 'items'}',
                                    style: context.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              contains
                                  ? Icons.check_circle_rounded
                                  : Icons.add_circle_outline_rounded,
                              color: contains ? ext.goldText : ext.mutedText,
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
