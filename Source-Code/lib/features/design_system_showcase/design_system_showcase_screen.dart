import 'package:material_ui/material_ui.dart';

import '../../core/design_system.dart';

/// Interactive gallery presenting every token, text style, icon, animation,
/// and reusable component in the **ORNIVA** luxury Indian jewellery system.
class DesignSystemShowcaseScreen extends StatefulWidget {
  const DesignSystemShowcaseScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  @override
  State<DesignSystemShowcaseScreen> createState() =>
      _DesignSystemShowcaseScreenState();
}

class _DesignSystemShowcaseScreenState
    extends State<DesignSystemShowcaseScreen> {
  int _selectedCategory = 0;
  int _currentNavIndex = 0;
  bool _wishlistedFirst = true;
  bool _wishlistedSecond = false;

  static const List<String> _categories = <String>[
    'All',
    'Bridal',
    'Polki',
    'Kundan',
    'Temple',
    'Solitaires',
  ];

  void _showFeedback(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;

    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: OrnivaSpacing.md),
          child: Center(
            child: OrnivaIconButton(
              size: 38,
              icon: OrnivaIcons.gem,
              iconColor: ext.goldText,
              onPressed: () =>
                  _showFeedback('ORNIVA • Fine Indian Jewellery Maison'),
              tooltip: 'ORNIVA Maison',
            ),
          ),
        ),
        title: const OrnivaBrandWordmark(fontSize: 21, showCrest: false),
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
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          OrnivaSpacing.xl,
          OrnivaSpacing.sm,
          OrnivaSpacing.xl,
          OrnivaSpacing.section,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Brand Hero Banner
            OrnivaFadeSlideIn(
              child: Center(
                child: Column(
                  children: <Widget>[
                    const OrnivaBrandWordmark(
                      fontSize: 34,
                      subtitle: 'Fine Indian Jewellery',
                    ),
                    const SizedBox(height: OrnivaSpacing.sm),
                    Text(
                      '“Crafted for generations, luminous in quiet gold.”',
                      textAlign: TextAlign.center,
                      style: OrnivaTypography.editorialQuote(
                        fontSize: 17,
                        color: ext.secondaryText,
                      ),
                    ),
                    const SizedBox(height: OrnivaSpacing.xs),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const OrnivaGoldPulse(size: 7),
                        const SizedBox(width: OrnivaSpacing.sm),
                        Text(
                          'DESIGN SYSTEM v1.0 • LIVE PREVIEW',
                          style: OrnivaTypography.overline(color: ext.mutedText)
                              .copyWith(fontSize: 9.5),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const OrnivaOrnamentalDivider(verticalPadding: OrnivaSpacing.xl),

            // Editorial Prestige Feature Card
            OrnivaFadeSlideIn(
              delay: const Duration(milliseconds: 90),
              child: OrnivaFeatureCard(
                overline: 'Signature Collection • 2026',
                title: 'The Royal Polki Edit',
                description:
                    'Hand-set uncut diamonds framed in champagne gold and heirloom ivory enamel.',
                ctaLabel: 'Explore Collection',
                onPressed: () =>
                    _showFeedback('Opening The Royal Polki Edit…'),
              ),
            ),
            const SizedBox(height: OrnivaSpacing.xxxl),

            // Palette Swatches
            const OrnivaSectionHeader(
              overline: '01 • Color Palette',
              title: 'Champagne, Ivory & Espresso',
            ),
            const SizedBox(height: OrnivaSpacing.lg),
            const _PaletteGrid(),
            const SizedBox(height: OrnivaSpacing.xxxl),

            // Typography Showcase
            const OrnivaSectionHeader(
              overline: '02 • Typography',
              title: 'Cormorant & Jakarta Sans',
            ),
            const SizedBox(height: OrnivaSpacing.lg),
            OrnivaCard(
              padding: OrnivaSpacing.cardPaddingLarge,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'DISPLAY • CORMORANT GARAMOND',
                    style: OrnivaTypography.overline(color: ext.goldText),
                  ),
                  const SizedBox(height: OrnivaSpacing.xs),
                  Text('Heirloom Grace', style: context.textTheme.displaySmall),
                  const SizedBox(height: OrnivaSpacing.md),
                  Text(
                    'Bridal Heritage Choker',
                    style: context.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: OrnivaSpacing.md),
                  const Divider(),
                  const SizedBox(height: OrnivaSpacing.md),
                  Text(
                    'UI & BODY • PLUS JAKARTA SANS',
                    style: OrnivaTypography.overline(color: ext.goldText),
                  ),
                  const SizedBox(height: OrnivaSpacing.xs),
                  Text(
                    'Handcrafted in 22K hallmarked gold by master karigars from Jaipur. Designed for luminous poise across daylight and candlelit celebrations.',
                    style: context.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: OrnivaSpacing.md),
                  Row(
                    children: <Widget>[
                      Text(
                        '₹2,84,500',
                        style: OrnivaTypography.priceTag(
                          fontSize: 24,
                          color: context.colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(width: OrnivaSpacing.md),
                      const OrnivaBadge(
                        label: 'BIS 916',
                        icon: OrnivaIcons.hallmark,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: OrnivaSpacing.xxxl),

            // Buttons & Interactive Actions
            const OrnivaSectionHeader(
              overline: '03 • Actions',
              title: 'Tactile Luxury Buttons',
            ),
            const SizedBox(height: OrnivaSpacing.lg),
            OrnivaCard(
              padding: OrnivaSpacing.cardPaddingLarge,
              child: Column(
                children: <Widget>[
                  OrnivaPrimaryButton(
                    label: 'Book Private Viewing',
                    icon: OrnivaIcons.appointment,
                    onPressed: () =>
                        _showFeedback('Primary button pressed'),
                  ),
                  const SizedBox(height: OrnivaSpacing.md),
                  OrnivaGoldButton(
                    label: 'Add to Jewellery Box',
                    icon: OrnivaIcons.bag,
                    onPressed: () => _showFeedback('Gold CTA pressed'),
                  ),
                  const SizedBox(height: OrnivaSpacing.md),
                  OrnivaSecondaryButton(
                    label: 'Request Custom Sizing',
                    icon: OrnivaIcons.sizing,
                    onPressed: () =>
                        _showFeedback('Secondary button pressed'),
                  ),
                  const SizedBox(height: OrnivaSpacing.lg),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      OrnivaTextButton(
                        label: 'View Hallmark Guide',
                        trailingIcon: OrnivaIcons.arrowRight,
                        onPressed: () =>
                            _showFeedback('Editorial link tapped'),
                      ),
                      Row(
                        children: <Widget>[
                          OrnivaIconButton(
                            icon: OrnivaIcons.wishlist,
                            onPressed: () => _showFeedback('Wishlist tapped'),
                            tooltip: 'Wishlist',
                          ),
                          const SizedBox(width: OrnivaSpacing.sm),
                          OrnivaIconButton(
                            icon: OrnivaIcons.share,
                            onPressed: () => _showFeedback('Share tapped'),
                            tooltip: 'Share',
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: OrnivaSpacing.xxxl),

            // Search, Filter Chips & Form Input
            const OrnivaSectionHeader(
              overline: '04 • Controls',
              title: 'Search, Filters & Inputs',
            ),
            const SizedBox(height: OrnivaSpacing.lg),
            OrnivaSearchBar(
              onFilterTap: () => _showFeedback('Filter sheet ready'),
            ),
            const SizedBox(height: OrnivaSpacing.md),
            OrnivaChipGroup(
              items: _categories,
              selectedIndex: _selectedCategory,
              onSelected: (index) => setState(() => _selectedCategory = index),
            ),
            const SizedBox(height: OrnivaSpacing.lg),
            const OrnivaTextField(
              label: 'Concierge Note',
              hintText: 'Preferred ring size or engraving message',
              prefixIcon: OrnivaIcons.heirloom,
            ),
            const SizedBox(height: OrnivaSpacing.xxxl),

            // Badges & Jewellery Cards
            OrnivaSectionHeader(
              overline: '05 • Showcase Cards',
              title: 'Signature Pieces',
              actionLabel: 'View All',
              onAction: () => _showFeedback('Showing full collection'),
            ),
            const SizedBox(height: OrnivaSpacing.md),
            const Wrap(
              spacing: OrnivaSpacing.sm,
              runSpacing: OrnivaSpacing.sm,
              children: <Widget>[
                OrnivaBadge(
                  label: '22K BIS Hallmark',
                  icon: OrnivaIcons.hallmark,
                ),
                OrnivaBadge(
                  label: 'Limited Heirloom',
                  tone: OrnivaBadgeTone.espresso,
                ),
                OrnivaBadge(
                  label: 'Insured',
                  icon: OrnivaIcons.certificate,
                  tone: OrnivaBadgeTone.emerald,
                ),
                OrnivaBadge(
                  label: 'Bridal',
                  tone: OrnivaBadgeTone.ruby,
                ),
                OrnivaBadge(
                  label: 'Handcrafted',
                  tone: OrnivaBadgeTone.neutral,
                ),
              ],
            ),
            const SizedBox(height: OrnivaSpacing.lg),
            Row(
              children: <Widget>[
                Expanded(
                  child: OrnivaJewelleryCard(
                    name: 'Maharani Haar',
                    category: 'Bridal Kundan',
                    price: '₹3,45,000',
                    weightLabel: '42.6 g',
                    hallmark: '22K BIS',
                    isWishlisted: _wishlistedFirst,
                    onWishlistTap: () => setState(
                      () => _wishlistedFirst = !_wishlistedFirst,
                    ),
                    onTap: () => _showFeedback('Opened Maharani Haar'),
                  ),
                ),
                const SizedBox(width: OrnivaSpacing.md),
                Expanded(
                  child: OrnivaJewelleryCard(
                    name: 'Noor Jhumkas',
                    category: 'Champagne Polki',
                    price: '₹1,18,500',
                    weightLabel: '18.2 g',
                    hallmark: '18K GOLD',
                    isWishlisted: _wishlistedSecond,
                    onWishlistTap: () => setState(
                      () => _wishlistedSecond = !_wishlistedSecond,
                    ),
                    onTap: () => _showFeedback('Opened Noor Jhumkas'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: OrnivaSpacing.xxxl),

            // Service / Trust Info Tiles + Loading Shimmer
            const OrnivaSectionHeader(
              overline: '06 • Maison Assurances',
              title: 'Icons, Tiles & Shimmer',
            ),
            const SizedBox(height: OrnivaSpacing.lg),
            OrnivaInfoTile(
              icon: OrnivaIcons.certificate,
              title: 'Certified BIS 916 Purity',
              subtitle: 'Every creation carries an authentic hallmark & HUID.',
              onTap: () => _showFeedback('Purity certificate info'),
            ),
            const SizedBox(height: OrnivaSpacing.md),
            OrnivaInfoTile(
              icon: OrnivaIcons.insuredDelivery,
              title: 'Complimentary Insured Vault Delivery',
              subtitle: 'Tamper-evident royal packaging across India.',
              onTap: () => _showFeedback('Delivery policy info'),
            ),
            const SizedBox(height: OrnivaSpacing.md),
            OrnivaInfoTile(
              icon: OrnivaIcons.concierge,
              title: 'Private Bridal Stylist',
              subtitle: 'Book a calm one-on-one salon consultation.',
              onTap: () => _showFeedback('Concierge appointment ready'),
            ),
            const SizedBox(height: OrnivaSpacing.lg),
            const OrnivaCard(
              child: Row(
                children: <Widget>[
                  OrnivaShimmer(
                    width: 52,
                    height: 52,
                    borderRadius: BorderRadius.all(Radius.circular(14)),
                  ),
                  SizedBox(width: OrnivaSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        OrnivaShimmer(width: 150, height: 12),
                        SizedBox(height: OrnivaSpacing.sm),
                        OrnivaShimmer(height: 10),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: ext.hairlineBorder,
              width: OrnivaBorder.hairline,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _currentNavIndex,
          onDestinationSelected: (index) =>
              setState(() => _currentNavIndex = index),
          destinations: const <NavigationDestination>[
            NavigationDestination(
              icon: Icon(OrnivaIcons.home),
              selectedIcon: Icon(OrnivaIcons.homeFilled),
              label: 'HOME',
            ),
            NavigationDestination(
              icon: Icon(OrnivaIcons.explore),
              selectedIcon: Icon(OrnivaIcons.exploreFilled),
              label: 'EDIT',
            ),
            NavigationDestination(
              icon: Icon(OrnivaIcons.wishlist),
              selectedIcon: Icon(OrnivaIcons.wishlistFilled),
              label: 'SAVED',
            ),
            NavigationDestination(
              icon: Icon(OrnivaIcons.bag),
              selectedIcon: Icon(OrnivaIcons.bagFilled),
              label: 'BOX',
            ),
          ],
        ),
      ),
    );
  }
}

class _PaletteGrid extends StatelessWidget {
  const _PaletteGrid();

  static const List<({String name, String hex, Color color})> _swatches =
      <({String name, String hex, Color color})>[
    (name: 'Champagne Gold', hex: '#C9A96E', color: OrnivaColors.champagneGold),
    (name: 'Antique Gold', hex: '#8C682F', color: OrnivaColors.antiqueGold),
    (name: 'Ivory', hex: '#FCF9F2', color: OrnivaColors.ivory),
    (name: 'Cream', hex: '#F5EFE2', color: OrnivaColors.cream),
    (name: 'Warm Beige', hex: '#E9DFCD', color: OrnivaColors.warmBeige),
    (name: 'Espresso Brown', hex: '#2C1E16', color: OrnivaColors.espresso),
  ];

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _swatches.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: OrnivaSpacing.md,
        crossAxisSpacing: OrnivaSpacing.md,
        childAspectRatio: 0.94,
      ),
      itemBuilder: (context, index) {
        final swatch = _swatches[index];
        return OrnivaCard(
          padding: const EdgeInsets.all(OrnivaSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: swatch.color,
                    borderRadius: BorderRadius.circular(OrnivaRadius.sm),
                    border: Border.all(
                      color: context.ornivaColors.hairlineBorder
                          .withValues(alpha: 0.7),
                      width: OrnivaBorder.hairline,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: OrnivaSpacing.xs + 2),
              Text(
                swatch.name,
                style: context.textTheme.labelSmall?.copyWith(
                  color: context.colorScheme.onSurface,
                  letterSpacing: 0.2,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                swatch.hex,
                style: context.textTheme.bodySmall?.copyWith(fontSize: 10.5),
              ),
            ],
          ),
        );
      },
    );
  }
}
