import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/design_system.dart';
import '../../models/jewellery_item.dart';

/// Dedicated **Daily Jewellery Facts** archive with verified notes on
/// traditional Indian jewellery history, materials, craftsmanship, and cultural
/// significance. Supports genuine photographs, category filtering, local
/// bookmarking, and native share sheet export.
class JewelleryFactsScreen extends StatefulWidget {
  const JewelleryFactsScreen({
    super.key,
    required this.getSavedFactIds,
    required this.onToggleSaveFact,
  });

  final Set<String> Function() getSavedFactIds;
  final ValueChanged<String> onToggleSaveFact;

  @override
  State<JewelleryFactsScreen> createState() => _JewelleryFactsScreenState();
}

class _JewelleryFactsScreenState extends State<JewelleryFactsScreen> {
  static const List<String> _filters = <String>[
    'All',
    'Saved',
    'History',
    'Materials',
    'Cultural Significance',
    'Craftsmanship',
  ];

  int _selectedFilter = 0;

  Future<void> _shareFact(BuildContext btnContext, JewelleryFact fact) async {
    final box = btnContext.findRenderObject() as RenderBox?;
    final origin =
        box != null ? box.localToGlobal(Offset.zero) & box.size : null;
    try {
      await SharePlus.instance.share(
        ShareParams(
          subject: 'ORNIVA Jewellery Fact — ${fact.title}',
          text:
              '${fact.title}\n\n${fact.body}\n\nOrigin: ${fact.origin}\nSource: ${fact.sourceNote}\n\nShared from ORNIVA Indian Jewellery Heritage.',
          sharePositionOrigin: origin,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Unable to open share sheet on this device'),
            duration: Duration(seconds: 2),
          ),
        );
    }
  }

