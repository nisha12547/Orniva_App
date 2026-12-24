import 'package:material_ui/material_ui.dart';

import '../core/design_system.dart';
import '../models/jewellery_item.dart';

/// Opens a calm luxury bottom sheet detailing a selected [JewelleryItem].
Future<void> showOrnivaJewelleryDetailSheet({
  required BuildContext context,
  required JewelleryItem item,
  required bool isSaved,
  required VoidCallback onToggleSave,
  required VoidCallback onCustomizeInStudio,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      return _JewelleryDetailSheet(
        item: item,
        initialSaved: isSaved,
        onToggleSave: onToggleSave,
        onCustomizeInStudio: () {
          Navigator.of(sheetContext).pop();
          onCustomizeInStudio();
        },
      );
    },
  );
}

class _JewelleryDetailSheet extends StatefulWidget {
  const _JewelleryDetailSheet({
    required this.item,
    required this.initialSaved,
    required this.onToggleSave,
    required this.onCustomizeInStudio,
  });

  final JewelleryItem item;
  final bool initialSaved;
  final VoidCallback onToggleSave;
  final VoidCallback onCustomizeInStudio;

  @override
  State<_JewelleryDetailSheet> createState() => _JewelleryDetailSheetState();
}

class _JewelleryDetailSheetState extends State<_JewelleryDetailSheet> {
  late bool _isSaved = widget.initialSaved;

  void _handleSave() {
    setState(() => _isSaved = !_isSaved);
    widget.onToggleSave();
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final item = widget.item;

    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.86,
        ),
        decoration: BoxDecoration(
          color: ext.cardSurface,
          borderRadius: OrnivaRadius.sheet,
          border: Border.all(
            color: ext.hairlineBorder,
            width: OrnivaBorder.hairline,
          ),
        ),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            OrnivaSpacing.xl,
            OrnivaSpacing.md,
            OrnivaSpacing.xl,
            OrnivaSpacing.xxl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              // Handle bar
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
              const SizedBox(height: OrnivaSpacing.lg),

              // Framed photograph
              AspectRatio(
                aspectRatio: 4 / 3,
                child: ClipRRect(
                  borderRadius: OrnivaRadius.cardLarge,
                  child: Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      if (item.imageAsset != null)
                        Image.asset(
                          item.imageAsset!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => DecoratedBox(
                            decoration: BoxDecoration(gradient: ext.heroGradient),
                            child: Icon(OrnivaIcons.gem, size: 48, color: ext.goldAccent),
                          ),
                        )
                      else
                        DecoratedBox(
                          decoration: BoxDecoration(gradient: ext.heroGradient),
                          child: Icon(OrnivaIcons.gem, size: 48, color: ext.goldAccent),
                        ),
                      Positioned(
                        top: OrnivaSpacing.md,
                        left: OrnivaSpacing.md,
                        child: OrnivaBadge(
                          label: item.hallmark,
                          icon: OrnivaIcons.hallmark,
                        ),
                      ),
                      Positioned(
                        top: OrnivaSpacing.md,
                        right: OrnivaSpacing.md,
                        child: OrnivaIconButton(
                          size: 38,
                          icon: _isSaved
                              ? OrnivaIcons.wishlistFilled
                              : OrnivaIcons.wishlist,
                          iconColor: _isSaved
                              ? OrnivaColors.rubyError
                              : ext.secondaryText,
                          tooltip: _isSaved ? 'Remove from saved' : 'Save piece',
                          onPressed: _handleSave,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: OrnivaSpacing.xl),

              // Overline + name + price
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          item.category.toUpperCase(),
                          style: OrnivaTypography.overline(color: ext.goldText),
                        ),
                        const SizedBox(height: OrnivaSpacing.xs),
                        Text(
                          item.name,
                          style: context.textTheme.headlineLarge,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: OrnivaSpacing.md),
                  Text(
                    item.priceLabel,
                    style: OrnivaTypography.priceTag(
                      fontSize: 24,
                      color: context.colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: OrnivaSpacing.md),
              Text(
                item.description,
                style: context.textTheme.bodyMedium?.copyWith(height: 1.55),
              ),
              const OrnivaOrnamentalDivider(verticalPadding: OrnivaSpacing.lg),

              // Specifications row
              Row(
                children: <Widget>[
                  Expanded(
                    child: _SpecTile(
                      label: 'ORIGIN',
                      value: item.origin,
                    ),
                  ),
                  const SizedBox(width: OrnivaSpacing.sm),
                  Expanded(
                    child: _SpecTile(
                      label: 'WEIGHT',
                      value: item.weightLabel,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: OrnivaSpacing.sm),
              _SpecTile(
                label: 'CRAFTSMANSHIP',
                value: item.craftTechnique,
              ),
              const SizedBox(height: OrnivaSpacing.xl),

              // Action CTAs
              Row(
                children: <Widget>[
                  Expanded(
                    child: OrnivaSecondaryButton(
                      label: _isSaved ? 'Saved' : 'Save Piece',
                      icon: _isSaved
                          ? OrnivaIcons.wishlistFilled
                          : OrnivaIcons.wishlist,
                      onPressed: _handleSave,
                    ),
                  ),
                  const SizedBox(width: OrnivaSpacing.md),
                  Expanded(
                    child: OrnivaGoldButton(
                      label: 'Customize',
                      icon: OrnivaIcons.sparkle,
                      onPressed: widget.onCustomizeInStudio,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SpecTile extends StatelessWidget {
  const _SpecTile({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: OrnivaSpacing.md,
        vertical: OrnivaSpacing.sm + 2,
      ),
      decoration: BoxDecoration(
        color: ext.subtleSurface,
        borderRadius: OrnivaRadius.input,
        border: Border.all(
          color: ext.hairlineBorder,
          width: OrnivaBorder.hairline,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: OrnivaTypography.hallmark(color: ext.goldText)
                .copyWith(fontSize: 9),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
