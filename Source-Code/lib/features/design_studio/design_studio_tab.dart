import 'package:material_ui/material_ui.dart';

import '../../core/design_system.dart';
import '../../models/user_profile.dart';

/// Design Studio tab — bespoke atelier configurator preserving the user's
/// silhouette, metal tone, and gemstone selections across tab switches.
class DesignStudioTab extends StatefulWidget {
  const DesignStudioTab({
    super.key,
    this.onSaveDesign,
  });

  final ValueChanged<CreatedDesign>? onSaveDesign;

  @override
  State<DesignStudioTab> createState() => _DesignStudioTabState();
}

class _DesignStudioTabState extends State<DesignStudioTab> {
  int _selectedSilhouette = 0;
  int _selectedMetal = 0;
  int _selectedStone = 0;

  static const List<String> _silhouettes = <String>[
    'Choker',
    'Jhumkas',
    'Ring',
    'Bangle',
    'Pendant',
  ];

  static const List<({String name, String purity, Color swatch})> _metals =
      <({String name, String purity, Color swatch})>[
    (name: 'Champagne', purity: '22K', swatch: OrnivaColors.champagneGold),
    (name: 'Antique Gold', purity: '22K', swatch: OrnivaColors.antiqueGold),
    (name: 'Warm Rose', purity: '18K', swatch: Color(0xFFC99B8A)),
    (name: 'Ivory Gold', purity: '18K', swatch: Color(0xFFE5D2AE)),
  ];

  static const List<({String name, Color swatch})> _stones =
      <({String name, Color swatch})>[
    (name: 'Uncut Polki', swatch: Color(0xFFF6F1E7)),
    (name: 'Ruby', swatch: OrnivaColors.rubyError),
    (name: 'Emerald', swatch: OrnivaColors.emeraldSuccess),
    (name: 'Pearl', swatch: Color(0xFFEAE2D4)),
  ];

