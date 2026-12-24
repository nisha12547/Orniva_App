import 'package:material_ui/material_ui.dart';

import '../../core/design_system.dart';
import '../../models/jewellery_item.dart';
import '../splash/splash_screen.dart';

/// Full-screen luxury detail page for an individual **ORNIVA** ornament.
///
/// Features a smooth `Hero` photograph header, origin & hallmark chips,
/// full craftsmanship narrative, specification grid, related creations strip,
/// and anchored Save / Customize in Studio actions.
class JewelleryDetailScreen extends StatefulWidget {
  const JewelleryDetailScreen({
    super.key,
    required this.item,
    required this.isSaved,
    required this.savedIds,
    required this.onToggleSave,
    required this.onCustomizeInStudio,
    required this.onOpenRelated,
    this.heroTag,
  });

  final JewelleryItem item;
  final bool isSaved;
  final Set<String> savedIds;
  final ValueChanged<String> onToggleSave;
  final VoidCallback onCustomizeInStudio;
  final ValueChanged<JewelleryItem> onOpenRelated;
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
                ? 'Saved ${widget.item.name} to your Jewellery Box'
                : 'Removed ${widget.item.name} from Saved',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _sharePiece() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            '${widget.item.name} • ${widget.item.origin} (${widget.item.priceLabel})',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final item = widget.item;
    final related = OrnivaCatalogue.items
        .where((other) => other.id != item.id)
        .where(
          (other) =>
              other.category == item.category ||
              other.isBridal == item.isBridal,
        )
        .take(4)
        .toList();

