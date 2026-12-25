import 'package:material_ui/material_ui.dart';

import '../../core/design_system.dart';
import '../../models/jewellery_item.dart';
import '../../models/regional_heritage.dart';
import '../splash/splash_screen.dart';
import 'state_jewellery_screen.dart';

/// Interactive state-by-state **Regional Indian Jewellery Explorer**.
///
/// Covers Tamil Nadu, Kerala, Karnataka, Rajasthan, Gujarat, Maharashtra,
/// West Bengal, Jammu & Kashmir, Uttar Pradesh & Delhi, and Telangana & Deccan
/// with zone filters, an animated state spotlight card, and clickable state
/// heritage collections.
class RegionalExplorerScreen extends StatefulWidget {
  const RegionalExplorerScreen({
    super.key,
    required this.savedIds,
    required this.onToggleSave,
    required this.onOpenItem,
  });

  final Set<String> savedIds;
  final ValueChanged<String> onToggleSave;
  final void Function(JewelleryItem item, {String? heroTag}) onOpenItem;

  @override
  State<RegionalExplorerScreen> createState() => _RegionalExplorerScreenState();
}

class _RegionalExplorerScreenState extends State<RegionalExplorerScreen> {
  int _selectedZoneIndex = 0;
  String _spotlightStateId = OrnivaRegionalHeritage.states.first.id;

  List<IndianStateHeritage> get _filteredStates {
    final zone = OrnivaRegionalHeritage.zones[_selectedZoneIndex];
    if (zone == 'All') return OrnivaRegionalHeritage.states;
    return OrnivaRegionalHeritage.states.where((s) => s.zone == zone).toList();
  }

