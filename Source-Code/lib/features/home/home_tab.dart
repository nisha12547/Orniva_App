import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/design_system.dart';
import '../../models/jewellery_item.dart';

/// Complete luxury editorial **ORNIVA** Home screen.
///
/// Sections (all interactive, smooth scrolling, responsive):
/// 1. ORNIVA branding header + theme switch & concierge button
/// 2. Personalized time-of-day welcome message (tap to edit name locally)
/// 3. Interactive search bar (routes straight into Explore with query)
/// 4. Featured Jewellery editorial carousel with wishlist & detail sheet
/// 5. Popular Categories circular/arched photo strip
/// 6. Trending Collections horizontal luxury banners
/// 7. Daily Jewellery Fact card with cycling animation
/// 8. Recently Viewed live strip (updates whenever a piece is opened)
/// 9. Recommended Designs curated grid
class HomeTab extends StatefulWidget {
  const HomeTab({
    super.key,
    required this.patronName,
    required this.onUpdatePatronName,
    required this.savedIds,
    required this.recentlyViewedIds,
    required this.onToggleSave,
    required this.onOpenItem,
    required this.onOpenHistory,
    required this.onClearRecentlyViewed,
    required this.onSearchSubmit,
    required this.onSelectCategory,
    required this.onOpenCategory,
    required this.onOpenExplore,
    required this.onOpenStudio,
    required this.onOpenRegional,
    required this.onOpenComparison,
    this.savedFactIds = const <String>{},
    this.onToggleSaveFact,
    this.onOpenFacts,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  final String patronName;
  final ValueChanged<String> onUpdatePatronName;
  final Set<String> savedIds;
  final List<String> recentlyViewedIds;
  final ValueChanged<String> onToggleSave;
  final ValueChanged<JewelleryItem> onOpenItem;
  final VoidCallback onOpenHistory;
  final VoidCallback onClearRecentlyViewed;
  final ValueChanged<String> onSearchSubmit;
  final ValueChanged<String> onSelectCategory;
  final ValueChanged<JewelleryCategory> onOpenCategory;
  final VoidCallback onOpenExplore;
  final VoidCallback onOpenStudio;
  final VoidCallback onOpenRegional;
  final VoidCallback onOpenComparison;
  final Set<String> savedFactIds;
  final ValueChanged<String>? onToggleSaveFact;
  final VoidCallback? onOpenFacts;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final PageController _featuredController = PageController(
    viewportFraction: 0.90,
  );
  int _featuredIndex = 0;
  int _factIndex = 0;
  bool _factSaved = false;

  String get _greetingPrefix {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  void _nextFact() {
    setState(() {
      _factIndex = (_factIndex + 1) % OrnivaCatalogue.dailyFacts.length;
    });
  }

  Future<void> _shareFact(BuildContext btnCtx, JewelleryFact fact) async {
    final box = btnCtx.findRenderObject() as RenderBox?;
    final origin =
        box != null ? box.localToGlobal(Offset.zero) & box.size : null;
    try {
      await SharePlus.instance.share(
        ShareParams(
          subject: 'ORNIVA Jewellery Fact — ${fact.title}',
          text:
              '${fact.title}\n\n${fact.body}\n\nOrigin: ${fact.origin}\nSource: ${fact.sourceNote}\n\nShared from ORNIVA.',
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

  Future<void> _openNameEditor() async {
    final updated = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _NameEditorSheet(
        initialName: widget.patronName == 'Guest' ? '' : widget.patronName,
      ),
    );
    if (updated != null && mounted) {
      widget.onUpdatePatronName(updated.isEmpty ? 'Guest' : updated);
    }
  }

  void _showConciergeSheet() {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        final ext = sheetContext.ornivaColors;
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            OrnivaSpacing.xl,
            OrnivaSpacing.sm,
            OrnivaSpacing.xl,
            OrnivaSpacing.xxl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'ORNIVA CONCIERGE',
                style: OrnivaTypography.overline(color: ext.goldText),
              ),
              const SizedBox(height: OrnivaSpacing.xs),
              Text(
                'Your Private Salon',
                style: sheetContext.textTheme.headlineMedium,
              ),
              const SizedBox(height: OrnivaSpacing.md),
              OrnivaInfoTile(
                icon: OrnivaIcons.sparkle,
                title: 'Bespoke Design Studio',
                subtitle: 'Customize gold tone, silhouette & gemstones.',
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  widget.onOpenStudio();
                },
              ),
              const SizedBox(height: OrnivaSpacing.sm),
              OrnivaInfoTile(
                icon: OrnivaIcons.certificate,
                title: 'BIS 916 Assurance',
                subtitle: 'Authentic hallmark verification on every piece.',
                onTap: () => Navigator.of(sheetContext).pop(),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _featuredController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final featuredItems =
        OrnivaCatalogue.items.where((i) => i.isFeatured).toList();
    final recommendedItems =
        OrnivaCatalogue.items.where((i) => i.isRecommended).toList();
    final recentlyViewedItems = widget.recentlyViewedIds
        .map(OrnivaCatalogue.findById)
        .whereType<JewelleryItem>()
        .toList();
    final currentFact = OrnivaCatalogue.dailyFacts[_factIndex];

    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: OrnivaSpacing.md),
          child: Center(
            child: OrnivaIconButton(
              size: 38,
              icon: OrnivaIcons.concierge,
              iconColor: ext.goldText,
              onPressed: _showConciergeSheet,
              tooltip: 'ORNIVA Concierge',
            ),
          ),
        ),
        title: const OrnivaBrandWordmark(fontSize: 22, showCrest: false),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: OrnivaSpacing.md),
            child: Center(
              child: OrnivaIconButton(
                size: 38,
                icon: context.isDarkMode
                    ? OrnivaIcons.lightMode
                    : OrnivaIcons.darkMode,
                iconColor: ext.goldText,
                onPressed: widget.onToggleTheme,
                tooltip: context.isDarkMode
                    ? 'Switch to Ivory Light'
                    : 'Switch to Velvet Dark',
              ),
            ),
          ),
        ],
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: <Widget>[
          // 1. Personalized Welcome Message & Search Bar
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              OrnivaSpacing.xl,
              OrnivaSpacing.sm,
              OrnivaSpacing.xl,
              0,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  OrnivaScaleTap(
                    onTap: _openNameEditor,
                    pressedScale: 0.985,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                '${_greetingPrefix.toUpperCase()} • MAISON ORNIVA',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: OrnivaTypography.overline(
                                  color: ext.goldText,
                                ),
                              ),
                              const SizedBox(height: OrnivaSpacing.xs),
                              Text(
                                'Welcome, ${widget.patronName}',
                                style: context.textTheme.displaySmall?.copyWith(
                                  fontSize: 30,
                                  height: 1.12,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: OrnivaSpacing.sm),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: ext.goldTint,
                            borderRadius: OrnivaRadius.chip,
                            border: Border.all(
                              color: ext.goldAccent.withValues(alpha: 0.4),
                              width: OrnivaBorder.hairline,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              const OrnivaGoldPulse(size: 6),
                              const SizedBox(width: 6),
                              Text(
                                'EDIT',
                                style: OrnivaTypography.hallmark(
                                  color: ext.goldText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: OrnivaSpacing.lg),
                  _HomeSearchBar(
                    onTap: () => widget.onSearchSubmit(''),
                    onFilterTap: () => widget.onSearchSubmit(''),
                  ),
                  const SizedBox(height: OrnivaSpacing.xxl),
                  OrnivaSectionHeader(
                    overline: 'Editorial Spotlight',
                    title: 'Featured Jewellery',
                    actionLabel: 'Explore',
                    onAction: widget.onOpenExplore,
                  ),
                  const SizedBox(height: OrnivaSpacing.md),
                ],
              ),
            ),
          ),

          // 2. Featured Jewellery Carousel
          SliverToBoxAdapter(
            child: Column(
              children: <Widget>[
                SizedBox(
                  height: 312,
                  child: PageView.builder(
                    controller: _featuredController,
                    physics: const BouncingScrollPhysics(),
                    itemCount: featuredItems.length,
                    onPageChanged: (index) =>
                        setState(() => _featuredIndex = index),
                    itemBuilder: (context, index) {
                      final item = featuredItems[index];
                      final isSaved = widget.savedIds.contains(item.id);
                      return Padding(
                        padding: const EdgeInsets.only(right: OrnivaSpacing.md),
                        child: _FeaturedPieceCard(
                          item: item,
                          isSaved: isSaved,
                          onWishlistTap: () => widget.onToggleSave(item.id),
                          onTap: () => widget.onOpenItem(item),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: OrnivaSpacing.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List<Widget>.generate(featuredItems.length, (i) {
                    final active = i == _featuredIndex;
                    return AnimatedContainer(
                      duration: OrnivaMotion.standard,
                      curve: OrnivaMotion.silkOut,
                      margin: const EdgeInsets.symmetric(horizontal: 3.5),
                      width: active ? 24 : 7,
                      height: 5,
                      decoration: BoxDecoration(
                        color: active ? ext.goldAccent : ext.hairlineBorder,
                        borderRadius: OrnivaRadius.chip,
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),

          // 3. Popular Categories
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              OrnivaSpacing.xl,
              OrnivaSpacing.xxxl,
              OrnivaSpacing.xl,
              OrnivaSpacing.md,
            ),
            sliver: SliverToBoxAdapter(
              child: OrnivaSectionHeader(
                overline: 'Shop By Silhouette',
                title: 'Popular Categories',
                actionLabel: 'All',
                onAction: () => widget.onSelectCategory('All'),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 120,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: OrnivaSpacing.xl,
                ),
                itemCount: OrnivaCatalogue.categories.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: OrnivaSpacing.md + 2),
                itemBuilder: (context, index) {
                  final cat = OrnivaCatalogue.categories[index];
                  return OrnivaScaleTap(
                    onTap: () => widget.onOpenCategory(cat),
                    pressedScale: 0.94,
                    child: SizedBox(
                      width: 80,
                      child: Column(
                        children: <Widget>[
                          Container(
                            width: 70,
                            height: 70,
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: ext.goldAccent.withValues(alpha: 0.55),
                                width: OrnivaBorder.thin,
                              ),
                              boxShadow: OrnivaShadows.subtle(context),
                            ),
                            child: ClipOval(
                              child: OrnivaJewelleryImage(
                                assetPath: cat.imageAsset,
                                fallbackIconSize: 28,
                                semanticLabel: cat.name,
                              ),
                            ),
                          ),
                          const SizedBox(height: OrnivaSpacing.sm),
                          Text(
                            cat.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: context.textTheme.labelSmall?.copyWith(
                              color: context.colorScheme.onSurface,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // 4. Trending Collections
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              OrnivaSpacing.xl,
              OrnivaSpacing.xxxl,
              OrnivaSpacing.xl,
              OrnivaSpacing.md,
            ),
            sliver: const SliverToBoxAdapter(
              child: OrnivaSectionHeader(
                overline: 'This Season',
                title: 'Trending Collections',
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 204,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: OrnivaSpacing.xl,
                ),
                itemCount: OrnivaCatalogue.trendingCollections.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: OrnivaSpacing.md),
                itemBuilder: (context, index) {
                  final collection = OrnivaCatalogue.trendingCollections[index];
                  return _TrendingCollectionCard(
                    collection: collection,
                    onTap: () {
                      final cat = OrnivaCatalogue.findCategoryByName(
                        collection.categoryName,
                      );
                      if (cat != null) {
                        widget.onOpenCategory(cat);
                      } else {
                        widget.onSelectCategory(collection.categoryName);
                      }
                    },
                  );
                },
              ),
            ),
          ),

          // 5. Regional Jewellery Explorer Invitation Card
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              OrnivaSpacing.xl,
              OrnivaSpacing.xxxl,
              OrnivaSpacing.xl,
              0,
            ),
            sliver: SliverToBoxAdapter(
              child: OrnivaCard(
                onTap: widget.onOpenRegional,
                gradient: ext.heroGradient,
                elevated: true,
                borderColor: ext.goldAccent.withValues(alpha: 0.45),
                borderRadius: OrnivaRadius.cardLarge,
                padding: OrnivaSpacing.cardPaddingLarge,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.public_outlined,
                          size: 18,
                          color: ext.goldText,
                        ),
                        const SizedBox(width: OrnivaSpacing.sm),
                        Expanded(
                          child: Text(
                            'REGIONAL JEWELLERY ATLAS',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: OrnivaTypography.overline(
                              color: ext.goldText,
                            ).copyWith(fontSize: 9.8),
                          ),
                        ),
                        Icon(
                          OrnivaIcons.arrowRight,
                          size: 18,
                          color: ext.goldText,
                        ),
                      ],
                    ),
                    const SizedBox(height: OrnivaSpacing.xs + 2),
                    Text(
                      'Explore Across Indian States',
                      style: context.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Journey through Tamil Nadu temple gold, Rajasthani Kundan, Kerala 916 bangles, Maharashtrian naths & more.',
                      style: context.textTheme.bodySmall?.copyWith(height: 1.48),
                    ),
                    const SizedBox(height: OrnivaSpacing.md),
                    const Wrap(
                      spacing: OrnivaSpacing.xs + 2,
                      runSpacing: OrnivaSpacing.xs + 2,
                      children: <Widget>[
                        OrnivaBadge(label: 'Tamil Nadu'),
                        OrnivaBadge(label: 'Rajasthan'),
                        OrnivaBadge(label: 'Kerala'),
                        OrnivaBadge(label: 'Karnataka'),
                        OrnivaBadge(label: 'Maharashtra'),
                        OrnivaBadge(label: 'West Bengal'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 6. Daily Jewellery Fact
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              OrnivaSpacing.xl,
              OrnivaSpacing.xxxl,
              OrnivaSpacing.xl,
              0,
            ),
            sliver: SliverToBoxAdapter(
              child: _DailyFactCard(
                fact: currentFact,
                factNumber: _factIndex + 1,
                totalFacts: OrnivaCatalogue.dailyFacts.length,
                isSaved: widget.onToggleSaveFact != null
                    ? widget.savedFactIds.contains(currentFact.stableId)
                    : _factSaved,
                onToggleSave: () {
                  final wasSaved = widget.onToggleSaveFact != null
                      ? widget.savedFactIds.contains(currentFact.stableId)
                      : _factSaved;
                  if (widget.onToggleSaveFact != null) {
                    widget.onToggleSaveFact!(currentFact.stableId);
                  } else {
                    setState(() => _factSaved = !_factSaved);
                  }
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text(
                          !wasSaved
                              ? 'Saved heritage note: ${currentFact.title}'
                              : 'Removed heritage note',
                        ),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                },
                onShare: (btnCtx) => _shareFact(btnCtx, currentFact),
                onViewAll: widget.onOpenFacts,
                onNext: _nextFact,
              ),
            ),
          ),

          // 6. Recently Viewed Items
          if (recentlyViewedItems.isNotEmpty) ...<Widget>[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                OrnivaSpacing.xl,
                OrnivaSpacing.xxxl,
                OrnivaSpacing.xl,
                OrnivaSpacing.md,
              ),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    OrnivaSectionHeader(
                      overline: 'Your Trail',
                      title: 'Recently Viewed',
                      actionLabel: 'View All',
                      onAction: widget.onOpenHistory,
                    ),
                    const SizedBox(height: OrnivaSpacing.xs),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            '${recentlyViewedItems.length} ${recentlyViewedItems.length == 1 ? 'item' : 'items'} • Saved locally',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.bodySmall,
                          ),
                        ),
                        const SizedBox(width: OrnivaSpacing.sm),
                        OrnivaTextButton(
                          label: 'Clear History',
                          onPressed: widget.onClearRecentlyViewed,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 112,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: OrnivaSpacing.xl,
                  ),
                  itemCount: recentlyViewedItems.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: OrnivaSpacing.md),
                  itemBuilder: (context, index) {
                    final item = recentlyViewedItems[index];
                    return _RecentlyViewedCard(
                      item: item,
                      onTap: () => widget.onOpenItem(item),
                    );
                  },
                ),
              ),
            ),
          ],

          // 7. Recommended Designs
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              OrnivaSpacing.xl,
              OrnivaSpacing.xxxl,
              OrnivaSpacing.xl,
              OrnivaSpacing.md,
            ),
            sliver: SliverToBoxAdapter(
              child: OrnivaSectionHeader(
                overline: 'Tailored Picks',
                title: 'Recommended Designs',
                actionLabel: 'View All',
                onAction: widget.onOpenExplore,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              OrnivaSpacing.xl,
              0,
              OrnivaSpacing.xl,
              OrnivaSpacing.xxxl,
            ),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 260,
                mainAxisSpacing: OrnivaSpacing.md,
                crossAxisSpacing: OrnivaSpacing.md,
                childAspectRatio: 0.67,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final item = recommendedItems[index];
                  return OrnivaJewelleryCard(
                    name: item.name,
                    category: item.recommendationTag ?? item.category,
                    price: item.priceLabel,
                    weightLabel: item.weightLabel,
                    hallmark: item.hallmark,
                    isWishlisted: widget.savedIds.contains(item.id),
                    onWishlistTap: () => widget.onToggleSave(item.id),
                    onTap: () => widget.onOpenItem(item),
                    artwork: OrnivaJewelleryImage(
                      assetPath: item.imageAsset,
                      borderRadius: OrnivaRadius.card,
                      width: double.infinity,
                      height: double.infinity,
                      fallbackIconSize: 38,
                      semanticLabel: item.name,
                    ),
                  );
                },
                childCount: recommendedItems.length,
              ),
            ),
          ),

