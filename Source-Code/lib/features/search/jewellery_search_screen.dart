import 'package:material_ui/material_ui.dart';

import '../../core/design_system.dart';
import '../../core/storage/orniva_preferences.dart';
import '../../core/utils/orniva_search.dart';
import '../../models/jewellery_item.dart';

/// Complete offline **ORNIVA** jewellery search experience.
///
/// Supports instant multi-field matching across **name**, **category**,
/// **material**, and **region**, live autocomplete suggestions, persisted
/// recent searches, removable chips, scope pills, and one-tap clear-search.
class JewellerySearchScreen extends StatefulWidget {
  const JewellerySearchScreen({
    super.key,
    required this.preferences,
    required this.savedIds,
    required this.onToggleSave,
    required this.onOpenItem,
    this.initialQuery = '',
  });

  final OrnivaPreferences preferences;
  final Set<String> savedIds;
  final ValueChanged<String> onToggleSave;
  final void Function(JewelleryItem item, {String? heroTag}) onOpenItem;
  final String initialQuery;

  @override
  State<JewellerySearchScreen> createState() => _JewellerySearchScreenState();
}

class _JewellerySearchScreenState extends State<JewellerySearchScreen> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialQuery,
  );
  final FocusNode _focusNode = FocusNode();

  SearchScope _scope = SearchScope.all;
  String _query = '';
  List<String> _recentSearches = <String>[];

  @override
  void initState() {
    super.initState();
    _query = widget.initialQuery;
    _loadRecentSearches();
  }

  Future<void> _loadRecentSearches() async {
    final saved = await widget.preferences.getRecentSearches();
    if (!mounted) return;
    setState(() => _recentSearches = saved);
  }

  void _applyQuery(String value, {bool saveToRecent = false}) {
    final trimmed = value.trim();
    _controller
      ..text = value
      ..selection = TextSelection.collapsed(offset: value.length);
    setState(() => _query = value);

    if (saveToRecent && trimmed.isNotEmpty) {
      _recordRecentSearch(trimmed);
    }
  }

  void _recordRecentSearch(String query) {
    final clean = query.trim();
    if (clean.isEmpty) return;
    final updated = <String>[
      clean,
      ..._recentSearches.where(
        (existing) => existing.toLowerCase() != clean.toLowerCase(),
      ),
    ].take(8).toList();
    setState(() => _recentSearches = updated);
    widget.preferences.setRecentSearches(updated);
  }

  void _removeRecentSearch(String query) {
    final updated = _recentSearches.where((q) => q != query).toList();
    setState(() => _recentSearches = updated);
    widget.preferences.setRecentSearches(updated);
  }

  void _clearRecentSearches() {
    setState(() => _recentSearches = <String>[]);
    widget.preferences.setRecentSearches(const <String>[]);
  }

  void _clearSearch() {
    _controller.clear();
    setState(() {
      _query = '';
      _scope = SearchScope.all;
    });
    _focusNode.requestFocus();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final trimmed = _query.trim();
    final hasQuery = trimmed.isNotEmpty;
    final results = hasQuery
        ? OrnivaSearch.search(trimmed, scope: _scope)
        : const <SearchResult>[];
    final suggestions = OrnivaSearch.suggestionsFor(trimmed);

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
        title: const Text('SEARCH'),
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: <Widget>[
          // Search input & scope pills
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
                  Container(
                    decoration: BoxDecoration(
                      color: ext.cardSurface,
                      borderRadius: OrnivaRadius.button,
                      border: Border.all(
                        color: hasQuery ? ext.goldAccent : ext.hairlineBorder,
                        width: hasQuery
                            ? OrnivaBorder.medium
                            : OrnivaBorder.hairline,
                      ),
                      boxShadow: OrnivaShadows.soft(context),
                    ),
                    child: Row(
                      children: <Widget>[
                        const SizedBox(width: OrnivaSpacing.lg),
                        Icon(OrnivaIcons.search, size: 20, color: ext.goldText),
                        const SizedBox(width: OrnivaSpacing.sm + 2),
                        Expanded(
                          child: TextField(
                            controller: _controller,
                            focusNode: _focusNode,
                            autofocus: true,
                            textInputAction: TextInputAction.search,
                            onChanged: (value) =>
                                setState(() => _query = value),
                            onSubmitted: (value) =>
                                _recordRecentSearch(value),
                            style: context.textTheme.bodyMedium?.copyWith(
                              color: context.colorScheme.onSurface,
                            ),
                            cursorColor: ext.goldAccent,
                            decoration: const InputDecoration(
                              filled: false,
                              hintText: 'Name, category, material or region…',
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              contentPadding:
                                  EdgeInsets.symmetric(vertical: 14),
                            ),
                          ),
                        ),
                        if (hasQuery)
                          Padding(
                            padding: const EdgeInsets.only(
                              right: OrnivaSpacing.sm,
                            ),
                            child: OrnivaIconButton(
                              size: 32,
                              icon: OrnivaIcons.close,
                              iconColor: ext.secondaryText,
                              backgroundColor: ext.subtleSurface,
                              hasBorder: false,
                              tooltip: 'Clear search',
                              onPressed: _clearSearch,
                            ),
                          )
                        else
                          const SizedBox(width: OrnivaSpacing.md),
                      ],
                    ),
                  ),
                  const SizedBox(height: OrnivaSpacing.md),
                  OrnivaChipGroup(
                    items: SearchScope.values.map((s) => s.label).toList(),
                    selectedIndex: SearchScope.values.indexOf(_scope),
                    onSelected: (index) => setState(
                      () => _scope = SearchScope.values[index],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Empty query state: Recent searches + Popular suggestions
          if (!hasQuery) ...<Widget>[
            if (_recentSearches.isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  OrnivaSpacing.xl,
                  OrnivaSpacing.sm,
                  OrnivaSpacing.xl,
                  OrnivaSpacing.lg,
                ),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      OrnivaSectionHeader(
                        overline: 'Search History',
                        title: 'Recent Searches',
                        actionLabel: 'Clear',
                        onAction: _clearRecentSearches,
                      ),
                      const SizedBox(height: OrnivaSpacing.md),
                      Wrap(
                        spacing: OrnivaSpacing.sm,
                        runSpacing: OrnivaSpacing.sm,
                        children: _recentSearches.map((recent) {
                          return _RemovableSearchChip(
                            label: recent,
                            onTap: () =>
                                _applyQuery(recent, saveToRecent: true),
                            onRemove: () => _removeRecentSearch(recent),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                OrnivaSpacing.xl,
                OrnivaSpacing.sm,
                OrnivaSpacing.xl,
                OrnivaSpacing.xxl,
              ),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const OrnivaSectionHeader(
                      overline: 'Curated Prompts',
                      title: 'Popular Searches',
                    ),
                    const SizedBox(height: OrnivaSpacing.md),
                    Wrap(
                      spacing: OrnivaSpacing.sm,
                      runSpacing: OrnivaSpacing.sm,
                      children: OrnivaSearch.popularQueries.map((term) {
                        return OrnivaScaleTap(
                          onTap: () => _applyQuery(term, saveToRecent: true),
                          pressedScale: 0.95,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: ext.goldTint,
                              borderRadius: OrnivaRadius.chip,
                              border: Border.all(
                                color: ext.goldAccent.withValues(alpha: 0.42),
                                width: OrnivaBorder.hairline,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Icon(
                                  OrnivaIcons.sparkle,
                                  size: 13,
                                  color: ext.goldText,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  term,
                                  style:
                                      context.textTheme.labelMedium?.copyWith(
                                    color: ext.goldText,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const OrnivaOrnamentalDivider(
                      verticalPadding: OrnivaSpacing.xl,
                    ),
                    Text(
                      'SEARCH BY CRAFT, MATERIAL OR REGION',
                      style: OrnivaTypography.overline(color: ext.mutedText)
                          .copyWith(fontSize: 9.8),
                    ),
                    const SizedBox(height: OrnivaSpacing.xs),
                    Text(
                      'Try searching "Polki", "Emerald", "Jaipur", "Meenakari", or "South India" to discover authentic ornaments instantly.',
                      style: context.textTheme.bodySmall?.copyWith(height: 1.5),
                    ),
                  ],
                ),
              ),
            ),
          ] else ...<Widget>[
            // Live autocomplete suggestions while typing
            if (suggestions.isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  OrnivaSpacing.xl,
                  0,
                  OrnivaSpacing.xl,
                  OrnivaSpacing.md,
                ),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'SUGGESTIONS',
                        style: OrnivaTypography.hallmark(color: ext.goldText),
                      ),
                      const SizedBox(height: OrnivaSpacing.sm),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        child: Row(
                          children: suggestions.map((s) {
                            return Padding(
                              padding: const EdgeInsets.only(
                                right: OrnivaSpacing.sm,
                              ),
                              child: OrnivaScaleTap(
                                onTap: () => _applyQuery(
                                  s.text,
                                  saveToRecent: true,
                                ),
                                pressedScale: 0.95,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: ext.cardSurface,
                                    borderRadius: OrnivaRadius.chip,
                                    border: Border.all(
                                      color: ext.hairlineBorder,
                                      width: OrnivaBorder.hairline,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      Icon(
                                        OrnivaIcons.search,
                                        size: 13,
                                        color: ext.goldText,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        s.text,
                                        style: context.textTheme.labelMedium
                                            ?.copyWith(
                                          color: context.colorScheme.onSurface,
                                          letterSpacing: 0.2,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        s.type.toUpperCase(),
                                        style: OrnivaTypography.hallmark(
                                          color: ext.mutedText,
                                        ).copyWith(fontSize: 8.2),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Results count header
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                OrnivaSpacing.xl,
                OrnivaSpacing.xs,
                OrnivaSpacing.xl,
                OrnivaSpacing.md,
              ),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Results for "$trimmed"',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.titleMedium,
                      ),
                    ),
                    Text(
                      '${results.length} ${results.length == 1 ? 'match' : 'matches'}',
                      style: context.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),

            // Attractive search results or calm empty state
            if (results.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: OrnivaSpacing.screenPadding,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          OrnivaIcons.search,
                          size: 40,
                          color: ext.goldAccent.withValues(alpha: 0.7),
                        ),
                        const SizedBox(height: OrnivaSpacing.md),
                        Text(
                          'No matching jewellery found',
                          style: context.textTheme.headlineSmall,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: OrnivaSpacing.xs),
                        Text(
                          'Try searching another name, category, material, or region.',
                          style: context.textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: OrnivaSpacing.lg),
                        OrnivaSecondaryButton(
                          label: 'Clear Search',
                          expand: false,
                          onPressed: _clearSearch,
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  OrnivaSpacing.xl,
                  0,
                  OrnivaSpacing.xl,
                  OrnivaSpacing.xxxl,
                ),
                sliver: SliverList.separated(
                  itemCount: results.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: OrnivaSpacing.md),
                  itemBuilder: (context, index) {
                    final result = results[index];
                    final item = result.item;
                    final isSaved = widget.savedIds.contains(item.id);
                    return _SearchResultCard(
                      result: result,
                      isSaved: isSaved,
                      onToggleSave: () {
                        widget.onToggleSave(item.id);
                        setState(() {});
                      },
                      onTap: () {
                        _recordRecentSearch(trimmed);
                        widget.onOpenItem(
                          item,
                          heroTag: 'search_${item.id}',
                        );
                      },
                    );
                  },
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _RemovableSearchChip extends StatelessWidget {
  const _RemovableSearchChip({
    required this.label,
    required this.onTap,
    required this.onRemove,
  });

  final String label;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    return Container(
      decoration: BoxDecoration(
        color: ext.cardSurface,
        borderRadius: OrnivaRadius.chip,
        border: Border.all(
          color: ext.hairlineBorder,
          width: OrnivaBorder.hairline,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(Icons.history_rounded, size: 14, color: ext.mutedText),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: context.textTheme.labelMedium?.copyWith(
                      color: context.colorScheme.onSurface,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onRemove,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(2, 8, 10, 8),
              child: Icon(
                OrnivaIcons.close,
                size: 13,
                color: ext.mutedText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchResultCard extends StatelessWidget {
  const _SearchResultCard({
    required this.result,
    required this.isSaved,
    required this.onToggleSave,
    required this.onTap,
  });

  final SearchResult result;
  final bool isSaved;
  final VoidCallback onToggleSave;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final item = result.item;

    return OrnivaCard(
      onTap: onTap,
      padding: const EdgeInsets.all(OrnivaSpacing.md),
      borderRadius: OrnivaRadius.cardLarge,
      child: Row(
        children: <Widget>[
          Hero(
            tag: 'search_${item.id}',
            child: OrnivaJewelleryImage(
              assetPath: item.imageAsset,
              width: 88,
              height: 98,
              borderRadius: OrnivaRadius.card,
              fallbackIconSize: 30,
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
                      label: 'MATCH: ${result.matchedField}',
                      tone: OrnivaBadgeTone.champagne,
                    ),
                    const Spacer(),
                    OrnivaIconButton(
                      size: 30,
                      icon: isSaved
                          ? OrnivaIcons.wishlistFilled
                          : OrnivaIcons.wishlist,
                      iconColor: isSaved
                          ? OrnivaColors.rubyError
                          : ext.secondaryText,
                      tooltip: isSaved ? 'Remove from saved' : 'Save piece',
                      onPressed: onToggleSave,
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.headlineSmall?.copyWith(
                    fontSize: 19,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.category}  •  ${item.region}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: ext.goldText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  item.material,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodySmall,
                ),
                const SizedBox(height: 4),
                Text(
                  item.priceLabel,
                  style: OrnivaTypography.priceTagSmall(
                    color: context.colorScheme.onSurface,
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
