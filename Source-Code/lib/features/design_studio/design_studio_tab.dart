import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/design_system.dart';
import '../../models/jewellery_item.dart';
import '../../models/user_profile.dart';
import '../../widgets/orniva_design_canvas.dart';

class _StudioTemplate {
  const _StudioTemplate({
    required this.name,
    required this.subtitle,
    required this.metalIndex,
    required this.stoneIndex,
    required this.patternIndex,
    required this.finishIndex,
    required this.accentDrops,
    required this.dropCount,
    required this.ornateness,
  });

  final String name;
  final String subtitle;
  final int metalIndex;
  final int stoneIndex;
  final int patternIndex;
  final int finishIndex;
  final bool accentDrops;
  final int dropCount;
  final double ornateness;
}

/// Signature highlight feature of **ORNIVA**: **CREATE YOUR OWN JEWELLERY**.
///
/// Interactive bespoke design workspace supporting **Necklace**, **Earrings**,
/// **Rings**, **Bangles**, and **Anklets**, 15 editable heirloom templates,
/// live vector canvas preview, metal/stone/pattern/finish controls, custom
/// naming, artisan estimate calculation, and local persistence to Profile.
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
  final TextEditingController _nameController = TextEditingController();
  final math.Random _random = math.Random();

  int _selectedTypeIndex = 0;
  int _selectedTemplateIndex = 0;
  int _selectedMetal = 0;
  int _selectedStone = 0;
  int _selectedPattern = 0;
  int _selectedFinish = 0;
  bool _accentDrops = true;
  int _dropCount = 7;
  double _ornateness = 1.0;
  StudioBackdrop _backdrop = StudioBackdrop.velvet;

  static const List<String> _jewelleryTypes = <String>[
    'Necklace',
    'Earrings',
    'Rings',
    'Bangles',
    'Anklets',
  ];

  static const Map<String, List<_StudioTemplate>> _templates =
      <String, List<_StudioTemplate>>{
    'Necklace': <_StudioTemplate>[
      _StudioTemplate(
        name: 'Royal Choker',
        subtitle: 'Jaipur Kundan collar',
        metalIndex: 0,
        stoneIndex: 0,
        patternIndex: 1,
        finishIndex: 0,
        accentDrops: true,
        dropCount: 7,
        ornateness: 1.05,
      ),
      _StudioTemplate(
        name: 'Temple Haar',
        subtitle: 'Sculpted bridal drop',
        metalIndex: 1,
        stoneIndex: 1,
        patternIndex: 0,
        finishIndex: 2,
        accentDrops: true,
        dropCount: 9,
        ornateness: 1.18,
      ),
      _StudioTemplate(
        name: 'Crescent Hansli',
        subtitle: 'Minimalist court torque',
        metalIndex: 3,
        stoneIndex: 2,
        patternIndex: 2,
        finishIndex: 1,
        accentDrops: false,
        dropCount: 5,
        ornateness: 0.94,
      ),
    ],
    'Earrings': <_StudioTemplate>[
      _StudioTemplate(
        name: 'Bell Jhumka',
        subtitle: 'Dogra filigree dome',
        metalIndex: 0,
        stoneIndex: 1,
        patternIndex: 0,
        finishIndex: 0,
        accentDrops: true,
        dropCount: 6,
        ornateness: 1.0,
      ),
      _StudioTemplate(
        name: 'Chandbali Drop',
        subtitle: 'Crescent pearl halo',
        metalIndex: 2,
        stoneIndex: 0,
        patternIndex: 2,
        finishIndex: 0,
        accentDrops: true,
        dropCount: 8,
        ornateness: 1.1,
      ),
      _StudioTemplate(
        name: 'Lotus Stud',
        subtitle: 'Compact heirloom drop',
        metalIndex: 1,
        stoneIndex: 2,
        patternIndex: 3,
        finishIndex: 1,
        accentDrops: false,
        dropCount: 4,
        ornateness: 0.88,
      ),
    ],
    'Rings': <_StudioTemplate>[
      _StudioTemplate(
        name: 'Mughal Octagon',
        subtitle: 'Table-cut royal crown',
        metalIndex: 0,
        stoneIndex: 2,
        patternIndex: 1,
        finishIndex: 0,
        accentDrops: false,
        dropCount: 6,
        ornateness: 1.05,
      ),
      _StudioTemplate(
        name: 'Polki Halo',
        subtitle: 'Seed pearl statement',
        metalIndex: 0,
        stoneIndex: 0,
        patternIndex: 0,
        finishIndex: 1,
        accentDrops: true,
        dropCount: 10,
        ornateness: 1.12,
      ),
      _StudioTemplate(
        name: 'Navratna Band',
        subtitle: 'Sculpted daily ring',
        metalIndex: 2,
        stoneIndex: 1,
        patternIndex: 3,
        finishIndex: 2,
        accentDrops: true,
        dropCount: 8,
        ornateness: 0.90,
      ),
    ],
    'Bangles': <_StudioTemplate>[
      _StudioTemplate(
        name: 'Carved Kada',
        subtitle: 'Antique floral cuff',
        metalIndex: 3,
        stoneIndex: 1,
        patternIndex: 0,
        finishIndex: 2,
        accentDrops: true,
        dropCount: 8,
        ornateness: 1.06,
      ),
      _StudioTemplate(
        name: 'Pearl Stack',
        subtitle: 'Paired festive duo',
        metalIndex: 0,
        stoneIndex: 0,
        patternIndex: 3,
        finishIndex: 0,
        accentDrops: true,
        dropCount: 10,
        ornateness: 0.96,
      ),
      _StudioTemplate(
        name: 'Filigree Cuff',
        subtitle: 'Light diamond-cut arc',
        metalIndex: 1,
        stoneIndex: 2,
        patternIndex: 1,
        finishIndex: 1,
        accentDrops: false,
        dropCount: 6,
        ornateness: 0.92,
      ),
    ],
    'Anklets': <_StudioTemplate>[
      _StudioTemplate(
        name: 'Repoussé Payal',
        subtitle: 'Sculpted floral drape',
        metalIndex: 4,
        stoneIndex: 1,
        patternIndex: 0,
        finishIndex: 2,
        accentDrops: true,
        dropCount: 9,
        ornateness: 1.05,
      ),
      _StudioTemplate(
        name: 'Ghungroo Chain',
        subtitle: 'Melodic bridal bells',
        metalIndex: 0,
        stoneIndex: 4,
        patternIndex: 2,
        finishIndex: 0,
        accentDrops: true,
        dropCount: 11,
        ornateness: 1.12,
      ),
      _StudioTemplate(
        name: 'Lotus Kada',
        subtitle: 'Minimal festive band',
        metalIndex: 1,
        stoneIndex: 3,
        patternIndex: 3,
        finishIndex: 1,
        accentDrops: false,
        dropCount: 5,
        ornateness: 0.88,
      ),
    ],
  };

  static const List<({String name, String purity, Color swatch, int baseInr})>
      _metals =
      <({String name, String purity, Color swatch, int baseInr})>[
    (
      name: 'Champagne',
      purity: '22K',
      swatch: OrnivaColors.champagneGold,
      baseInr: 145000,
    ),
    (
      name: 'Yellow Gold',
      purity: '22K',
      swatch: Color(0xFFD9AE48),
      baseInr: 142000,
    ),
    (
      name: 'Rose Gold',
      purity: '18K',
      swatch: Color(0xFFC99B8A),
      baseInr: 118000,
    ),
    (
      name: 'Antique',
      purity: '22K',
      swatch: OrnivaColors.antiqueGold,
      baseInr: 156000,
    ),
    (
      name: 'Silver Wash',
      purity: '925',
      swatch: Color(0xFFC2BEB7),
      baseInr: 48000,
    ),
  ];

  static const List<({String name, Color swatch, int addInr})> _stones =
      <({String name, Color swatch, int addInr})>[
    (name: 'Uncut Polki', swatch: Color(0xFFF6F1E7), addInr: 48000),
    (name: 'Ruby', swatch: OrnivaColors.rubyError, addInr: 36000),
    (name: 'Emerald', swatch: OrnivaColors.emeraldSuccess, addInr: 42000),
    (name: 'Sapphire', swatch: OrnivaColors.sapphireInfo, addInr: 44000),
    (name: 'Pearl', swatch: Color(0xFFEAE2D4), addInr: 22000),
  ];

  static const List<String> _patterns = <String>[
    'Floral',
    'Geometric',
    'Peacock',
    'Minimal',
  ];

  static const List<String> _finishes = <String>[
    'High Polish',
    'Matte Brushed',
    'Antique Patina',
  ];

  String get _currentType => _jewelleryTypes[_selectedTypeIndex];
  List<_StudioTemplate> get _currentTemplates => _templates[_currentType]!;
  _StudioTemplate get _activeTemplate =>
      _currentTemplates[_selectedTemplateIndex];

  int get _estimatedPriceInr {
    final typeMultiplier = switch (_currentType) {
      'Necklace' => 1.45,
      'Bangles' => 1.15,
      'Earrings' => 0.78,
      'Rings' => 0.72,
      'Anklets' => 0.65,
      _ => 1.0,
    };
    final raw = (_metals[_selectedMetal].baseInr +
            _stones[_selectedStone].addInr +
            (_accentDrops ? _dropCount * 1800 : 0)) *
        typeMultiplier *
        _ornateness;
    return (raw / 500).round() * 500;
  }

  void _applyTemplate(int index) {
    final tpl = _currentTemplates[index];
    setState(() {
      _selectedTemplateIndex = index;
      _selectedMetal = tpl.metalIndex;
      _selectedStone = tpl.stoneIndex;
      _selectedPattern = tpl.patternIndex;
      _selectedFinish = tpl.finishIndex;
      _accentDrops = tpl.accentDrops;
      _dropCount = tpl.dropCount;
      _ornateness = tpl.ornateness;
    });
  }

  void _selectType(int index) {
    if (index == _selectedTypeIndex) return;
    setState(() {
      _selectedTypeIndex = index;
      _selectedTemplateIndex = 0;
    });
    _applyTemplate(0);
  }

  void _randomize() {
    setState(() {
      _selectedTemplateIndex = _random.nextInt(_currentTemplates.length);
      _selectedMetal = _random.nextInt(_metals.length);
      _selectedStone = _random.nextInt(_stones.length);
      _selectedPattern = _random.nextInt(_patterns.length);
      _selectedFinish = _random.nextInt(_finishes.length);
      _accentDrops = _random.nextBool();
      _dropCount = 4 + _random.nextInt(8);
      _ornateness = 0.8 + _random.nextDouble() * 0.42;
    });
  }

  void _saveDesign() {
    final metal = _metals[_selectedMetal];
    final stone = _stones[_selectedStone];
    final design = CreatedDesign(
      id: 'dsn_${DateTime.now().microsecondsSinceEpoch}',
      silhouette: _currentType,
      metalName: metal.name,
      purity: metal.purity,
      stoneName: stone.name,
      templateName: _activeTemplate.name,
      finish: _finishes[_selectedFinish],
      pattern: _patterns[_selectedPattern],
      customName: _nameController.text.trim(),
      estimatedPriceInr: _estimatedPriceInr,
      hasPearlDrops: _accentDrops,
      createdAtIso: DateTime.now().toIso8601String(),
    );
    widget.onSaveDesign?.call(design);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Saved "${design.title}" to your Profile'),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final metal = _metals[_selectedMetal];
    final stone = _stones[_selectedStone];
    final displayTitle = _nameController.text.trim().isNotEmpty
        ? _nameController.text.trim()
        : '${metal.name} ${_activeTemplate.name}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('DESIGN STUDIO'),
        actions: <Widget>[
          IconButton(
            icon: Icon(OrnivaIcons.sparkle, color: ext.goldText),
            tooltip: 'Surprise me',
            onPressed: _randomize,
          ),
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: ext.secondaryText),
            tooltip: 'Reset template',
            onPressed: () => _applyTemplate(_selectedTemplateIndex),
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
            // Signature highlight header
            const OrnivaBadge(
              label: 'ORNIVA SIGNATURE ATELIER',
              icon: OrnivaIcons.royal,
            ),
            const SizedBox(height: OrnivaSpacing.xs + 2),
            Text(
              'Create Your Own Jewellery',
              style: context.textTheme.displaySmall?.copyWith(fontSize: 30),
            ),
            const SizedBox(height: 4),
            Text(
              'Select an ornament type, edit heirloom templates, and shape every golden detail live.',
              style: context.textTheme.bodyMedium?.copyWith(height: 1.48),
            ),
            const SizedBox(height: OrnivaSpacing.lg),

            // 1. Live Interactive Drafting Canvas
            OrnivaDesignCanvas(
              jewelleryType: _currentType,
              templateIndex: _selectedTemplateIndex,
              metalColor: metal.swatch,
              stoneColor: stone.swatch,
              accentDrops: _accentDrops,
              dropCount: _dropCount,
              ornateness: _ornateness,
              finish: _finishes[_selectedFinish],
              pattern: _patterns[_selectedPattern],
              backdrop: _backdrop,
              title: displayTitle,
              subtitle:
                  '${metal.purity} ${metal.name} • ${stone.name} • ${_finishes[_selectedFinish]}',
            ),
            const SizedBox(height: OrnivaSpacing.sm),

            // Backdrop switcher + Surprise button
            Row(
              children: <Widget>[
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: StudioBackdrop.values.map((b) {
                        final active = b == _backdrop;
                        return Padding(
                          padding: const EdgeInsets.only(
                            right: OrnivaSpacing.xs + 2,
                          ),
                          child: OrnivaScaleTap(
                            onTap: () => setState(() => _backdrop = b),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: active ? ext.goldTint : ext.cardSurface,
                                borderRadius: OrnivaRadius.chip,
                                border: Border.all(
                                  color: active
                                      ? ext.goldAccent
                                      : ext.hairlineBorder,
                                  width: OrnivaBorder.hairline,
                                ),
                              ),
                              child: Text(
                                b.label.toUpperCase(),
                                style: OrnivaTypography.hallmark(
                                  color: active ? ext.goldText : ext.mutedText,
                                ).copyWith(fontSize: 8.8),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                OrnivaTextButton(
                  label: 'Surprise Me',
                  trailingIcon: OrnivaIcons.sparkle,
                  onPressed: _randomize,
                ),
              ],
            ),
            const SizedBox(height: OrnivaSpacing.xl),

            // 2. Five Jewellery Types
            Text(
              '01 • JEWELLERY TYPE',
              style: OrnivaTypography.overline(color: ext.goldText),
            ),
            const SizedBox(height: OrnivaSpacing.sm),
            OrnivaChipGroup(
              items: _jewelleryTypes,
              selectedIndex: _selectedTypeIndex,
              onSelected: _selectType,
            ),
            const SizedBox(height: OrnivaSpacing.xl),

            // 3. Editable Heritage Templates
            Text(
              '02 • EDITABLE TEMPLATE',
              style: OrnivaTypography.overline(color: ext.goldText),
            ),
            const SizedBox(height: OrnivaSpacing.sm),
            Row(
              children: List<Widget>.generate(_currentTemplates.length, (i) {
                final tpl = _currentTemplates[i];
                final active = i == _selectedTemplateIndex;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: i == _currentTemplates.length - 1
                          ? 0
                          : OrnivaSpacing.sm,
                    ),
                    child: OrnivaCard(
                      onTap: () => _applyTemplate(i),
                      padding: const EdgeInsets.symmetric(
                        horizontal: OrnivaSpacing.sm,
                        vertical: OrnivaSpacing.md,
                      ),
                      backgroundColor: active ? ext.goldTint : ext.cardSurface,
                      borderColor:
                          active ? ext.goldAccent : ext.hairlineBorder,
                      child: Column(
                        children: <Widget>[
                          Text(
                            tpl.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: context.textTheme.labelSmall?.copyWith(
                              color: context.colorScheme.onSurface,
                              fontWeight:
                                  active ? FontWeight.w700 : FontWeight.w600,
                              letterSpacing: 0.1,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            tpl.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: context.textTheme.bodySmall?.copyWith(
                              fontSize: 9.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: OrnivaSpacing.xl),

            // 4. Metal Tone
            Text(
              '03 • METAL TONE',
              style: OrnivaTypography.overline(color: ext.goldText),
            ),
            const SizedBox(height: OrnivaSpacing.sm),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: List<Widget>.generate(_metals.length, (index) {
                  final item = _metals[index];
                  final active = index == _selectedMetal;
                  return Padding(
                    padding: const EdgeInsets.only(right: OrnivaSpacing.sm),
                    child: OrnivaScaleTap(
                      onTap: () => setState(() => _selectedMetal = index),
                      child: AnimatedContainer(
                        duration: OrnivaMotion.quick,
                        width: 82,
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
                                  width: 0.7,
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
                                fontSize: 10,
                              ),
                            ),
                            Text(
                              item.purity,
                              style: context.textTheme.bodySmall?.copyWith(
                                fontSize: 9.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: OrnivaSpacing.xl),

            // 5. Gemstone & Pattern
            Text(
              '04 • GEMSTONE',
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
                      horizontal: 13,
                      vertical: 9,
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
                        const SizedBox(width: 7),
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
            const SizedBox(height: OrnivaSpacing.xl),

            Text(
              '05 • MOTIF PATTERN & FINISH',
              style: OrnivaTypography.overline(color: ext.goldText),
            ),
            const SizedBox(height: OrnivaSpacing.sm),
            OrnivaChipGroup(
              items: _patterns,
              selectedIndex: _selectedPattern,
              onSelected: (index) => setState(() => _selectedPattern = index),
            ),
            const SizedBox(height: OrnivaSpacing.sm),
            OrnivaChipGroup(
              items: _finishes,
              selectedIndex: _selectedFinish,
              onSelected: (index) => setState(() => _selectedFinish = index),
            ),
            const SizedBox(height: OrnivaSpacing.xl),

            // 6. Sliders & Pearl Drop Toggle
            OrnivaCard(
              padding: OrnivaSpacing.cardPaddingLarge,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        'Accent Pearl Drops',
                        style: context.textTheme.titleSmall,
                      ),
                      Switch(
                        value: _accentDrops,
                        onChanged: (val) => setState(() => _accentDrops = val),
                      ),
                    ],
                  ),
                  const SizedBox(height: OrnivaSpacing.xs),
                  Text(
                    'ORNATENESS SCALE (${(_ornateness * 100).round()}%)',
                    style: OrnivaTypography.hallmark(color: ext.goldText),
                  ),
                  Slider(
                    value: _ornateness,
                    min: 0.78,
                    max: 1.25,
                    activeColor: ext.goldAccent,
                    onChanged: (val) => setState(() => _ornateness = val),
                  ),
                  if (_accentDrops) ...<Widget>[
                    Text(
                      'GEM / PEARL DENSITY ($_dropCount)',
                      style: OrnivaTypography.hallmark(color: ext.goldText),
                    ),
                    Slider(
                      value: _dropCount.toDouble(),
                      min: 4,
                      max: 12,
                      divisions: 8,
                      activeColor: ext.goldAccent,
                      onChanged: (val) =>
                          setState(() => _dropCount = val.round()),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: OrnivaSpacing.xl),

            // 7. Custom Engraving / Design Name
            OrnivaTextField(
              controller: _nameController,
              label: 'Design Title / Engraving',
              hintText: 'e.g. Ananya Bridal Choker',
              prefixIcon: OrnivaIcons.heirloom,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: OrnivaSpacing.xl),

            // 8. Live Estimate & Save CTA
            OrnivaCard(
              gradient: ext.heroGradient,
              elevated: true,
              borderColor: ext.goldAccent.withValues(alpha: 0.45),
              padding: OrnivaSpacing.cardPaddingLarge,
              child: Column(
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'ESTIMATED ARTISAN VALUE',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: OrnivaTypography.hallmark(
                                color: ext.goldText,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              OrnivaCatalogue.formatInr(_estimatedPriceInr),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: OrnivaTypography.priceTag(
                                fontSize: 28,
                                color: context.colorScheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: OrnivaSpacing.sm),
                      OrnivaBadge(label: '${metal.purity} ${metal.name}'),
                    ],
                  ),
                  const SizedBox(height: OrnivaSpacing.lg),
                  OrnivaGoldButton(
                    label: 'Save Design to Profile',
                    icon: OrnivaIcons.sparkle,
                    onPressed: _saveDesign,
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