  void _openState(IndianStateHeritage state) {
    Navigator.of(context).push(
      ornivaSilkRoute<void>(
        StateJewelleryScreen(
          heritage: state,
          savedIds: widget.savedIds,
          onToggleSave: widget.onToggleSave,
          onOpenItem: widget.onOpenItem,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final visibleStates = _filteredStates;
    final spotlight = visibleStates.firstWhere(
      (s) => s.id == _spotlightStateId,
      orElse: () => visibleStates.first,
    );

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
        title: const Text('REGIONAL ATLAS'),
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
                    'ACROSS INDIA • ${OrnivaRegionalHeritage.states.length} STATES',
                    style: OrnivaTypography.overline(color: ext.goldText),
                  ),
                  const SizedBox(height: OrnivaSpacing.xs),
                  Text(
                    'Regional Jewellery Explorer',
                    style: context.textTheme.headlineLarge,
                  ),
                  const SizedBox(height: OrnivaSpacing.xs),
                  Text(
                    'Tap a region or state to discover centuries of local goldsmith traditions and genuine heirloom ornaments.',
                    style: context.textTheme.bodyMedium?.copyWith(height: 1.5),
                  ),
                  const SizedBox(height: OrnivaSpacing.lg),

                  // Zone filter pills
                  OrnivaChipGroup(
                    items: OrnivaRegionalHeritage.zones,
                    selectedIndex: _selectedZoneIndex,
                    onSelected: (index) {
                      setState(() {
                        _selectedZoneIndex = index;
                        final filtered = _filteredStates;
                        if (filtered.isNotEmpty) {
                          _spotlightStateId = filtered.first.id;
                        }
                      });
                    },
                  ),
                  const SizedBox(height: OrnivaSpacing.md),

                  // Interactive state quick-selector strip
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      children: visibleStates.map((s) {
                        final active = s.id == spotlight.id;
                        return Padding(
                          padding: const EdgeInsets.only(
                            right: OrnivaSpacing.sm,
                          ),
                          child: OrnivaScaleTap(
                            onTap: () =>
                                setState(() => _spotlightStateId = s.id),
                            pressedScale: 0.95,
                            child: AnimatedContainer(
                              duration: OrnivaMotion.quick,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 13,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: active ? ext.goldTint : ext.cardSurface,
                                borderRadius: OrnivaRadius.chip,
                                border: Border.all(
                                  color: active
                                      ? ext.goldAccent
                                      : ext.hairlineBorder,
                                  width: active
                                      ? OrnivaBorder.medium
                                      : OrnivaBorder.hairline,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Icon(
                                    Icons.location_on_outlined,
                                    size: 13,
                                    color: active
                                        ? ext.goldText
                                        : ext.mutedText,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    s.stateName,
                                    style: context.textTheme.labelSmall
                                        ?.copyWith(
                                          color: active
                                              ? ext.goldText
                                              : context.colorScheme.onSurface,
                                          letterSpacing: 0.2,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: OrnivaSpacing.lg),

                  // Animated Interactive State Spotlight Hero Card
                  AnimatedSwitcher(
                    duration: OrnivaMotion.standard,
                    switchInCurve: OrnivaMotion.silkOut,
                    child: _StateSpotlightCard(
                      key: ValueKey<String>(spotlight.id),
                      state: spotlight,
                      onExplore: () => _openState(spotlight),
                    ),
                  ),
                  const SizedBox(height: OrnivaSpacing.xxl),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'State-Wise Traditions',
                          style: context.textTheme.headlineMedium,
                        ),
                      ),
                      Text(
                        '${visibleStates.length} regions',
                        style: context.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // State-by-state interactive cards list
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              OrnivaSpacing.xl,
              0,
              OrnivaSpacing.xl,
              OrnivaSpacing.xxxl,
            ),
            sliver: SliverList.separated(
              itemCount: visibleStates.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: OrnivaSpacing.md),
              itemBuilder: (context, index) {
                final state = visibleStates[index];
                return _StateListCard(
                  state: state,
                  isSpotlighted: state.id == spotlight.id,
                  onTap: () => _openState(state),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _StateSpotlightCard extends StatelessWidget {
  const _StateSpotlightCard({
    super.key,
    required this.state,
    required this.onExplore,
  });

  final IndianStateHeritage state;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    return OrnivaScaleTap(
      onTap: onExplore,
      pressedScale: 0.985,
      child: SizedBox(
        height: 278,
        width: double.infinity,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: OrnivaRadius.cardLarge,
            border: Border.all(
              color: OrnivaColors.champagneGold.withValues(alpha: 0.48),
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
                  assetPath: state.heroAsset,
                  fallbackIconSize: 52,
                  semanticLabel: state.stateName,
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                        OrnivaColors.espresso.withValues(alpha: 0.12),
                        OrnivaColors.espresso.withValues(alpha: 0.86),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: OrnivaSpacing.md,
                  left: OrnivaSpacing.md,
                  child: OrnivaBadge(
                    label: '${state.zone} INDIA • SPOTLIGHT',
                    icon: Icons.public_outlined,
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
                        state.stateName,
                        style: context.textTheme.displaySmall?.copyWith(
                          color: OrnivaColors.pureIvory,
                          fontSize: 30,
                          height: 1.08,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        state.motto.toUpperCase(),
                        style: OrnivaTypography.hallmark(
                          color: OrnivaColors.champagneLight,
                        ),
                      ),
                      const SizedBox(height: OrnivaSpacing.sm),
                      Text(
                        state.summary,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: OrnivaColors.darkCreamMuted,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: OrnivaSpacing.md),
                      OrnivaGoldButton(
                        label: 'Explore ${state.stateName}',
                        trailingIcon: OrnivaIcons.arrowRight,
                        expand: false,
                        onPressed: onExplore,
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

class _StateListCard extends StatelessWidget {
  const _StateListCard({
    required this.state,
    required this.isSpotlighted,
    required this.onTap,
  });

  final IndianStateHeritage state;
  final bool isSpotlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    return OrnivaCard(
      onTap: onTap,
      padding: const EdgeInsets.all(OrnivaSpacing.md),
      borderRadius: OrnivaRadius.cardLarge,
      borderColor: isSpotlighted
          ? ext.goldAccent.withValues(alpha: 0.65)
          : null,
      child: Row(
        children: <Widget>[
          OrnivaJewelleryImage(
            assetPath: state.heroAsset,
            width: 88,
            height: 98,
            borderRadius: OrnivaRadius.card,
            fallbackIconSize: 30,
            semanticLabel: state.stateName,
          ),
          const SizedBox(width: OrnivaSpacing.md + 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    OrnivaBadge(
                      label: state.zone,
                      tone: OrnivaBadgeTone.champagne,
                    ),
                    const SizedBox(width: OrnivaSpacing.xs + 2),
                    Expanded(
                      child: Text(
                        state.motto.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: OrnivaTypography.hallmark(color: ext.mutedText)
                            .copyWith(fontSize: 8.6),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  state.stateName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.headlineSmall?.copyWith(
                    fontSize: 20,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  state.summary,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodySmall?.copyWith(height: 1.38),
                ),
              ],
            ),
          ),
          const SizedBox(width: OrnivaSpacing.xs),
          Icon(OrnivaIcons.chevronRight, size: 20, color: ext.goldText),
        ],
      ),
    );
  }
}
