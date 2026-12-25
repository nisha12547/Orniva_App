import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design_system.dart';
import '../../models/jewellery_item.dart';
import '../splash/splash_screen.dart';

/// Comprehensive, museum-grade jewellery information screen for **ORNIVA**.
///
/// Includes:
/// - Large zoomable photograph (`Hero` flight + fullscreen pinch-to-zoom)
/// - Jewellery name, origin, region, purity hallmark & material composition
/// - History & Cultural Significance editorial cards
/// - Traditional Uses pills & numbered Interesting Facts
/// - Favourite (live-synced) & Share (clipboard copy card)
/// - Related Jewellery ensemble strip & Similar Designs 2-column grid
class JewelleryDetailScreen extends StatefulWidget {
  const JewelleryDetailScreen({
    super.key,
    required this.item,
    required this.isSaved,
    required this.savedIds,
    required this.onToggleSave,
    required this.onCustomizeInStudio,
    required this.onOpenRelated,
    this.onCompare,
    this.onAddToCollection,
    this.heroTag,
  });

  final JewelleryItem item;
  final bool isSaved;
  final Set<String> savedIds;
  final ValueChanged<String> onToggleSave;
  final VoidCallback onCustomizeInStudio;
  final ValueChanged<JewelleryItem> onOpenRelated;
  final ValueChanged<JewelleryItem>? onCompare;
  final ValueChanged<JewelleryItem>? onAddToCollection;
  final String? heroTag;

  @override
  State<JewelleryDetailScreen> createState() => _JewelleryDetailScreenState();
}

class _JewelleryDetailScreenState extends State<JewelleryDetailScreen> {
  late bool _saved = widget.isSaved;