  void _toggleSave(JewelleryFact fact) {
    final wasSaved = widget.getSavedFactIds().contains(fact.stableId);
    widget.onToggleSaveFact(fact.stableId);
    setState(() {});
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            wasSaved
                ? 'Removed "${fact.title}" from saved facts'
                : 'Saved "${fact.title}" locally',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final savedIds = widget.getSavedFactIds();
    final filter = _filters[_selectedFilter];
    final facts = switch (filter) {
      'All' => OrnivaCatalogue.dailyFacts,
      'Saved' => OrnivaCatalogue.dailyFacts
          .where((f) => savedIds.contains(f.stableId))
          .toList(),
      _ => OrnivaCatalogue.dailyFacts
          .where((f) => f.category == filter)
          .toList(),
    };

    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: OrnivaSpacing.md),
          child: Center(
            child: OrnivaIconButton(
              size: 38,
              icon: OrnivaIcons.arrowBack,
              tooltip: 'Back',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ),
        title: const Text('JEWELLERY FACTS'),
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
                    'VERIFIED HERITAGE NOTES • ${OrnivaCatalogue.dailyFacts.length} FACTS',
                    style: OrnivaTypography.overline(color: ext.goldText),
                  ),
                  const SizedBox(height: OrnivaSpacing.xs),
                  Text(
                    'Daily Jewellery Facts',
                    style: context.textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Discover verified insights on traditional Indian jewellery history, materials, craftsmanship, and cultural meaning.',
                    style: context.textTheme.bodyMedium?.copyWith(height: 1.48),
                  ),
                  const SizedBox(height: OrnivaSpacing.lg),
                  OrnivaChipGroup(
                    items: _filters,
                    selectedIndex: _selectedFilter,
                    onSelected: (idx) => setState(() => _selectedFilter = idx),
                  ),
                  const SizedBox(height: OrnivaSpacing.sm),
                  Text(
                    '${facts.length} ${facts.length == 1 ? 'fact' : 'facts'} • ${savedIds.length} saved locally',
                    style: context.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          if (facts.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.all(OrnivaSpacing.xxl),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Icon(
                      OrnivaIcons.wishlist,
                      size: 42,
                      color: ext.mutedText,
                    ),
                    const SizedBox(height: OrnivaSpacing.md),
                    Text(
                      'No Saved Facts Yet',
                      style: context.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Tap the heart icon on any heritage fact to bookmark and revisit it offline anytime.',
                      textAlign: TextAlign.center,
                      style: context.textTheme.bodyMedium?.copyWith(height: 1.5),
                    ),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                OrnivaSpacing.xl,
                0,
                OrnivaSpacing.xl,
                OrnivaSpacing.section,
              ),
              sliver: SliverList.separated(
                itemCount: facts.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: OrnivaSpacing.lg),
                itemBuilder: (context, index) {
                  final fact = facts[index];
                  final isSaved = savedIds.contains(fact.stableId);
                  return _FactEditorialCard(
                    fact: fact,
                    isSaved: isSaved,
                    onToggleSave: () => _toggleSave(fact),
                    onShare: (btnCtx) => _shareFact(btnCtx, fact),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _FactEditorialCard extends StatelessWidget {
  const _FactEditorialCard({
    required this.fact,
    required this.isSaved,
    required this.onToggleSave,
    required this.onShare,
  });

  final JewelleryFact fact;
  final bool isSaved;
  final VoidCallback onToggleSave;
  final ValueChanged<BuildContext> onShare;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    return OrnivaCard(
      padding: EdgeInsets.zero,
      borderRadius: OrnivaRadius.cardLarge,
      elevated: true,
      borderColor: ext.goldAccent.withValues(alpha: 0.38),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (fact.imageAsset != null && fact.imageAsset!.isNotEmpty)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(18),
              ),
              child: SizedBox(
                height: 164,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    OrnivaJewelleryImage(
                      assetPath: fact.imageAsset,
                      fit: BoxFit.cover,
                      semanticLabel: fact.title,
                    ),
                    Positioned(
                      top: 10,
                      left: 10,
                      child: OrnivaBadge(
                        label: fact.category,
                        tone: OrnivaBadgeTone.champagne,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Padding(
            padding: OrnivaSpacing.cardPaddingLarge,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Row(
                        children: <Widget>[
                          Icon(
                            Icons.verified_outlined,
                            size: 14,
                            color: ext.goldText,
                          ),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              'VERIFIED • ${fact.tag}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: OrnivaTypography.hallmark(
                                color: ext.goldText,
                              ).copyWith(fontSize: 8.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                    OrnivaIconButton(
                      size: 32,
                      icon: isSaved
                          ? OrnivaIcons.wishlistFilled
                          : OrnivaIcons.wishlist,
                      iconColor: isSaved ? OrnivaColors.rubyError : ext.goldText,
                      onPressed: onToggleSave,
                      tooltip: isSaved ? 'Remove saved fact' : 'Save fact',
                    ),
                    const SizedBox(width: OrnivaSpacing.xs),
                    Builder(
                      builder: (btnCtx) => OrnivaIconButton(
                        size: 32,
                        icon: Icons.share_outlined,
                        iconColor: ext.goldText,
                        onPressed: () => onShare(btnCtx),
                        tooltip: 'Share fact',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: OrnivaSpacing.sm),
                Text(
                  fact.title,
                  style: context.textTheme.headlineSmall,
                ),
                const SizedBox(height: 6),
                Text(
                  fact.body,
                  style: context.textTheme.bodyMedium?.copyWith(height: 1.54),
                ),
                const OrnivaOrnamentalDivider(
                  verticalPadding: OrnivaSpacing.md,
                  motifSize: 4,
                ),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        fact.origin.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: OrnivaTypography.hallmark(color: ext.mutedText)
                            .copyWith(fontSize: 8.8),
                      ),
                    ),
                    const SizedBox(width: OrnivaSpacing.sm),
                    Flexible(
                      child: Text(
                        fact.sourceNote,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        style: context.textTheme.bodySmall?.copyWith(
                          fontSize: 10.2,
                          color: ext.goldText,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
