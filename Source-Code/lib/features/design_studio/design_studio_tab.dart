import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/design_system.dart';
import '../../models/jewellery_item.dart';
import '../../models/jewellery_template.dart';
import '../../models/user_profile.dart';
import '../../widgets/orniva_design_canvas.dart';
import '../splash/splash_screen.dart';
import 'jewellery_templates_screen.dart';

/// Signature highlight feature of **ORNIVA**: **CREATE YOUR OWN JEWELLERY**.
///
/// Interactive bespoke design workspace supporting **Necklace**, **Earrings**,
/// **Rings**, **Bangles**, and **Anklets**, **20 editable layered vector
/// templates** (4 per type), live `CustomPainter` canvas preview, customizable
/// layers, artisan estimate calculation, and local persistence to Profile.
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
  late JewelleryTemplate _activeTemplate =
      OrnivaTemplates.forType(_currentType).first;
  int _selectedMetal = 0;
  int _selectedStone = 0;
  int _selectedStoneShade = 0;
  int _selectedStonePlacement = 0;
  int _selectedStoneSize = 1; // Classic
  int _selectedPattern = 0;
  int _selectedFinish = 0;
  bool _accentDrops = true;
  int _dropCount = 7;
  double _ornateness = 1.0;
  StudioBackdrop _backdrop = StudioBackdrop.velvet;

  String get _currentType => OrnivaTemplates.types[_selectedTypeIndex];
  List<JewelleryTemplate> get _currentTemplates =>
      OrnivaTemplates.forType(_currentType);

  int get _estimatedPriceInr {
    final typeMultiplier = switch (_currentType) {
      'Necklace' => 1.45,
      'Bangles' => 1.15,
      'Earrings' => 0.78,
      'Rings' => 0.72,
      'Anklets' => 0.65,
      _ => 1.0,
    };
    final raw = (OrnivaTemplates.metals[_selectedMetal].baseInr +
            OrnivaTemplates.stones[_selectedStone].addInr +
            OrnivaTemplates.stoneSizes[_selectedStoneSize].addInr +
            (_accentDrops ? _dropCount * 1800 : 0)) *
        typeMultiplier *
        _ornateness;
    return (raw / 500).round() * 500;
  }

  void _loadTemplate(JewelleryTemplate tpl) {
    final typeIdx = OrnivaTemplates.types.indexOf(tpl.jewelleryType);
    setState(() {
      if (typeIdx >= 0) _selectedTypeIndex = typeIdx;
      _activeTemplate = tpl;
      _selectedMetal = tpl.metalIndex;
      _selectedStone = tpl.stoneIndex;
      _selectedStoneShade = 0;
      _selectedPattern = tpl.patternIndex;
      _selectedFinish = tpl.finishIndex;
      _accentDrops = tpl.accentDrops;
      _dropCount = tpl.dropCount;
      _ornateness = tpl.ornateness;
    });
  }

  void _selectType(int index) {
    if (index == _selectedTypeIndex) return;
    _selectedTypeIndex = index;
    _loadTemplate(OrnivaTemplates.forType(_currentType).first);
  }

  Future<void> _openTemplatesGallery() async {
    final chosen = await Navigator.of(context).push<JewelleryTemplate>(
      ornivaSilkRoute<JewelleryTemplate>(
        JewelleryTemplatesScreen(initialType: _currentType),
      ),
    );
    if (chosen != null && mounted) {
      _loadTemplate(chosen);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Loaded "${chosen.name}" template into editor'),
            duration: const Duration(seconds: 2),
          ),
        );
    }
  }

  void _randomize() {
    final pool = _currentTemplates;
    setState(() {
      _activeTemplate = pool[_random.nextInt(pool.length)];
      _selectedMetal = _random.nextInt(OrnivaTemplates.metals.length);
      _selectedStone = _random.nextInt(OrnivaTemplates.stones.length);
      _selectedStoneShade =
          _random.nextInt(OrnivaTemplates.stones[_selectedStone].shades.length);
      _selectedStonePlacement =
          _random.nextInt(OrnivaTemplates.stonePlacements.length);
      _selectedStoneSize = _random.nextInt(OrnivaTemplates.stoneSizes.length);
      _selectedPattern = _random.nextInt(OrnivaTemplates.patterns.length);
      _selectedFinish = _random.nextInt(OrnivaTemplates.finishes.length);
      _accentDrops = _random.nextBool();
      _dropCount = 4 + _random.nextInt(8);
      _ornateness = 0.8 + _random.nextDouble() * 0.42;
    });
  }

  void _saveDesign() {
    final metal = OrnivaTemplates.metals[_selectedMetal];
    final stone = OrnivaTemplates.stones[_selectedStone];
    final design = CreatedDesign(
      id: 'dsn_${DateTime.now().microsecondsSinceEpoch}',
      silhouette: _currentType,
      metalName: metal.name,
      purity: metal.purity,
      stoneName: stone.name,
      templateName: _activeTemplate.name,
      finish: OrnivaTemplates.finishes[_selectedFinish],
      pattern: OrnivaTemplates.patterns[_selectedPattern],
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
    final metal = OrnivaTemplates.metals[_selectedMetal];
    final stone = OrnivaTemplates.stones[_selectedStone];
    final activeShade =
        stone.shades[_selectedStoneShade.clamp(0, stone.shades.length - 1)];
    final activePlacement =
        OrnivaTemplates.stonePlacements[_selectedStonePlacement];
    final activeSize = OrnivaTemplates.stoneSizes[_selectedStoneSize];
    final displayTitle = _nameController.text.trim().isNotEmpty
        ? _nameController.text.trim()
        : '${metal.name} ${_activeTemplate.name}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('DESIGN STUDIO'),
        actions: <Widget>[
          IconButton(
            icon: Icon(Icons.dashboard_customize_outlined, color: ext.goldText),
            tooltip: 'Browse all templates',
            onPressed: _openTemplatesGallery,
          ),
          IconButton(
            icon: Icon(OrnivaIcons.sparkle, color: ext.goldText),
            tooltip: 'Surprise me',
            onPressed: _randomize,
          ),
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: ext.secondaryText),
            tooltip: 'Reset template',
            onPressed: () => _loadTemplate(_activeTemplate),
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
              'Select an ornament type, pick from 20 editable vector templates, and shape every layered detail live.',
              style: context.textTheme.bodyMedium?.copyWith(height: 1.48),
            ),
            const SizedBox(height: OrnivaSpacing.lg),

            // 1. Live Interactive Drafting Canvas
            OrnivaDesignCanvas(
              jewelleryType: _currentType,
              templateIndex: _activeTemplate.variantIndex,
              metalColor: metal.swatch,
              metalHighlight: metal.highlight,
              metalShadow: metal.shadow,
              stoneColor: activeShade.color,
              stonePlacement: activePlacement,
              stoneScale: activeSize.scale,
              accentDrops: _accentDrops,
              dropCount: _dropCount,
              ornateness: _ornateness,
              finish: OrnivaTemplates.finishes[_selectedFinish],
              pattern: OrnivaTemplates.patterns[_selectedPattern],
              backdrop: _backdrop,
              title: displayTitle,
              subtitle:
                  '${metal.purity} ${metal.name} • ${stone.name} (${activeSize.label}) • $activePlacement',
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

            // Active editable vector layers bar
            const SizedBox(height: OrnivaSpacing.md),
            Wrap(
              spacing: OrnivaSpacing.xs + 2,
              runSpacing: OrnivaSpacing.xs + 2,
              children: _activeTemplate.layers
                  .map(
                    (layer) => OrnivaBadge(
                      label: layer,
                      icon: Icons.layers_outlined,
                      tone: OrnivaBadgeTone.neutral,
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: OrnivaSpacing.xl),

            // 2. Five Jewellery Types
            Text(
              '01 • JEWELLERY TYPE',
              style: OrnivaTypography.overline(color: ext.goldText),
            ),
            const SizedBox(height: OrnivaSpacing.sm),
            OrnivaChipGroup(
              items: OrnivaTemplates.types,
              selectedIndex: _selectedTypeIndex,
              onSelected: _selectType,
            ),
            const SizedBox(height: OrnivaSpacing.xl),

            // 3. Editable Vector Templates Carousel + Browse All Gallery link
            OrnivaSectionHeader(
              overline: '02 • Vector Templates',
              title: 'Editable $_currentType Templates',
              actionLabel: 'View All (${OrnivaTemplates.all.length})',
              onAction: _openTemplatesGallery,
            ),
            const SizedBox(height: OrnivaSpacing.sm),
            SizedBox(
              height: 170,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: _currentTemplates.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: OrnivaSpacing.md),
                itemBuilder: (context, i) {
                  final tpl = _currentTemplates[i];
                  final active = tpl.id == _activeTemplate.id;
                  return SizedBox(
                    width: 132,
                    child: OrnivaCard(
                      onTap: () => _loadTemplate(tpl),
                      padding: const EdgeInsets.all(OrnivaSpacing.xs + 2),
                      backgroundColor: active ? ext.goldTint : ext.cardSurface,
                      borderColor:
                          active ? ext.goldAccent : ext.hairlineBorder,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(
                            child: OrnivaDesignCanvas(
                              jewelleryType: tpl.jewelleryType,
                              templateIndex: tpl.variantIndex,
                              metalColor:
                                  OrnivaTemplates.metals[tpl.metalIndex].swatch,
                              metalHighlight: OrnivaTemplates
                                  .metals[tpl.metalIndex].highlight,
                              metalShadow:
                                  OrnivaTemplates.metals[tpl.metalIndex].shadow,
                              stoneColor:
                                  OrnivaTemplates.stones[tpl.stoneIndex].swatch,
                              accentDrops: tpl.accentDrops,
                              dropCount: tpl.dropCount,
                              ornateness: tpl.ornateness,
                              finish: OrnivaTemplates.finishes[tpl.finishIndex],
                              pattern:
                                  OrnivaTemplates.patterns[tpl.patternIndex],
                              backdrop: StudioBackdrop.velvet,
                              title: tpl.name,
                              subtitle: tpl.jewelleryType,
                              compact: true,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            tpl.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.labelSmall?.copyWith(
                              color: context.colorScheme.onSurface,
                              fontWeight:
                                  active ? FontWeight.w700 : FontWeight.w600,
                              letterSpacing: 0.1,
                            ),
                          ),
                          Text(
                            '${tpl.layers.length} layers',
                            style: context.textTheme.bodySmall?.copyWith(
                              fontSize: 9.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: OrnivaSpacing.xl),

            // 4. Metal Color Customization (Yellow, Rose, Silver, Antique, White Gold)
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    '03 • METAL COLOR',
                    style: OrnivaTypography.overline(color: ext.goldText),
                  ),
                ),
                Text(
                  '${metal.name} (${metal.purity})',
                  style: context.textTheme.bodySmall?.copyWith(
                    color: ext.goldText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: OrnivaSpacing.sm),
            Wrap(
              spacing: OrnivaSpacing.sm,
              runSpacing: OrnivaSpacing.sm,
              children: List<Widget>.generate(
                OrnivaTemplates.metals.length,
                (index) {
                  final item = OrnivaTemplates.metals[index];
                  final active = index == _selectedMetal;
                  return OrnivaScaleTap(
                    onTap: () => setState(() => _selectedMetal = index),
                    child: AnimatedContainer(
                      duration: OrnivaMotion.quick,
                      width: 102,
                      padding: const EdgeInsets.symmetric(
                        vertical: OrnivaSpacing.sm + 2,
                        horizontal: OrnivaSpacing.xs + 2,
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
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: <Color>[
                                  item.highlight,
                                  item.swatch,
                                  item.shadow,
                                ],
                              ),
                              border: Border.all(
                                color: active
                                    ? ext.goldAccent
                                    : Colors.black12,
                                width: active ? 1.2 : 0.7,
                              ),
                            ),
                          ),
                          const SizedBox(height: OrnivaSpacing.xs),
                          Text(
                            item.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: context.textTheme.labelSmall?.copyWith(
                              color: context.colorScheme.onSurface,
                              letterSpacing: 0.1,
                              fontSize: 10,
                            ),
                          ),
                          Text(
                            item.purity,
                            style: context.textTheme.bodySmall?.copyWith(
                              fontSize: 9.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: OrnivaSpacing.xl),

            // 5. Gemstone Customization (Ruby, Emerald, Sapphire, Pearl, Diamond)
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    '04 • GEMSTONE CUSTOMIZATION',
                    style: OrnivaTypography.overline(color: ext.goldText),
                  ),
                ),
                Text(
                  '${stone.name} • ${activeSize.label}',
                  style: context.textTheme.bodySmall?.copyWith(
                    color: ext.goldText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: OrnivaSpacing.sm),
            Wrap(
              spacing: OrnivaSpacing.sm,
              runSpacing: OrnivaSpacing.sm,
              children: List<Widget>.generate(
                OrnivaTemplates.stones.length,
                (index) {
                  final item = OrnivaTemplates.stones[index];
                  final active = index == _selectedStone;
                  return OrnivaScaleTap(
                    onTap: () => setState(() {
                      _selectedStone = index;
                      _selectedStoneShade = 0;
                    }),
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
                            width: 13,
                            height: 13,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: item.swatch,
                              border: Border.all(
                                color: Colors.black26,
                                width: 0.7,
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
                },
              ),
            ),
            const SizedBox(height: OrnivaSpacing.md),

            // Gemstone colour shade selector
            Text(
              'GEM COLOUR SHADE',
              style: OrnivaTypography.hallmark(color: ext.mutedText),
            ),
            const SizedBox(height: OrnivaSpacing.xs + 2),
            Wrap(
              spacing: OrnivaSpacing.sm,
              runSpacing: OrnivaSpacing.sm,
              children: List<Widget>.generate(
                stone.shades.length,
                (idx) {
                  final shade = stone.shades[idx];
                  final active = idx == _selectedStoneShade;
                  return OrnivaScaleTap(
                    onTap: () => setState(() => _selectedStoneShade = idx),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 6,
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
                            width: 11,
                            height: 11,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: shade.color,
                              border: Border.all(
                                color: Colors.black26,
                                width: 0.6,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            shade.label,
                            style: context.textTheme.labelSmall?.copyWith(
                              color: active
                                  ? ext.goldText
                                  : context.colorScheme.onSurface,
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
            const SizedBox(height: OrnivaSpacing.md),

            // Gemstone placement selector
            Text(
              'PLACEMENT',
              style: OrnivaTypography.hallmark(color: ext.mutedText),
            ),
            const SizedBox(height: OrnivaSpacing.xs + 2),
            OrnivaChipGroup(
              items: OrnivaTemplates.stonePlacements,
              selectedIndex: _selectedStonePlacement,
              onSelected: (idx) =>
                  setState(() => _selectedStonePlacement = idx),
            ),
            const SizedBox(height: OrnivaSpacing.md),

            // Supported gemstone sizes selector
            Text(
              'GEMSTONE SIZE',
              style: OrnivaTypography.hallmark(color: ext.mutedText),
            ),
            const SizedBox(height: OrnivaSpacing.xs + 2),
            OrnivaChipGroup(
              items: OrnivaTemplates.stoneSizes.map((s) => s.label).toList(),
              selectedIndex: _selectedStoneSize,
              onSelected: (idx) => setState(() => _selectedStoneSize = idx),
            ),
            const SizedBox(height: OrnivaSpacing.xl),

            Text(
              '05 • MOTIF PATTERN & FINISH',
              style: OrnivaTypography.overline(color: ext.goldText),
            ),
            const SizedBox(height: OrnivaSpacing.sm),
            OrnivaChipGroup(
              items: OrnivaTemplates.patterns,
              selectedIndex: _selectedPattern,
              onSelected: (index) => setState(() => _selectedPattern = index),
            ),
            const SizedBox(height: OrnivaSpacing.sm),
            OrnivaChipGroup(
              items: OrnivaTemplates.finishes,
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
