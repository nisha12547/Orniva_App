import 'package:material_ui/material_ui.dart';

import '../../core/design_system.dart';
import '../../models/jewellery_item.dart';

/// Interactive side-by-side **ORNIVA** jewellery comparison studio.
///
/// Users can select any two traditional ornaments, swap or remove either piece,
/// and compare photographs, names, origin, materials, design characteristics,
/// and cultural significance side by side.
class JewelleryComparisonScreen extends StatefulWidget {
  const JewelleryComparisonScreen({
    super.key,
    required this.savedIds,
    required this.onToggleSave,
    required this.onOpenItem,
    this.initialFirstItem,
    this.initialSecondItem,
  });

  final Set<String> savedIds;
  final ValueChanged<String> onToggleSave;
  final void Function(JewelleryItem item, {String? heroTag}) onOpenItem;
  final JewelleryItem? initialFirstItem;
  final JewelleryItem? initialSecondItem;

  @override
  State<JewelleryComparisonScreen> createState() =>
      _JewelleryComparisonScreenState();
}

class _JewelleryComparisonScreenState extends State<JewelleryComparisonScreen> {
  JewelleryItem? _first;
  JewelleryItem? _second;

  @override
  void initState() {
    super.initState();
    _first = widget.initialFirstItem ??
        OrnivaCatalogue.findById('maharani-haar');
    _second = widget.initialSecondItem ??
        (widget.initialFirstItem == null
            ? OrnivaCatalogue.findById('devika-temple-set')
            : null);
  }

  void _swapSlots() {
    if (_first == null && _second == null) return;
    setState(() {
      final temp = _first;
      _first = _second;
      _second = temp;
    });
  }

  void _clearBoth() {
    setState(() {
      _first = null;
      _second = null;
    });
  }