    final imageWidget = OrnivaJewelleryImage(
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
          // Sliver full-width genuine photograph header
          SliverAppBar(
            expandedHeight: 370,
            pinned: true,
            stretch: true,
            leading: Padding(
              padding: const EdgeInsets.all(OrnivaSpacing.sm),
              child: OrnivaIconButton(
                size: 38,
                icon: OrnivaIcons.arrowBack,
                backgroundColor:
                    OrnivaColors.pureIvory.withValues(alpha: 0.90),
                iconColor: OrnivaColors.espresso,
                tooltip: 'Back',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            actions: <Widget>[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: OrnivaSpacing.sm),
                child: OrnivaIconButton(
                  size: 38,
                  icon: OrnivaIcons.share,
                  backgroundColor:
                      OrnivaColors.pureIvory.withValues(alpha: 0.90),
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
                  backgroundColor:
                      OrnivaColors.pureIvory.withValues(alpha: 0.90),
                  iconColor:
                      _saved ? OrnivaColors.rubyError : OrnivaColors.espresso,
                  tooltip: _saved ? 'Remove from saved' : 'Save piece',
                  onPressed: _toggleSave,
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  if (widget.heroTag != null)
                    Hero(tag: widget.heroTag!, child: imageWidget)
                  else
                    imageWidget,
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: <Color>[
                          OrnivaColors.espresso.withValues(alpha: 0.16),
                          Colors.transparent,
                          OrnivaColors.espresso.withValues(alpha: 0.42),
                        ],
                        stops: const <double>[0.0, 0.52, 1.0],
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
                ],
              ),
            ),
          ),

          // Editorial details body
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              OrnivaSpacing.xl,
              OrnivaSpacing.xl,
              OrnivaSpacing.xl,
              OrnivaSpacing.section,
            ),
            sliver: SliverList(
              delegate: SliverChildListDelegate(<Widget>[
                OrnivaFadeSlideIn(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Text(
                            item.category.toUpperCase(),
                            style:
                                OrnivaTypography.overline(color: ext.goldText),
                          ),
                          const SizedBox(width: OrnivaSpacing.sm),
                          if (item.isBridal)
                            const OrnivaBadge(
                              label: 'BRIDAL',
                              tone: OrnivaBadgeTone.ruby,
                            ),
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
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: <Widget>[
                          Icon(
                            Icons.location_on_outlined,
                            size: 16,
                            color: ext.goldText,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              item.origin,
                              style: context.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Text(
                            item.priceLabel,
                            style: OrnivaTypography.priceTag(
                              fontSize: 28,
                              color: context.colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const OrnivaOrnamentalDivider(
                  verticalPadding: OrnivaSpacing.xl,
                ),

                // Craftsmanship Story
                Text(
                  'HERITAGE & DESCRIPTION',
                  style: OrnivaTypography.overline(color: ext.goldText),
                ),
                const SizedBox(height: OrnivaSpacing.sm),
                Text(
                  item.description,
                  style: context.textTheme.bodyLarge?.copyWith(height: 1.6),
                ),
                const SizedBox(height: OrnivaSpacing.xxl),

                // Specifications grid
                Text(
                  'SPECIFICATIONS',
                  style: OrnivaTypography.overline(color: ext.goldText),
                ),
                const SizedBox(height: OrnivaSpacing.md),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _DetailSpecTile(
                        label: 'CATEGORY',
                        value: item.category,
                        icon: OrnivaIcons.gem,
                      ),
                    ),
                    const SizedBox(width: OrnivaSpacing.sm),
                    Expanded(
                      child: _DetailSpecTile(
                        label: 'REGION',
                        value: item.origin,
                        icon: Icons.location_on_outlined,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: OrnivaSpacing.sm),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _DetailSpecTile(
                        label: 'WEIGHT',
                        value: item.weightLabel,
                        icon: OrnivaIcons.sizing,
                      ),
                    ),
                    const SizedBox(width: OrnivaSpacing.sm),
                    Expanded(
                      child: _DetailSpecTile(
                        label: 'PURITY',
                        value: item.hallmark,
                        icon: OrnivaIcons.hallmark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: OrnivaSpacing.sm),
                _DetailSpecTile(
                  label: 'TECHNIQUE',
                  value: item.craftTechnique,
                  icon: OrnivaIcons.artisan,
                ),
                const SizedBox(height: OrnivaSpacing.xxl),

                // Assurance card
                const OrnivaInfoTile(
                  icon: OrnivaIcons.certificate,
                  title: 'Authenticated Heritage Craft',
                  subtitle:
                      'Photograph sourced from licensed open museum & Wikimedia archives.',
                ),

                if (related.isNotEmpty) ...<Widget>[
                  const SizedBox(height: OrnivaSpacing.xxxl),
                  const OrnivaSectionHeader(
                    overline: 'You May Also Admire',
                    title: 'Related Ornaments',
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
                        return OrnivaCard(
                          onTap: () {
                            widget.onOpenRelated(other);
                            Navigator.of(context).pushReplacement(
                              ornivaSilkRoute<void>(
                                JewelleryDetailScreen(
                                  item: other,
                                  isSaved: widget.savedIds.contains(other.id),
                                  savedIds: widget.savedIds,
                                  onToggleSave: widget.onToggleSave,
                                  onCustomizeInStudio:
                                      widget.onCustomizeInStudio,
                                  onOpenRelated: widget.onOpenRelated,
                                ),
                              ),
                            );
                          },
                          padding: const EdgeInsets.all(OrnivaSpacing.sm + 2),
                          child: SizedBox(
                            width: 224,
                            child: Row(
                              children: <Widget>[
                                OrnivaJewelleryImage(
                                  assetPath: other.imageAsset,
                                  width: 82,
                                  height: 82,
                                  borderRadius: OrnivaRadius.input,
                                  fallbackIconSize: 28,
                                  semanticLabel: other.name,
                                ),
                                const SizedBox(width: OrnivaSpacing.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: <Widget>[
                                      Text(
                                        other.category.toUpperCase(),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: OrnivaTypography.hallmark(
                                          color: ext.goldText,
                                        ).copyWith(fontSize: 8.8),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        other.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: context.textTheme.titleSmall,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        other.priceLabel,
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
                      },
                    ),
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
                    label: _saved ? 'Saved' : 'Save Piece',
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

class _DetailSpecTile extends StatelessWidget {
  const _DetailSpecTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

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
        children: <Widget>[
          Icon(icon, size: 17, color: ext.goldText),
          const SizedBox(width: OrnivaSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label,
                  style: OrnivaTypography.hallmark(color: ext.goldText)
                      .copyWith(fontSize: 8.6),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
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
