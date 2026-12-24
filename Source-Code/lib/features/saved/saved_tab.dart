import 'package:material_ui/material_ui.dart';

import '../../core/design_system.dart';
import '../../models/jewellery_item.dart';

/// Saved tab — personal jewellery box displaying favourited pieces synced live
/// with Home and Explore.
class SavedTab extends StatelessWidget {
  const SavedTab({
    super.key,
    required this.savedIds,
    required this.onToggleSave,
    required this.onOpenExplore,
  });

  final Set<String> savedIds;
  final ValueChanged<String> onToggleSave;
  final VoidCallback onOpenExplore;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final savedItems = OrnivaCatalogue.items
        .where((item) => savedIds.contains(item.id))
        .toList();
    final totalInr = savedItems.fold<int>(0, (sum, item) => sum + item.priceInr);

    return Scaffold(
      appBar: AppBar(
        title: const Text('SAVED'),
      ),
      body: savedItems.isEmpty
          ? Center(
              child: Padding(
                padding: OrnivaSpacing.screenPadding,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      width: 84,
                      height: 84,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: ext.goldTint,
                        border: Border.all(
                          color: ext.goldAccent.withValues(alpha: 0.45),
                          width: OrnivaBorder.hairline,
                        ),
                      ),
                      child: Icon(
                        OrnivaIcons.wishlist,
                        size: 34,
                        color: ext.goldText,
                      ),
                    ),
                    const SizedBox(height: OrnivaSpacing.xl),
                    Text(
                      'Your Jewellery Box is Empty',
                      style: context.textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: OrnivaSpacing.sm),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 280),
                      child: Text(
                        'Tap the heart on any creation in Home or Explore to save it here.',
                        style: context.textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: OrnivaSpacing.xl),
                    OrnivaPrimaryButton(
                      label: 'Explore Creations',
                      trailingIcon: OrnivaIcons.arrowRight,
                      expand: false,
                      onPressed: onOpenExplore,
                    ),
                  ],
                ),
              ),
            )
          : SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                OrnivaSpacing.xl,
                OrnivaSpacing.sm,
                OrnivaSpacing.xl,
                OrnivaSpacing.xxxl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  OrnivaCard(
                    gradient: ext.heroGradient,
                    elevated: true,
                    padding: OrnivaSpacing.cardPaddingLarge,
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'SAVED COLLECTION',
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
                                '${savedItems.length} ${savedItems.length == 1 ? 'piece' : 'pieces'} saved locally',
                                style: context.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        const OrnivaBadge(
                          label: 'OFFLINE',
                          icon: OrnivaIcons.certificate,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: OrnivaSpacing.xl),
                  for (final item in savedItems) ...<Widget>[
                    OrnivaCard(
                      padding: const EdgeInsets.all(OrnivaSpacing.md),
                      child: Row(
                        children: <Widget>[
                          ClipRRect(
                            borderRadius: OrnivaRadius.input,
                            child: SizedBox(
                              width: 72,
                              height: 72,
                              child: item.imageAsset != null
                                  ? Image.asset(
                                      item.imageAsset!,
                                      fit: BoxFit.cover,
                                    )
                                  : DecoratedBox(
                                      decoration: BoxDecoration(
                                        gradient: ext.heroGradient,
                                      ),
                                      child: Icon(
                                        OrnivaIcons.gem,
                                        color: ext.goldAccent,
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(width: OrnivaSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  item.category.toUpperCase(),
                                  style: OrnivaTypography.overline(
                                    color: ext.goldText,
                                  ).copyWith(fontSize: 9.5),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item.name,
                                  style: context.textTheme.headlineSmall
                                      ?.copyWith(fontSize: 19),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${item.priceLabel}  •  ${item.weightLabel}',
                                  style: context.textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          OrnivaIconButton(
                            size: 36,
                            icon: OrnivaIcons.wishlistFilled,
                            iconColor: OrnivaColors.rubyError,
                            tooltip: 'Remove from saved',
                            onPressed: () => onToggleSave(item.id),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: OrnivaSpacing.md),
                  ],
                ],
              ),
            ),
    );
  }
}