  Future<void> _openPicker({required bool forFirstSlot}) async {
    final otherId = forFirstSlot ? _second?.id : _first?.id;
    final picked = await showModalBottomSheet<JewelleryItem>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return _JewelleryPickerSheet(
          slotLabel: forFirstSlot ? 'Slot 1' : 'Slot 2',
          disabledItemId: otherId,
          selectedItemId: forFirstSlot ? _first?.id : _second?.id,
        );
      },
    );

    if (picked != null && mounted) {
      setState(() {
        if (forFirstSlot) {
          _first = picked;
        } else {
          _second = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final hasBoth = _first != null && _second != null;
    final hasAny = _first != null || _second != null;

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
        title: const Text('COMPARE'),
        actions: <Widget>[
          if (hasAny)
            Padding(
              padding: const EdgeInsets.only(right: OrnivaSpacing.md),
              child: Center(
                child: OrnivaTextButton(
                  label: 'Clear',
                  onPressed: _clearBoth,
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
            Text(
              'SIDE-BY-SIDE STUDIO',
              style: OrnivaTypography.overline(color: ext.goldText),
            ),
            const SizedBox(height: OrnivaSpacing.xs),
            Text(
              'Compare Two Ornaments',
              style: context.textTheme.headlineLarge,
            ),
            const SizedBox(height: OrnivaSpacing.xs),
            Text(
              'Select any two traditional pieces to compare their origins, materials, design characteristics, and cultural meaning.',
              style: context.textTheme.bodyMedium?.copyWith(height: 1.5),
            ),
            const SizedBox(height: OrnivaSpacing.xl),

            // Dual Selection Slots + Swap control
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: _ComparisonSlotCard(
                    slotLabel: 'PIECE 1',
                    item: _first,
                    onSelect: () => _openPicker(forFirstSlot: true),
                    onRemove: _first != null
                        ? () => setState(() => _first = null)
                        : null,
                    onOpenDetail: _first != null
                        ? () => widget.onOpenItem(_first!)
                        : null,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(
                    top: 66,
                    left: OrnivaSpacing.xs,
                    right: OrnivaSpacing.xs,
                  ),
                  child: OrnivaIconButton(
                    size: 34,
                    icon: Icons.compare_arrows_rounded,
                    iconColor: ext.goldText,
                    tooltip: 'Swap pieces',
                    onPressed: hasAny ? _swapSlots : null,
                  ),
                ),
                Expanded(
                  child: _ComparisonSlotCard(
                    slotLabel: 'PIECE 2',
                    item: _second,
                    onSelect: () => _openPicker(forFirstSlot: false),
                    onRemove: _second != null
                        ? () => setState(() => _second = null)
                        : null,
                    onOpenDetail: _second != null
                        ? () => widget.onOpenItem(_second!)
                        : null,
                  ),
                ),
              ],
            ),

            const OrnivaOrnamentalDivider(verticalPadding: OrnivaSpacing.xl),

            if (!hasBoth)
              OrnivaCard(
                gradient: ext.heroGradient,
                padding: OrnivaSpacing.cardPaddingLarge,
                child: Column(
                  children: <Widget>[
                    Icon(
                      Icons.compare_arrows_rounded,
                      size: 36,
                      color: ext.goldAccent,
                    ),
                    const SizedBox(height: OrnivaSpacing.md),
                    Text(
                      'Select two pieces to unlock comparison',
                      textAlign: TextAlign.center,
                      style: context.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: OrnivaSpacing.xs),
                    Text(
                      'Choose an ornament in both slots above to view origin, materials, design characteristics, and cultural significance side by side.',
                      textAlign: TextAlign.center,
                      style: context.textTheme.bodySmall?.copyWith(height: 1.5),
                    ),
                    const SizedBox(height: OrnivaSpacing.lg),
                    OrnivaGoldButton(
                      label: _first == null
                          ? 'Select Piece 1'
                          : 'Select Piece 2',
                      icon: OrnivaIcons.gem,
                      expand: false,
                      onPressed: () =>
                          _openPicker(forFirstSlot: _first == null),
                    ),
                  ],
                ),
              )
            else ...<Widget>[
              // Quick comparison summary badges
              Wrap(
                spacing: OrnivaSpacing.sm,
                runSpacing: OrnivaSpacing.sm,
                children: <Widget>[
                  OrnivaBadge(
                    label: _first!.region == _second!.region
                        ? 'Same Region'
                        : 'Different Regions',
                    icon: Icons.location_on_outlined,
                    tone: _first!.region == _second!.region
                        ? OrnivaBadgeTone.emerald
                        : OrnivaBadgeTone.champagne,
                  ),
                  OrnivaBadge(
                    label: _first!.category == _second!.category
                        ? 'Same Category'
                        : '${_first!.category} vs ${_second!.category}',
                    icon: OrnivaIcons.gem,
                    tone: OrnivaBadgeTone.neutral,
                  ),
                  OrnivaBadge(
                    label: _first!.hallmark == _second!.hallmark
                        ? 'Both ${_first!.hallmark}'
                        : '${_first!.hallmark} vs ${_second!.hallmark}',
                    icon: OrnivaIcons.hallmark,
                    tone: OrnivaBadgeTone.champagne,
                  ),
                ],
              ),
              const SizedBox(height: OrnivaSpacing.xl),

              // Side-by-side comparison matrix
              _ComparisonRowCard(
                icon: Icons.public_outlined,
                title: 'ORIGIN & REGION',
                leftValue: '${_first!.origin}\n(${_first!.region})',
                rightValue: '${_second!.origin}\n(${_second!.region})',
              ),
              const SizedBox(height: OrnivaSpacing.md),
              _ComparisonRowCard(
                icon: OrnivaIcons.gem,
                title: 'MATERIALS',
                leftValue: _first!.material,
                rightValue: _second!.material,
              ),
              const SizedBox(height: OrnivaSpacing.md),
              _ComparisonRowCard(
                icon: OrnivaIcons.artisan,
                title: 'DESIGN CHARACTERISTICS',
                leftValue:
                    '${_first!.craftTechnique}\nWeight: ${_first!.weightLabel}\nPurity: ${_first!.hallmark}\nEstimate: ${_first!.priceLabel}',
                rightValue:
                    '${_second!.craftTechnique}\nWeight: ${_second!.weightLabel}\nPurity: ${_second!.hallmark}\nEstimate: ${_second!.priceLabel}',
              ),
              const SizedBox(height: OrnivaSpacing.md),
              _ComparisonRowCard(
                icon: OrnivaIcons.royal,
                title: 'CULTURAL SIGNIFICANCE',
                leftValue: _first!.culturalSignificance,
                rightValue: _second!.culturalSignificance,
                highlighted: true,
              ),
              const SizedBox(height: OrnivaSpacing.md),
              _ComparisonRowCard(
                icon: OrnivaIcons.sparkle,
                title: 'TRADITIONAL USES',
                leftValue: _first!.traditionalUses.join(' • '),
                rightValue: _second!.traditionalUses.join(' • '),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ComparisonSlotCard extends StatelessWidget {
  const _ComparisonSlotCard({
    required this.slotLabel,
    required this.item,
    required this.onSelect,
    this.onRemove,
    this.onOpenDetail,
  });

  final String slotLabel;
  final JewelleryItem? item;
  final VoidCallback onSelect;
  final VoidCallback? onRemove;
  final VoidCallback? onOpenDetail;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final current = item;

    if (current == null) {
      return OrnivaScaleTap(
        onTap: onSelect,
        pressedScale: 0.97,
        child: Container(
          height: 224,
          padding: const EdgeInsets.all(OrnivaSpacing.md),
          decoration: BoxDecoration(
            color: ext.subtleSurface,
            borderRadius: OrnivaRadius.cardLarge,
            border: Border.all(
              color: ext.goldAccent.withValues(alpha: 0.55),
              width: OrnivaBorder.thin,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ext.goldTint,
                ),
                child: Icon(Icons.add_rounded, color: ext.goldText, size: 26),
              ),
              const SizedBox(height: OrnivaSpacing.md),
              Text(
                slotLabel,
                style: OrnivaTypography.hallmark(color: ext.goldText),
              ),
              const SizedBox(height: 4),
              Text(
                'Tap to choose',
                style: context.textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return OrnivaCard(
      padding: const EdgeInsets.all(OrnivaSpacing.sm + 2),
      borderRadius: OrnivaRadius.cardLarge,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AspectRatio(
            aspectRatio: 1.05,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                GestureDetector(
                  onTap: onOpenDetail,
                  child: OrnivaJewelleryImage(
                    assetPath: current.imageAsset,
                    borderRadius: OrnivaRadius.card,
                    fallbackIconSize: 32,
                    semanticLabel: current.name,
                  ),
                ),
                if (onRemove != null)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: OrnivaIconButton(
                      size: 28,
                      icon: OrnivaIcons.close,
                      backgroundColor:
                          OrnivaColors.pureIvory.withValues(alpha: 0.92),
                      iconColor: OrnivaColors.espresso,
                      tooltip: 'Remove $slotLabel',
                      onPressed: onRemove,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: OrnivaSpacing.sm),
          Text(
            current.category.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: OrnivaTypography.hallmark(color: ext.goldText)
                .copyWith(fontSize: 8.6),
          ),
          const SizedBox(height: 2),
          Text(
            current.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.headlineSmall?.copyWith(fontSize: 16.5),
          ),
          const SizedBox(height: 6),
          OrnivaTextButton(
            label: 'Change',
            onPressed: onSelect,
          ),
        ],
      ),
    );
  }
}

class _ComparisonRowCard extends StatelessWidget {
  const _ComparisonRowCard({
    required this.icon,
    required this.title,
    required this.leftValue,
    required this.rightValue,
    this.highlighted = false,
  });

  final IconData icon;
  final String title;
  final String leftValue;
  final String rightValue;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    return OrnivaCard(
      padding: OrnivaSpacing.cardPadding,
      gradient: highlighted ? ext.heroGradient : null,
      borderColor:
          highlighted ? ext.goldAccent.withValues(alpha: 0.45) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, size: 16, color: ext.goldText),
              const SizedBox(width: OrnivaSpacing.sm),
              Text(
                title,
                style: OrnivaTypography.overline(color: ext.goldText)
                    .copyWith(fontSize: 9.8),
              ),
            ],
          ),
          const SizedBox(height: OrnivaSpacing.md),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Text(
                    leftValue,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: context.colorScheme.onSurface,
                      height: 1.48,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: OrnivaSpacing.md,
                  ),
                  child: Container(width: 0.8, color: ext.hairlineBorder),
                ),
                Expanded(
                  child: Text(
                    rightValue,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: context.colorScheme.onSurface,
                      height: 1.48,
                    ),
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

class _JewelleryPickerSheet extends StatefulWidget {
  const _JewelleryPickerSheet({
    required this.slotLabel,
    this.disabledItemId,
    this.selectedItemId,
  });

  final String slotLabel;
  final String? disabledItemId;
  final String? selectedItemId;

  @override
  State<_JewelleryPickerSheet> createState() => _JewelleryPickerSheetState();
}

class _JewelleryPickerSheetState extends State<_JewelleryPickerSheet> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final normalized = _query.trim().toLowerCase();
    final items = OrnivaCatalogue.items.where((item) {
      if (normalized.isEmpty) return true;
      return item.name.toLowerCase().contains(normalized) ||
          item.category.toLowerCase().contains(normalized) ||
          item.region.toLowerCase().contains(normalized);
    }).toList();

    return SafeArea(
      top: false,
      child: Container(
        height: MediaQuery.sizeOf(context).height * 0.78,
        decoration: BoxDecoration(
          color: ext.cardSurface,
          borderRadius: OrnivaRadius.sheet,
          border: Border.all(
            color: ext.hairlineBorder,
            width: OrnivaBorder.hairline,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            OrnivaSpacing.xl,
            OrnivaSpacing.md,
            OrnivaSpacing.xl,
            OrnivaSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: ext.hairlineBorder,
                    borderRadius: OrnivaRadius.chip,
                  ),
                ),
              ),
              const SizedBox(height: OrnivaSpacing.md),
              Text(
                'SELECT FOR ${widget.slotLabel.toUpperCase()}',
                style: OrnivaTypography.overline(color: ext.goldText),
              ),
              const SizedBox(height: 2),
              Text(
                'Choose an Ornament',
                style: context.textTheme.headlineSmall,
              ),
              const SizedBox(height: OrnivaSpacing.md),
              OrnivaSearchBar(
                controller: _searchController,
                hintText: 'Filter by name, category or region…',
                onChanged: (value) => setState(() => _query = value),
              ),
              const SizedBox(height: OrnivaSpacing.md),
              Expanded(
                child: ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  itemCount: items.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: OrnivaSpacing.sm),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final isDisabled = item.id == widget.disabledItemId;
                    final isCurrent = item.id == widget.selectedItemId;

                    return Opacity(
                      opacity: isDisabled ? 0.45 : 1.0,
                      child: OrnivaCard(
                        onTap: isDisabled
                            ? null
                            : () => Navigator.of(context).pop(item),
                        padding: const EdgeInsets.all(OrnivaSpacing.sm + 2),
                        borderColor: isCurrent ? ext.goldAccent : null,
                        child: Row(
                          children: <Widget>[
                            OrnivaJewelleryImage(
                              assetPath: item.imageAsset,
                              width: 56,
                              height: 56,
                              borderRadius: OrnivaRadius.input,
                              fallbackIconSize: 22,
                              semanticLabel: item.name,
                            ),
                            const SizedBox(width: OrnivaSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    item.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.textTheme.titleSmall,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${item.category} • ${item.region}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            if (isDisabled)
                              const OrnivaBadge(
                                label: 'SELECTED',
                                tone: OrnivaBadgeTone.neutral,
                              )
                            else if (isCurrent)
                              const OrnivaBadge(label: 'ACTIVE')
                            else
                              Icon(
                                OrnivaIcons.chevronRight,
                                size: 18,
                                color: ext.goldText,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