          // 8. Bespoke Studio & Comparison Invitation Banners
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              OrnivaSpacing.xl,
              0,
              OrnivaSpacing.xl,
              OrnivaSpacing.section,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                children: <Widget>[
                  OrnivaFeatureCard(
                    overline: 'Bespoke Atelier',
                    title: 'Create Your Own Heirloom',
                    description:
                        'Compose silhouette, champagne gold tone, and heritage gemstones in the Design Studio.',
                    ctaLabel: 'Open Studio',
                    onPressed: widget.onOpenStudio,
                  ),
                  const SizedBox(height: OrnivaSpacing.md),
                  OrnivaInfoTile(
                    icon: Icons.compare_arrows_rounded,
                    title: 'Compare Two Ornaments',
                    subtitle:
                        'Place any two pieces side by side across origin, material & craft.',
                    onTap: widget.onOpenComparison,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeSearchBar extends StatelessWidget {
  const _HomeSearchBar({
    required this.onTap,
    required this.onFilterTap,
  });

  final VoidCallback onTap;
  final VoidCallback onFilterTap;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    return OrnivaScaleTap(
      onTap: onTap,
      pressedScale: 0.985,
      child: Container(
        decoration: BoxDecoration(
          color: ext.cardSurface,
          borderRadius: OrnivaRadius.button,
          border: Border.all(
            color: ext.hairlineBorder,
            width: OrnivaBorder.hairline,
          ),
          boxShadow: OrnivaShadows.subtle(context),
        ),
        child: Row(
          children: <Widget>[
            const SizedBox(width: OrnivaSpacing.lg),
            Icon(OrnivaIcons.search, size: 20, color: ext.goldText),
            const SizedBox(width: OrnivaSpacing.sm + 2),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 15),
                child: Text(
                  'Search name, material, region…',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: ext.mutedText,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: OrnivaSpacing.sm),
              child: OrnivaScaleTap(
                onTap: onFilterTap,
                pressedScale: 0.92,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ext.goldTint,
                  ),
                  child: Icon(
                    OrnivaIcons.filter,
                    size: 18,
                    color: ext.goldText,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeaturedPieceCard extends StatelessWidget {
  const _FeaturedPieceCard({
    required this.item,
    required this.isSaved,
    required this.onWishlistTap,
    required this.onTap,
  });

  final JewelleryItem item;
  final bool isSaved;
  final VoidCallback onWishlistTap;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    return OrnivaScaleTap(
      onTap: onTap,
      pressedScale: 0.98,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: OrnivaRadius.cardLarge,
          border: Border.all(
            color: ext.goldAccent.withValues(alpha: 0.42),
            width: OrnivaBorder.hairline,
          ),
          boxShadow: OrnivaShadows.elevated(context),
        ),
        child: ClipRRect(
          borderRadius: OrnivaRadius.cardLarge,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              OrnivaJewelleryImage(
                assetPath: item.imageAsset,
                fallbackIconSize: 48,
                semanticLabel: item.name,
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[
                      OrnivaColors.espresso.withValues(alpha: 0.08),
                      OrnivaColors.espresso.withValues(alpha: 0.14),
                      OrnivaColors.espresso.withValues(alpha: 0.80),
                    ],
                    stops: const <double>[0.0, 0.45, 1.0],
                  ),
                ),
              ),
              Positioned(
                top: OrnivaSpacing.md,
                left: OrnivaSpacing.md,
                child: OrnivaBadge(
                  label: '${item.hallmark} • FEATURED',
                  icon: OrnivaIcons.hallmark,
                ),
              ),
              Positioned(
                top: OrnivaSpacing.md,
                right: OrnivaSpacing.md,
                child: OrnivaIconButton(
                  size: 36,
                  icon: isSaved
                      ? OrnivaIcons.wishlistFilled
                      : OrnivaIcons.wishlist,
                  iconColor: isSaved
                      ? OrnivaColors.rubyError
                      : OrnivaColors.espresso,
                  backgroundColor:
                      OrnivaColors.pureIvory.withValues(alpha: 0.90),
                  tooltip: isSaved ? 'Remove from saved' : 'Save piece',
                  onPressed: onWishlistTap,
                ),
              ),
              Positioned(
                left: OrnivaSpacing.lg,
                right: OrnivaSpacing.lg,
                bottom: OrnivaSpacing.lg,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '${item.origin.toUpperCase()} • ${item.craftTechnique.toUpperCase()}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: OrnivaTypography.hallmark(
                        color: OrnivaColors.champagneLight,
                      ).copyWith(fontSize: 9.5, letterSpacing: 1.4),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.displaySmall?.copyWith(
                        fontSize: 28,
                        color: OrnivaColors.pureIvory,
                        height: 1.08,
                      ),
                    ),
                    const SizedBox(height: OrnivaSpacing.sm),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Row(
                            children: <Widget>[
                              Flexible(
                                child: Text(
                                  item.priceLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: OrnivaTypography.priceTag(
                                    fontSize: 20,
                                    color: OrnivaColors.champagneLight,
                                  ),
                                ),
                              ),
                              const SizedBox(width: OrnivaSpacing.xs + 2),
                              Text(
                                '• ${item.weightLabel}',
                                maxLines: 1,
                                style: context.textTheme.bodySmall?.copyWith(
                                  color: OrnivaColors.darkCreamMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: OrnivaSpacing.sm),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            gradient: OrnivaColors.champagneGradient,
                            borderRadius: OrnivaRadius.chip,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                'VIEW',
                                style: OrnivaTypography.hallmark(
                                  color: OrnivaColors.espresso,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                OrnivaIcons.arrowRight,
                                size: 12,
                                color: OrnivaColors.espresso,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrendingCollectionCard extends StatelessWidget {
  const _TrendingCollectionCard({
    required this.collection,
    required this.onTap,
  });

  final JewelleryCollection collection;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OrnivaScaleTap(
      onTap: onTap,
      pressedScale: 0.97,
      child: SizedBox(
        width: 248,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: OrnivaRadius.cardLarge,
            boxShadow: OrnivaShadows.soft(context),
          ),
          child: ClipRRect(
            borderRadius: OrnivaRadius.cardLarge,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                OrnivaJewelleryImage(
                  assetPath: collection.imageAsset,
                  fallbackIconSize: 40,
                  semanticLabel: collection.title,
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                        OrnivaColors.espresso.withValues(alpha: 0.05),
                        OrnivaColors.espresso.withValues(alpha: 0.78),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: OrnivaSpacing.md,
                  left: OrnivaSpacing.md,
                  child: OrnivaBadge(label: collection.badge),
                ),
                Positioned(
                  left: OrnivaSpacing.lg,
                  right: OrnivaSpacing.lg,
                  bottom: OrnivaSpacing.lg,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        collection.title,
                        style: context.textTheme.headlineSmall?.copyWith(
                          color: OrnivaColors.pureIvory,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        collection.subtitle,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: OrnivaColors.darkCreamMuted,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${collection.pieceCount} DESIGNS  →',
                        style: OrnivaTypography.hallmark(
                          color: OrnivaColors.champagneLight,
                        ),
                      ),
                    ],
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

class _DailyFactCard extends StatelessWidget {
  const _DailyFactCard({
    required this.fact,
    required this.factNumber,
    required this.totalFacts,
    required this.isSaved,
    required this.onToggleSave,
    required this.onShare,
    this.onViewAll,
    required this.onNext,
  });

  final JewelleryFact fact;
  final int factNumber;
  final int totalFacts;
  final bool isSaved;
  final VoidCallback onToggleSave;
  final ValueChanged<BuildContext> onShare;
  final VoidCallback? onViewAll;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    return OrnivaCard(
      onTap: onViewAll,
      elevated: true,
      gradient: ext.heroGradient,
      borderColor: ext.goldAccent.withValues(alpha: 0.48),
      borderRadius: OrnivaRadius.cardLarge,
      padding: OrnivaSpacing.cardPaddingLarge,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(OrnivaIcons.heirloom, size: 18, color: ext.goldText),
              const SizedBox(width: OrnivaSpacing.sm),
              Expanded(
                child: Text(
                  'DAILY JEWELLERY FACT  •  $factNumber/$totalFacts',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: OrnivaTypography.overline(color: ext.goldText)
                      .copyWith(fontSize: 9.8),
                ),
              ),
              Builder(
                builder: (btnCtx) => OrnivaIconButton(
                  size: 32,
                  icon: Icons.share_outlined,
                  iconColor: ext.goldText,
                  onPressed: () => onShare(btnCtx),
                  tooltip: 'Share fact',
                ),
              ),
              const SizedBox(width: 6),
              OrnivaIconButton(
                size: 32,
                icon: isSaved
                    ? OrnivaIcons.wishlistFilled
                    : OrnivaIcons.wishlist,
                iconColor: isSaved ? OrnivaColors.rubyError : ext.goldText,
                onPressed: onToggleSave,
                tooltip: isSaved ? 'Remove note' : 'Save fact',
              ),
            ],
          ),
          const OrnivaOrnamentalDivider(
            verticalPadding: OrnivaSpacing.md,
            motifSize: 4.5,
          ),
          AnimatedSwitcher(
            duration: OrnivaMotion.standard,
            switchInCurve: OrnivaMotion.silkOut,
            child: Column(
              key: ValueKey<String>(fact.title),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (fact.imageAsset != null && fact.imageAsset!.isNotEmpty) ...<Widget>[
                  ClipRRect(
                    borderRadius: OrnivaRadius.card,
                    child: SizedBox(
                      height: 112,
                      width: double.infinity,
                      child: OrnivaJewelleryImage(
                        assetPath: fact.imageAsset,
                        fit: BoxFit.cover,
                        semanticLabel: fact.title,
                      ),
                    ),
                  ),
                  const SizedBox(height: OrnivaSpacing.md),
                ],
                Text(
                  fact.title,
                  style: context.textTheme.headlineSmall,
                ),
                const SizedBox(height: OrnivaSpacing.xs + 2),
                Text(
                  fact.body,
                  style: context.textTheme.bodyMedium?.copyWith(height: 1.55),
                ),
                const SizedBox(height: OrnivaSpacing.md),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        fact.origin.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: OrnivaTypography.hallmark(color: ext.mutedText),
                      ),
                    ),
                    if (onViewAll != null) ...<Widget>[
                      OrnivaTextButton(
                        label: 'All Facts',
                        onPressed: onViewAll,
                      ),
                      const SizedBox(width: 4),
                    ],
                    OrnivaTextButton(
                      label: 'Next Fact',
                      trailingIcon: OrnivaIcons.arrowRight,
                      onPressed: onNext,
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

class _RecentlyViewedCard extends StatelessWidget {
  const _RecentlyViewedCard({
    required this.item,
    required this.onTap,
  });

  final JewelleryItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    return OrnivaCard(
      onTap: onTap,
      padding: const EdgeInsets.all(OrnivaSpacing.sm + 2),
      child: SizedBox(
        width: 218,
        child: Row(
          children: <Widget>[
            OrnivaJewelleryImage(
              assetPath: item.imageAsset,
              width: 78,
              height: 78,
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
                    style: OrnivaTypography.hallmark(color: ext.goldText)
                        .copyWith(fontSize: 9),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    item.name,
                    style: context.textTheme.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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

class _NameEditorSheet extends StatefulWidget {
  const _NameEditorSheet({required this.initialName});

  final String initialName;

  @override
  State<_NameEditorSheet> createState() => _NameEditorSheetState();
}

class _NameEditorSheetState extends State<_NameEditorSheet> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialName,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        OrnivaSpacing.xl,
        OrnivaSpacing.sm,
        OrnivaSpacing.xl,
        MediaQuery.viewInsetsOf(context).bottom + OrnivaSpacing.xxl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'PERSONALIZE GREETING',
            style: OrnivaTypography.overline(
              color: context.ornivaColors.goldText,
            ),
          ),
          const SizedBox(height: OrnivaSpacing.xs),
          Text(
            'How may we address you?',
            style: context.textTheme.headlineSmall,
          ),
          const SizedBox(height: OrnivaSpacing.lg),
          OrnivaTextField(
            controller: _controller,
            label: 'Display Name',
            hintText: 'e.g. Ananya',
            prefixIcon: OrnivaIcons.profile,
          ),
          const SizedBox(height: OrnivaSpacing.lg),
          OrnivaGoldButton(
            label: 'Save Greeting',
            onPressed: () =>
                Navigator.of(context).pop(_controller.text.trim()),
          ),
        ],
      ),
    );
  }
}
