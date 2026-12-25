import 'package:material_ui/material_ui.dart';

import '../core/design_system.dart';
import '../core/utils/orniva_filters.dart';
import '../models/jewellery_item.dart';

/// Opens the luxury multi-select **Filters & Sorting** modal sheet.
///
/// Calls [onChanged] immediately on every tap so the underlying catalogue grid
/// updates live in real time.
Future<void> showOrnivaFilterSheet({
  required BuildContext context,
  required OrnivaFilterState initialState,
  required ValueChanged<OrnivaFilterState> onChanged,
  required int Function(OrnivaFilterState state) resultCountFor,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      return _OrnivaFilterSheet(
        initialState: initialState,
        onChanged: onChanged,
        resultCountFor: resultCountFor,
      );
    },
  );
}

class _OrnivaFilterSheet extends StatefulWidget {
  const _OrnivaFilterSheet({
    required this.initialState,
    required this.onChanged,
    required this.resultCountFor,
  });

  final OrnivaFilterState initialState;
  final ValueChanged<OrnivaFilterState> onChanged;
  final int Function(OrnivaFilterState state) resultCountFor;

  @override
  State<_OrnivaFilterSheet> createState() => _OrnivaFilterSheetState();
}

class _OrnivaFilterSheetState extends State<_OrnivaFilterSheet> {
  late OrnivaFilterState _state = widget.initialState;

  void _update(OrnivaFilterState next) {
    setState(() => _state = next);
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final matchCount = widget.resultCountFor(_state);
    final categoryNames = OrnivaCatalogue.categories
        .map((c) => c.name)
        .toList();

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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            // Handle & header
            Padding(
              padding: const EdgeInsets.fromLTRB(
                OrnivaSpacing.xl,
                OrnivaSpacing.md,
                OrnivaSpacing.xl,
                OrnivaSpacing.md,
              ),
              child: Column(
                children: <Widget>[
                  Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: ext.hairlineBorder,
                      borderRadius: OrnivaRadius.chip,
                    ),
                  ),
                  const SizedBox(height: OrnivaSpacing.md),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'REFINE ARCHIVE',
                              style: OrnivaTypography.overline(
                                color: ext.goldText,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Filters & Sorting',
                              style: context.textTheme.headlineSmall,
                            ),
                          ],
                        ),
                      ),
                      if (_state.hasActiveFilters ||
                          _state.sort != OrnivaSortOption.recentlyAdded)
                        OrnivaTextButton(
                          label: 'Clear All',
                          onPressed: () => _update(_state.clearAll()),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(),

            // Scrollable filter groups
            Flexible(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  OrnivaSpacing.xl,
                  OrnivaSpacing.lg,
                  OrnivaSpacing.xl,
                  OrnivaSpacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // Sorting
                    Text(
                      'SORT BY',
                      style: OrnivaTypography.overline(color: ext.goldText),
                    ),
                    const SizedBox(height: OrnivaSpacing.sm),
                    Wrap(
                      spacing: OrnivaSpacing.sm,
                      runSpacing: OrnivaSpacing.sm,
                      children: OrnivaSortOption.values.map((option) {
                        final selected = _state.sort == option;
                        return _SelectPill(
                          label: option.label,
                          selected: selected,
                          onTap: () => _update(_state.copyWith(sort: option)),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: OrnivaSpacing.xl),

                    // Category
                    _FilterGroup(
                      title: 'CATEGORY',
                      options: categoryNames,
                      selected: _state.categories,
                      onToggle: (value) =>
                          _update(_state.toggleCategory(value)),
                    ),
                    const SizedBox(height: OrnivaSpacing.xl),

                    // Material
                    _FilterGroup(
                      title: 'MATERIAL',
                      options: OrnivaFilterState.materialOptions,
                      selected: _state.materials,
                      onToggle: (value) =>
                          _update(_state.toggleMaterial(value)),
                    ),
                    const SizedBox(height: OrnivaSpacing.xl),

                    // Region
                    _FilterGroup(
                      title: 'REGION',
                      options: OrnivaFilterState.regionOptions,
                      selected: _state.regions,
                      onToggle: (value) => _update(_state.toggleRegion(value)),
                    ),
                    const SizedBox(height: OrnivaSpacing.xl),

                    // Occasion
                    _FilterGroup(
                      title: 'OCCASION',
                      options: OrnivaFilterState.occasionOptions,
                      selected: _state.occasions,
                      onToggle: (value) =>
                          _update(_state.toggleOccasion(value)),
                    ),
                  ],
                ),
              ),
            ),

            // Anchored bottom footer
            DecoratedBox(
              decoration: BoxDecoration(
                color: ext.cardSurface,
                border: Border(
                  top: BorderSide(
                    color: ext.hairlineBorder,
                    width: OrnivaBorder.hairline,
                  ),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  OrnivaSpacing.xl,
                  OrnivaSpacing.md,
                  OrnivaSpacing.xl,
                  OrnivaSpacing.lg,
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: OrnivaSecondaryButton(
                        label: 'Clear All',
                        onPressed:
                            (_state.hasActiveFilters ||
                                _state.sort != OrnivaSortOption.recentlyAdded)
                            ? () => _update(_state.clearAll())
                            : null,
                      ),
                    ),
                    const SizedBox(width: OrnivaSpacing.md),
                    Expanded(
                      flex: 2,
                      child: OrnivaGoldButton(
                        label:
                            'Show $matchCount ${matchCount == 1 ? 'Result' : 'Results'}',
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterGroup extends StatelessWidget {
  const _FilterGroup({
    required this.title,
    required this.options,
    required this.selected,
    required this.onToggle,
  });

  final String title;
  final List<String> options;
  final Set<String> selected;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Text(title, style: OrnivaTypography.overline(color: ext.goldText)),
            if (selected.isNotEmpty) ...<Widget>[
              const SizedBox(width: OrnivaSpacing.xs + 2),
              Text(
                '(${selected.length})',
                style: OrnivaTypography.hallmark(color: ext.mutedText),
              ),
            ],
          ],
        ),
        const SizedBox(height: OrnivaSpacing.sm),
        Wrap(
          spacing: OrnivaSpacing.sm,
          runSpacing: OrnivaSpacing.sm,
          children: options.map((option) {
            return _SelectPill(
              label: option,
              selected: selected.contains(option),
              onTap: () => onToggle(option),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _SelectPill extends StatelessWidget {
  const _SelectPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    return OrnivaScaleTap(
      onTap: onTap,
      pressedScale: 0.95,
      child: AnimatedContainer(
        duration: OrnivaMotion.quick,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected
              ? (context.isDarkMode
                    ? OrnivaColors.darkChampagne
                    : OrnivaColors.richBrown)
              : ext.subtleSurface,
          borderRadius: OrnivaRadius.chip,
          border: Border.all(
            color: selected ? Colors.transparent : ext.hairlineBorder,
            width: OrnivaBorder.hairline,
          ),
        ),
        child: Text(
          label,
          style: context.textTheme.labelMedium?.copyWith(
            color: selected
                ? (context.isDarkMode
                      ? OrnivaColors.espresso
                      : OrnivaColors.pureIvory)
                : ext.secondaryText,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }
}