  void _toggleSave() {
    setState(() => _saved = !_saved);
    widget.onToggleSave(widget.item.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            _saved
                ? 'Added ${widget.item.name} to Favourites'
                : 'Removed ${widget.item.name} from Favourites',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Future<void> _sharePiece() async {
    final item = widget.item;
    final summary = StringBuffer()
      ..writeln('ORNIVA — ${item.name}')
      ..writeln('Category: ${item.category}')
      ..writeln('Origin: ${item.origin}')
      ..writeln('Region: ${item.region}')
      ..writeln('Material: ${item.material}')
      ..writeln('Estimate: ${item.priceLabel} (${item.weightLabel})');

    await Clipboard.setData(ClipboardData(text: summary.toString().trim()));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Copied ${item.name} details to share'),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _openZoomViewer() {
    final item = widget.item;
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        opaque: false,
        barrierColor: OrnivaColors.darkScaffold.withValues(alpha: 0.96),
        transitionDuration: OrnivaMotion.standard,
        pageBuilder: (viewerContext, _, _) {
          return Scaffold(
            backgroundColor: OrnivaColors.darkScaffold,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              leading: IconButton(
                icon: const Icon(
                  OrnivaIcons.close,
                  color: OrnivaColors.pureIvory,
                ),
                onPressed: () => Navigator.of(viewerContext).pop(),
              ),
              title: Text(
                item.name,
                style: OrnivaTypography.brandWordmark(
                  fontSize: 18,
                  color: OrnivaColors.pureIvory,
                ).copyWith(letterSpacing: 1.2),
              ),
            ),
            body: Center(
              child: InteractiveViewer(
                minScale: 1.0,
                maxScale: 4.0,
                child: OrnivaJewelleryImage(
                  assetPath: item.imageAsset,
                  fit: BoxFit.contain,
                  fallbackIconSize: 72,
                  semanticLabel: item.name,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _navigateToPiece(JewelleryItem other) {
    widget.onOpenRelated(other);
    Navigator.of(context).pushReplacement(
      ornivaSilkRoute<void>(
        JewelleryDetailScreen(
          item: other,
          isSaved: widget.savedIds.contains(other.id),
          savedIds: widget.savedIds,
          onToggleSave: widget.onToggleSave,
          onCustomizeInStudio: widget.onCustomizeInStudio,
          onOpenRelated: widget.onOpenRelated,
          onCompare: widget.onCompare,
          onAddToCollection: widget.onAddToCollection,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final item = widget.item;
    final related = OrnivaCatalogue.relatedJewelleryFor(item);
    final similar = OrnivaCatalogue.similarDesignsFor(item);

    final heroImage = OrnivaJewelleryImage(
      assetPath: item.imageAsset,
      width: double.infinity,
      height: double.infinity,
      fallbackIconSize: 64,
      semanticLabel: item.name,
    );

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: <Widget>[
          // Large zoomable hero photograph
          SliverAppBar(
            expandedHeight: 410,
            pinned: true,
            stretch: true,
            leading: Padding(
              padding: const EdgeInsets.all(OrnivaSpacing.sm),
              child: OrnivaIconButton(
                size: 38,
                icon: OrnivaIcons.arrowBack,
                backgroundColor: OrnivaColors.pureIvory.withValues(alpha: 0.92),
                iconColor: OrnivaColors.espresso,
                tooltip: 'Back',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            actions: <Widget>[
              if (widget.onAddToCollection != null)
                Padding(
                  padding: const EdgeInsets.only(
                    top: OrnivaSpacing.sm,
                    bottom: OrnivaSpacing.sm,
                    right: OrnivaSpacing.xs,
                  ),
                  child: OrnivaIconButton(
                    size: 38,
                    icon: Icons.collections_bookmark_outlined,
                    backgroundColor: OrnivaColors.pureIvory.withValues(
                      alpha: 0.92,
                    ),
                    iconColor: OrnivaColors.espresso,
                    tooltip: 'Add to collection',
                    onPressed: () => widget.onAddToCollection!(item),
                  ),
                ),
              if (widget.onCompare != null)
                Padding(
                  padding: const EdgeInsets.only(
                    top: OrnivaSpacing.sm,
                    bottom: OrnivaSpacing.sm,
                    right: OrnivaSpacing.xs,
                  ),
                  child: OrnivaIconButton(
                    size: 38,
                    icon: Icons.compare_arrows_rounded,
                    backgroundColor: OrnivaColors.pureIvory.withValues(
                      alpha: 0.92,
                    ),
                    iconColor: OrnivaColors.espresso,
                    tooltip: 'Compare piece',
                    onPressed: () => widget.onCompare!(item),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: OrnivaSpacing.sm),
                child: OrnivaIconButton(
                  size: 38,
                  icon: OrnivaIcons.share,
                  backgroundColor: OrnivaColors.pureIvory.withValues(
                    alpha: 0.92,
                  ),
                  iconColor: OrnivaColors.espresso,
                  tooltip: 'Share piece',
                  onPressed: _sharePiece,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  OrnivaSpacing.xs,
                  OrnivaSpacing.sm,
                  OrnivaSpacing.md,
                  OrnivaSpacing.sm,
                ),
                child: OrnivaIconButton(
                  size: 38,
                  icon: _saved
                      ? OrnivaIcons.wishlistFilled
                      : OrnivaIcons.wishlist,
                  backgroundColor: OrnivaColors.pureIvory.withValues(
                    alpha: 0.92,
                  ),
                  iconColor: _saved
                      ? OrnivaColors.rubyError
                      : OrnivaColors.espresso,
                  tooltip: _saved
                      ? 'Remove from favourites'
                      : 'Add to favourites',
                  onPressed: _toggleSave,
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: GestureDetector(
                onTap: _openZoomViewer,
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    if (widget.heroTag != null)
                      Hero(tag: widget.heroTag!, child: heroImage)
                    else
                      heroImage,
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: <Color>[
                            OrnivaColors.espresso.withValues(alpha: 0.16),
                            Colors.transparent,
                            OrnivaColors.espresso.withValues(alpha: 0.50),
                          ],
                          stops: const <double>[0.0, 0.55, 1.0],
                        ),
                      ),
                    ),
                    Positioned(
                      left: OrnivaSpacing.xl,
                      bottom: OrnivaSpacing.lg,
                      child: OrnivaBadge(
                        label: item.hallmark,
                        icon: OrnivaIcons.hallmark,
                      ),
                    ),
                    Positioned(
                      right: OrnivaSpacing.xl,
                      bottom: OrnivaSpacing.lg,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: OrnivaColors.espresso.withValues(alpha: 0.68),
                          borderRadius: OrnivaRadius.chip,
                          border: Border.all(
                            color: OrnivaColors.champagneLight.withValues(
                              alpha: 0.4,
                            ),
                            width: OrnivaBorder.hairline,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const Icon(
                              Icons.zoom_in_rounded,
                              size: 13,
                              color: OrnivaColors.champagneLight,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'TAP TO ZOOM',
                              style: OrnivaTypography.hallmark(
                                color: OrnivaColors.pureIvory,
                              ).copyWith(fontSize: 8.6),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Full editorial dossier body
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              OrnivaSpacing.xl,
              OrnivaSpacing.xl,
              OrnivaSpacing.xl,
              OrnivaSpacing.section,
            ),
            sliver: SliverList(
              delegate: SliverChildListDelegate(<Widget>[
                // Title, Category, Price & Overview
                OrnivaFadeSlideIn(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Text(
                            item.category.toUpperCase(),
                            style: OrnivaTypography.overline(
                              color: ext.goldText,
                            ),
                          ),
                          if (item.isBridal) ...<Widget>[
                            const SizedBox(width: OrnivaSpacing.sm),
                            const OrnivaBadge(
                              label: 'BRIDAL',
                              tone: OrnivaBadgeTone.ruby,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: OrnivaSpacing.xs),
                      Text(
                        item.name,
                        style: context.textTheme.displaySmall?.copyWith(
                          height: 1.12,
                        ),
                      ),
                      const SizedBox(height: OrnivaSpacing.sm),
                      Row(
                        children: <Widget>[
                          Icon(
                            Icons.location_on_outlined,
                            size: 16,
                            color: ext.goldText,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              item.region,
                              style: context.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Text(
                            item.priceLabel,
                            style: OrnivaTypography.priceTag(
                              fontSize: 27,
                              color: context.colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: OrnivaSpacing.md),
                      Text(
                        item.description,
                        style: context.textTheme.bodyLarge?.copyWith(
                          height: 1.58,
                        ),
                      ),
                    ],
                  ),
                ),

                const OrnivaOrnamentalDivider(
                  verticalPadding: OrnivaSpacing.xl,
                ),

                // Origin, Region & Material Profile
                Text(
                  'ORIGIN, REGION & MATERIAL',
                  style: OrnivaTypography.overline(color: ext.goldText),
                ),
                const SizedBox(height: OrnivaSpacing.md),
                _DetailInfoCard(
                  icon: Icons.public_outlined,
                  label: 'ORIGIN & TRADITION',
                  value: item.origin,
                ),
                const SizedBox(height: OrnivaSpacing.sm),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _DetailInfoCard(
                        icon: Icons.location_on_outlined,
                        label: 'REGION',
                        value: item.region,
                      ),
                    ),
                    const SizedBox(width: OrnivaSpacing.sm),
                    Expanded(
                      child: _DetailInfoCard(
                        icon: OrnivaIcons.sizing,
                        label: 'WEIGHT',
                        value: item.weightLabel,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: OrnivaSpacing.sm),
                _DetailInfoCard(
                  icon: OrnivaIcons.gem,
                  label: 'MATERIAL COMPOSITION',
                  value: item.material,
                ),
                const SizedBox(height: OrnivaSpacing.sm),
                _DetailInfoCard(
                  icon: OrnivaIcons.artisan,
                  label: 'TECHNIQUE',
                  value: item.craftTechnique,
                ),

                const SizedBox(height: OrnivaSpacing.xxl),

                // History
                _NarrativeCard(
                  icon: OrnivaIcons.heirloom,
                  eyebrow: 'HISTORY',
                  title: 'Lineage & Craft Heritage',
                  body: item.history,
                ),
                const SizedBox(height: OrnivaSpacing.md),

                // Cultural Significance
                _NarrativeCard(
                  icon: OrnivaIcons.royal,
                  eyebrow: 'CULTURAL SIGNIFICANCE',
                  title: 'Meaning in Indian Tradition',
                  body: item.culturalSignificance,
                  highlighted: true,
                ),

                const SizedBox(height: OrnivaSpacing.xxl),

                // Traditional Uses
                Text(
                  'TRADITIONAL USES & OCCASIONS',
                  style: OrnivaTypography.overline(color: ext.goldText),
                ),
                const SizedBox(height: OrnivaSpacing.md),
                Wrap(
                  spacing: OrnivaSpacing.sm,
                  runSpacing: OrnivaSpacing.sm,
                  children: item.traditionalUses
                      .map(
                        (use) => OrnivaBadge(
                          label: use,
                          icon: OrnivaIcons.sparkle,
                          tone: OrnivaBadgeTone.champagne,
                        ),
                      )
                      .toList(),
                ),

                const SizedBox(height: OrnivaSpacing.xxl),

                // Interesting Facts
                Text(
                  'INTERESTING FACTS',
                  style: OrnivaTypography.overline(color: ext.goldText),
                ),
                const SizedBox(height: OrnivaSpacing.md),
                OrnivaCard(
                  padding: OrnivaSpacing.cardPaddingLarge,
                  child: Column(
                    children: List<Widget>.generate(
                      item.interestingFacts.length,
                      (index) {
                        final fact = item.interestingFacts[index];
                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: index == item.interestingFacts.length - 1
                                ? 0
                                : OrnivaSpacing.md,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Container(
                                width: 26,
                                height: 26,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: ext.goldTint,
                                  border: Border.all(
                                    color: ext.goldAccent.withValues(
                                      alpha: 0.45,
                                    ),
                                    width: OrnivaBorder.hairline,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    '${index + 1}',
                                    style: OrnivaTypography.hallmark(
                                      color: ext.goldText,
                                    ).copyWith(fontSize: 10),
                                  ),
                                ),
                              ),
                              const SizedBox(width: OrnivaSpacing.md),
                              Expanded(
                                child: Text(
                                  fact,
                                  style: context.textTheme.bodyMedium?.copyWith(
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),

                // Related Jewellery (complementary pieces across categories)
                if (related.isNotEmpty) ...<Widget>[
                  const SizedBox(height: OrnivaSpacing.xxxl),
                  const OrnivaSectionHeader(
                    overline: 'Pair Into An Ensemble',
                    title: 'Related Jewellery',
                  ),
                  const SizedBox(height: OrnivaSpacing.md),
                  SizedBox(
                    height: 118,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      itemCount: related.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(width: OrnivaSpacing.md),
                      itemBuilder: (context, index) {
                        final other = related[index];
                        return _CompactPieceCard(
                          item: other,
                          onTap: () => _navigateToPiece(other),
                        );
                      },
                    ),
                  ),
                ],

                // Similar Designs (2-column grid matching category/region/tier)
                if (similar.isNotEmpty) ...<Widget>[
                  const SizedBox(height: OrnivaSpacing.xxxl),
                  const OrnivaSectionHeader(
                    overline: 'Matching Lineage',
                    title: 'Similar Designs',
                  ),
                  const SizedBox(height: OrnivaSpacing.md),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: similar.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: OrnivaSpacing.md,
                      crossAxisSpacing: OrnivaSpacing.md,
                      childAspectRatio: MediaQuery.sizeOf(context).width < 400
                          ? 0.50
                          : 0.56,
                    ),
                    itemBuilder: (context, index) {
                      final other = similar[index];
                      return OrnivaCatalogueCard(
                        item: other,
                        heroPrefix: 'similar_${item.id}',
                        isSaved: widget.savedIds.contains(other.id),
                        onWishlistTap: () {
                          widget.onToggleSave(other.id);
                          setState(() {});
                        },
                        onTap: () => _navigateToPiece(other),
                      );
                    },
                  ),
                ],
              ]),
            ),
          ),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: ext.cardSurface,
          border: Border(
            top: BorderSide(
              color: ext.hairlineBorder,
              width: OrnivaBorder.hairline,
            ),
          ),
          boxShadow: OrnivaShadows.elevated(context),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: OrnivaSpacing.xl,
              vertical: OrnivaSpacing.md,
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: OrnivaSecondaryButton(
                    label: _saved ? 'Favourited' : 'Favourite',
                    icon: _saved
                        ? OrnivaIcons.wishlistFilled
                        : OrnivaIcons.wishlist,
                    onPressed: _toggleSave,
                  ),
                ),
                const SizedBox(width: OrnivaSpacing.md),
                Expanded(
                  child: OrnivaGoldButton(
                    label: 'Customize',
                    icon: OrnivaIcons.sparkle,
                    onPressed: () {
                      Navigator.of(context).popUntil((r) => r.isFirst);
                      widget.onCustomizeInStudio();
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailInfoCard extends StatelessWidget {
  const _DetailInfoCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(OrnivaSpacing.md),
      decoration: BoxDecoration(
        color: ext.cardSurface,
        borderRadius: OrnivaRadius.input,
        border: Border.all(
          color: ext.hairlineBorder,
          width: OrnivaBorder.hairline,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 17, color: ext.goldText),
          const SizedBox(width: OrnivaSpacing.sm + 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label,
                  style: OrnivaTypography.hallmark(color: ext.goldText)
                      .copyWith(fontSize: 8.6),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                    height: 1.38,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NarrativeCard extends StatelessWidget {
  const _NarrativeCard({
    required this.icon,
    required this.eyebrow,
    required this.title,
    required this.body,
    this.highlighted = false,
  });

  final IconData icon;
  final String eyebrow;
  final String title;
  final String body;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    return OrnivaCard(
      padding: OrnivaSpacing.cardPaddingLarge,
      gradient: highlighted ? ext.heroGradient : null,
      borderColor: highlighted ? ext.goldAccent.withValues(alpha: 0.45) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, size: 17, color: ext.goldText),
              const SizedBox(width: OrnivaSpacing.sm),
              Text(
                eyebrow,
                style: OrnivaTypography.overline(color: ext.goldText)
                    .copyWith(fontSize: 9.8),
              ),
            ],
          ),
          const SizedBox(height: OrnivaSpacing.xs + 2),
          Text(title, style: context.textTheme.headlineSmall),
          const SizedBox(height: OrnivaSpacing.sm),
          Text(
            body,
            style: context.textTheme.bodyMedium?.copyWith(height: 1.58),
          ),
        ],
      ),
    );
  }
}

class _CompactPieceCard extends StatelessWidget {
  const _CompactPieceCard({required this.item, required this.onTap});

  final JewelleryItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    return OrnivaCard(
      onTap: onTap,
      padding: const EdgeInsets.all(OrnivaSpacing.sm + 2),
      child: SizedBox(
        width: 228,
        child: Row(
          children: <Widget>[
            OrnivaJewelleryImage(
              assetPath: item.imageAsset,
              width: 82,
              height: 82,
              borderRadius: OrnivaRadius.input,
              fallbackIconSize: 28,
              semanticLabel: item.name,
            ),
            const SizedBox(width: OrnivaSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    item.category.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: OrnivaTypography.hallmark(color: ext.goldText)
                        .copyWith(fontSize: 8.8),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.titleSmall,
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
          ],
        ),
      ),
    );
  }
}
