import 'package:material_ui/material_ui.dart';

import '../../core/design_system.dart';
import '../../models/jewellery_item.dart';

/// Dedicated **Recently Viewed History** page for **ORNIVA**.
///
/// Displays deduplicated viewing history (most recent first), supports opening
/// any ornament's full detail page, removing individual entries, and clearing
/// all history with confirmation — persisted entirely on-device.
class RecentlyViewedScreen extends StatefulWidget {
  const RecentlyViewedScreen({
    super.key,
    required this.getRecentlyViewedIds,
    required this.savedIds,
    required this.onToggleSave,
    required this.onOpenItem,
    required this.onRemoveHistoryItem,
    required this.onClearHistory,
    required this.onExplore,
  });

  final List<String> Function() getRecentlyViewedIds;
  final Set<String> savedIds;
  final ValueChanged<String> onToggleSave;
  final void Function(JewelleryItem item, {String? heroTag}) onOpenItem;
  final ValueChanged<String> onRemoveHistoryItem;
  final VoidCallback onClearHistory;
  final VoidCallback onExplore;

  @override
  State<RecentlyViewedScreen> createState() => _RecentlyViewedScreenState();
}

class _RecentlyViewedScreenState extends State<RecentlyViewedScreen> {
  Future<void> _confirmClearAll(int count) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Clear viewing history?'),
          content: Text(
            'Remove all $count recently viewed ${count == 1 ? 'ornament' : 'ornaments'} from your local history?',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Clear History'),
            ),
          ],
        );
      },
    );
    if (confirmed == true && mounted) {
      widget.onClearHistory();
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final items = widget
        .getRecentlyViewedIds()
        .map(OrnivaCatalogue.findById)
        .whereType<JewelleryItem>()
        .toList();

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
        title: const Text('HISTORY'),
        actions: <Widget>[
          if (items.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: OrnivaSpacing.md),
              child: Center(
                child: OrnivaTextButton(
                  label: 'Clear',
                  onPressed: () => _confirmClearAll(items.length),
                ),
              ),
            ),
        ],
      ),
      body: items.isEmpty
          ? Center(
              child: SingleChildScrollView(
                padding: OrnivaSpacing.screenPadding,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: ext.heroGradient,
                        border: Border.all(
                          color: ext.goldAccent.withValues(alpha: 0.45),
                          width: OrnivaBorder.thin,
                        ),
                      ),
                      child: Icon(
                        Icons.history_rounded,
                        size: 38,
                        color: ext.goldText,
                      ),
                    ),
                    const SizedBox(height: OrnivaSpacing.xl),
                    Text(
                      'VIEWING HISTORY',
                      style: OrnivaTypography.overline(color: ext.goldText),
                    ),
                    const SizedBox(height: OrnivaSpacing.xs),
                    Text(
                      'No Recently Viewed Items',
                      style: context.textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: OrnivaSpacing.sm),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 290),
                      child: Text(
                        'Every ornament whose detail page you open is recorded here automatically without duplicates.',
                        style: context.textTheme.bodyMedium?.copyWith(
                          height: 1.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: OrnivaSpacing.xl),
                    OrnivaGoldButton(
                      label: 'Explore Catalogue',
                      trailingIcon: OrnivaIcons.arrowRight,
                      expand: false,
                      onPressed: () {
                        Navigator.of(context).pop();
                        widget.onExplore();
                      },
                    ),
                  ],
                ),
              ),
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
                                      'RECENTLY VIEWED',
                                      style: OrnivaTypography.overline(
                                        color: ext.goldText,
                                      ),
                                    ),
                                    const SizedBox(height: OrnivaSpacing.xs),
                                    Text(
                                      '${items.length} ${items.length == 1 ? 'Ornament' : 'Ornaments'}',
                                      style: context.textTheme.headlineMedium,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Most recent first • No duplicates',
                                      style: context.textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              OrnivaSecondaryButton(
                                label: 'Clear History',
                                expand: false,
                                onPressed: () => _confirmClearAll(items.length),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    OrnivaSpacing.xl,
                    OrnivaSpacing.xs,
                    OrnivaSpacing.xl,
                    OrnivaSpacing.xxxl,
                  ),
                  sliver: SliverList.separated(
                    itemCount: items.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: OrnivaSpacing.md),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final isSaved = widget.savedIds.contains(item.id);
                      final heroTag = 'history_${item.id}';
                      return OrnivaCard(
                        onTap: () {
                          widget.onOpenItem(item, heroTag: heroTag);
                          setState(() {});
                        },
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
                                  Row(
                                    children: <Widget>[
                                      OrnivaBadge(
                                        label: index == 0
                                            ? 'LATEST'
                                            : '#${index + 1}',
                                        tone: index == 0
                                            ? OrnivaBadgeTone.champagne
                                            : OrnivaBadgeTone.neutral,
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          item.category.toUpperCase(),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: OrnivaTypography.hallmark(
                                            color: ext.goldText,
                                          ).copyWith(fontSize: 8.8),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.textTheme.headlineSmall
                                        ?.copyWith(fontSize: 18.5),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item.region,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item.priceLabel,
                                    style: OrnivaTypography.priceTagSmall(
                                      color: context.colorScheme.onSurface,
                                    ).copyWith(fontSize: 13),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              children: <Widget>[
                                OrnivaIconButton(
                                  size: 32,
                                  icon: isSaved
                                      ? OrnivaIcons.wishlistFilled
                                      : OrnivaIcons.wishlist,
                                  iconColor: isSaved
                                      ? OrnivaColors.rubyError
                                      : ext.secondaryText,
                                  tooltip: isSaved
                                      ? 'Remove from favourites'
                                      : 'Add to favourites',
                                  onPressed: () {
                                    widget.onToggleSave(item.id);
                                    setState(() {});
                                  },
                                ),
                                const SizedBox(height: 6),
                                OrnivaIconButton(
                                  size: 30,
                                  icon: OrnivaIcons.close,
                                  iconColor: ext.mutedText,
                                  hasBorder: false,
                                  backgroundColor: ext.subtleSurface,
                                  tooltip: 'Remove from history',
                                  onPressed: () {
                                    widget.onRemoveHistoryItem(item.id);
                                    setState(() {});
                                  },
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
            ),
    );
  }
}