  void _saveConcept() {
    final silhouette = _silhouettes[_selectedSilhouette];
    final metal = _metals[_selectedMetal];
    final stone = _stones[_selectedStone].name;
    final design = CreatedDesign(
      id: 'dsn_${DateTime.now().microsecondsSinceEpoch}',
      silhouette: silhouette,
      metalName: metal.name,
      purity: metal.purity,
      stoneName: stone,
      createdAtIso: DateTime.now().toIso8601String(),
    );
    widget.onSaveDesign?.call(design);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Saved concept: ${metal.name} $silhouette with $stone'),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final silhouette = _silhouettes[_selectedSilhouette];
    final metal = _metals[_selectedMetal];
    final stone = _stones[_selectedStone];

    return Scaffold(
      appBar: AppBar(
        title: const Text('DESIGN STUDIO'),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          OrnivaSpacing.xl,
          OrnivaSpacing.sm,
          OrnivaSpacing.xl,
          OrnivaSpacing.xxxl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'BESPOKE ATELIER',
              style: OrnivaTypography.overline(color: ext.goldText),
            ),
            const SizedBox(height: OrnivaSpacing.xs),
            Text(
              'Craft Your Own Piece',
              style: context.textTheme.headlineLarge,
            ),
            const SizedBox(height: OrnivaSpacing.lg),

            // Live concept preview card
            OrnivaCard(
              elevated: true,
              padding: const EdgeInsets.all(OrnivaSpacing.lg),
              gradient: ext.heroGradient,
              borderRadius: OrnivaRadius.cardLarge,
              child: Column(
                children: <Widget>[
                  SizedBox(
                    height: 170,
                    width: double.infinity,
                    child: ClipRRect(
                      borderRadius: OrnivaRadius.card,
                      child: Stack(
                        fit: StackFit.expand,
                        children: <Widget>[
                          const OrnivaJewelleryImage(
                            assetPath: 'assets/images/onboarding/craft.jpg',
                            semanticLabel: 'Traditional Indian goldsmith tools',
                          ),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: <Color>[
                                  Colors.transparent,
                                  OrnivaColors.espresso.withValues(alpha: 0.62),
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            left: OrnivaSpacing.md,
                            right: OrnivaSpacing.md,
                            bottom: OrnivaSpacing.md,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                Flexible(
                                  child: Text(
                                    '${metal.name} $silhouette',
                                    style: context.textTheme.headlineSmall
                                        ?.copyWith(
                                      color: OrnivaColors.pureIvory,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                OrnivaBadge(
                                  label: '${metal.purity} GOLD',
                                  tone: OrnivaBadgeTone.champagne,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: OrnivaSpacing.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        'Accent Stone: ${stone.name}',
                        style: context.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: stone.swatch,
                          border: Border.all(
                            color: ext.goldAccent,
                            width: OrnivaBorder.thin,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: OrnivaSpacing.xxl),

            // Silhouette selection
            Text(
              '01 • SILHOUETTE',
              style: OrnivaTypography.overline(color: ext.goldText),
            ),
            const SizedBox(height: OrnivaSpacing.sm),
            OrnivaChipGroup(
              items: _silhouettes,
              selectedIndex: _selectedSilhouette,
              onSelected: (index) =>
                  setState(() => _selectedSilhouette = index),
            ),
            const SizedBox(height: OrnivaSpacing.xl),

            // Metal tone selector
            Text(
              '02 • GOLD TONE',
              style: OrnivaTypography.overline(color: ext.goldText),
            ),
            const SizedBox(height: OrnivaSpacing.sm),
            Row(
              children: List<Widget>.generate(_metals.length, (index) {
                final item = _metals[index];
                final active = index == _selectedMetal;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: index == _metals.length - 1 ? 0 : OrnivaSpacing.sm,
                    ),
                    child: OrnivaScaleTap(
                      onTap: () => setState(() => _selectedMetal = index),
                      child: AnimatedContainer(
                        duration: OrnivaMotion.quick,
                        padding: const EdgeInsets.symmetric(
                          vertical: OrnivaSpacing.md,
                          horizontal: OrnivaSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: active ? ext.goldTint : ext.cardSurface,
                          borderRadius: OrnivaRadius.input,
                          border: Border.all(
                            color: active ? ext.goldAccent : ext.hairlineBorder,
                            width: active
                                ? OrnivaBorder.medium
                                : OrnivaBorder.hairline,
                          ),
                        ),
                        child: Column(
                          children: <Widget>[
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: item.swatch,
                                border: Border.all(
                                  color: Colors.black12,
                                  width: 0.6,
                                ),
                              ),
                            ),
                            const SizedBox(height: OrnivaSpacing.xs),
                            Text(
                              item.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.textTheme.labelSmall?.copyWith(
                                color: context.colorScheme.onSurface,
                                letterSpacing: 0.1,
                              ),
                            ),
                            Text(
                              item.purity,
                              style: context.textTheme.bodySmall?.copyWith(
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: OrnivaSpacing.xl),

            // Gemstone selector
            Text(
              '03 • HERITAGE GEMSTONE',
              style: OrnivaTypography.overline(color: ext.goldText),
            ),
            const SizedBox(height: OrnivaSpacing.sm),
            Wrap(
              spacing: OrnivaSpacing.sm,
              runSpacing: OrnivaSpacing.sm,
              children: List<Widget>.generate(_stones.length, (index) {
                final item = _stones[index];
                final active = index == _selectedStone;
                return OrnivaScaleTap(
                  onTap: () => setState(() => _selectedStone = index),
                  child: AnimatedContainer(
                    duration: OrnivaMotion.quick,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: active ? ext.goldTint : ext.cardSurface,
                      borderRadius: OrnivaRadius.chip,
                      border: Border.all(
                        color: active ? ext.goldAccent : ext.hairlineBorder,
                        width: active
                            ? OrnivaBorder.medium
                            : OrnivaBorder.hairline,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: item.swatch,
                            border: Border.all(
                              color: Colors.black12,
                              width: 0.6,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          item.name,
                          style: context.textTheme.labelMedium?.copyWith(
                            color: active
                                ? ext.goldText
                                : context.colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: OrnivaSpacing.xxl),
            OrnivaGoldButton(
              label: 'Save Design Concept',
              icon: OrnivaIcons.sparkle,
              onPressed: _saveConcept,
            ),
          ],
        ),
      ),
    );
  }
}
