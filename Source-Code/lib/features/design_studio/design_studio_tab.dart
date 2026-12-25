import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/design_system.dart';
import '../../core/utils/orniva_design_exporter.dart';
import '../../models/jewellery_item.dart';
import '../../models/jewellery_template.dart';
import '../../models/user_profile.dart';
import '../../widgets/orniva_design_canvas.dart';
import '../splash/splash_screen.dart';
import 'jewellery_templates_screen.dart';

/// Immutable snapshot of all editable fields in the Interactive Design Editor.
///
/// Used to power multi-step **Undo**, **Redo**, **Reset**, **Save**, and
/// **Cancel** (discard unsaved edits back to the saved baseline).
@immutable
class _EditorSnapshot {
  const _EditorSnapshot({
    required this.typeIndex,
    required this.template,
    required this.metalIndex,
    required this.enamelIndex,
    required this.stoneIndex,
    required this.stoneShadeIndex,
    required this.stonePlacementIndex,
    required this.stoneSizeIndex,
    required this.patternIndex,
    required this.finishIndex,
    required this.accentDrops,
    required this.dropCount,
    required this.filigreeTrim,
    required this.kundanBeads,
    required this.ornateness,
    required this.backdrop,
    required this.customName,
  });

  final int typeIndex;
  final JewelleryTemplate template;
  final int metalIndex;
  final int enamelIndex;
  final int stoneIndex;
  final int stoneShadeIndex;
  final int stonePlacementIndex;
  final int stoneSizeIndex;
  final int patternIndex;
  final int finishIndex;
  final bool accentDrops;
  final int dropCount;
  final bool filigreeTrim;
  final bool kundanBeads;
  final double ornateness;
  final StudioBackdrop backdrop;
  final String customName;

  factory _EditorSnapshot.fromTemplate(
    JewelleryTemplate tpl, {
    StudioBackdrop backdrop = StudioBackdrop.velvet,
    String customName = '',
  }) {
    final typeIdx = OrnivaTemplates.types.indexOf(tpl.jewelleryType);
    return _EditorSnapshot(
      typeIndex: typeIdx >= 0 ? typeIdx : 0,
      template: tpl,
      metalIndex: tpl.metalIndex,
      enamelIndex: 0,
      stoneIndex: tpl.stoneIndex,
      stoneShadeIndex: 0,
      stonePlacementIndex: 0,
      stoneSizeIndex: 1, // Classic
      patternIndex: tpl.patternIndex,
      finishIndex: tpl.finishIndex,
      accentDrops: tpl.accentDrops,
      dropCount: tpl.dropCount,
      filigreeTrim: false,
      kundanBeads: true,
      ornateness: tpl.ornateness,
      backdrop: backdrop,
      customName: customName,
    );
  }

  _EditorSnapshot copyWith({
    int? typeIndex,
    JewelleryTemplate? template,
    int? metalIndex,
    int? enamelIndex,
    int? stoneIndex,
    int? stoneShadeIndex,
    int? stonePlacementIndex,
    int? stoneSizeIndex,
    int? patternIndex,
    int? finishIndex,
    bool? accentDrops,
    int? dropCount,
    bool? filigreeTrim,
    bool? kundanBeads,
    double? ornateness,
    StudioBackdrop? backdrop,
    String? customName,
  }) {
    return _EditorSnapshot(
      typeIndex: typeIndex ?? this.typeIndex,
      template: template ?? this.template,
      metalIndex: metalIndex ?? this.metalIndex,
      enamelIndex: enamelIndex ?? this.enamelIndex,
      stoneIndex: stoneIndex ?? this.stoneIndex,
      stoneShadeIndex: stoneShadeIndex ?? this.stoneShadeIndex,
      stonePlacementIndex: stonePlacementIndex ?? this.stonePlacementIndex,
      stoneSizeIndex: stoneSizeIndex ?? this.stoneSizeIndex,
      patternIndex: patternIndex ?? this.patternIndex,
      finishIndex: finishIndex ?? this.finishIndex,
      accentDrops: accentDrops ?? this.accentDrops,
      dropCount: dropCount ?? this.dropCount,
      filigreeTrim: filigreeTrim ?? this.filigreeTrim,
      kundanBeads: kundanBeads ?? this.kundanBeads,
      ornateness: ornateness ?? this.ornateness,
      backdrop: backdrop ?? this.backdrop,
      customName: customName ?? this.customName,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is _EditorSnapshot &&
        other.typeIndex == typeIndex &&
        other.template.id == template.id &&
        other.metalIndex == metalIndex &&
        other.enamelIndex == enamelIndex &&
        other.stoneIndex == stoneIndex &&
        other.stoneShadeIndex == stoneShadeIndex &&
        other.stonePlacementIndex == stonePlacementIndex &&
        other.stoneSizeIndex == stoneSizeIndex &&
        other.patternIndex == patternIndex &&
        other.finishIndex == finishIndex &&
        other.accentDrops == accentDrops &&
        other.dropCount == dropCount &&
        other.filigreeTrim == filigreeTrim &&
        other.kundanBeads == kundanBeads &&
        (other.ornateness - ornateness).abs() < 0.001 &&
        other.backdrop == backdrop &&
        other.customName == customName;
  }

  @override
  int get hashCode => Object.hash(
        typeIndex,
        template.id,
        metalIndex,
        enamelIndex,
        stoneIndex,
        stoneShadeIndex,
        stonePlacementIndex,
        stoneSizeIndex,
        patternIndex,
        finishIndex,
        accentDrops,
        dropCount,
        filigreeTrim,
        kundanBeads,
        (ornateness * 1000).round(),
        backdrop,
        customName,
      );
}

/// Signature highlight feature of **ORNIVA**: **CREATE YOUR OWN JEWELLERY**.
///
/// Full interactive editing workspace supporting **Necklace**, **Earrings**,
/// **Rings**, **Bangles**, and **Anklets**, **20 editable layered vector
/// templates**, live metal/enamel colour customization, gemstones (shade,
/// placement, size), decorative elements (pearl drops, filigree halo trim,
/// kundan granulation beads), patterns, finishes, **Undo / Redo**, **Reset**,
/// **Save**, and **Cancel**.
class DesignStudioTab extends StatefulWidget {
  const DesignStudioTab({
    super.key,
    this.onSaveDesign,
    this.onOpenMyDesigns,
    this.myDesignsCount = 0,
    this.designToEdit,
    this.editRequestId = 0,
  });

  final ValueChanged<CreatedDesign>? onSaveDesign;
  final VoidCallback? onOpenMyDesigns;
  final int myDesignsCount;
  final CreatedDesign? designToEdit;
  final int editRequestId;

  @override
  State<DesignStudioTab> createState() => _DesignStudioTabState();
}

class _DesignStudioTabState extends State<DesignStudioTab> {
  static const int _maxHistory = 40;

  final GlobalKey _canvasBoundaryKey = GlobalKey();
  final TextEditingController _nameController = TextEditingController();
  final math.Random _random = math.Random();

  late _EditorSnapshot _state = _EditorSnapshot.fromTemplate(
    OrnivaTemplates.forType(OrnivaTemplates.types.first).first,
  );
  late _EditorSnapshot _savedBaseline = _state;
  _EditorSnapshot? _dragStartSnapshot;
  final List<_EditorSnapshot> _undoStack = <_EditorSnapshot>[];
  final List<_EditorSnapshot> _redoStack = <_EditorSnapshot>[];
  String? _editingDesignId;
  bool _isExporting = false;

  @override
  void initState() {
    super.initState();
    if (widget.designToEdit != null) {
      _loadSavedDesign(widget.designToEdit!, notify: false);
    }
  }

  @override
  void didUpdateWidget(covariant DesignStudioTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.editRequestId != oldWidget.editRequestId &&
        widget.designToEdit != null) {
      _loadSavedDesign(widget.designToEdit!, notify: true);
    }
  }

  void _loadSavedDesign(CreatedDesign design, {required bool notify}) {
    final resolved = ResolvedDesignProps.fromDesign(design);
    final loaded = _EditorSnapshot(
      typeIndex: resolved.typeIndex,
      template: resolved.template,
      metalIndex: resolved.metalIndex,
      enamelIndex: resolved.enamelIndex,
      stoneIndex: resolved.stoneIndex,
      stoneShadeIndex: resolved.stoneShadeIndex,
      stonePlacementIndex: resolved.stonePlacementIndex,
      stoneSizeIndex: resolved.stoneSizeIndex,
      patternIndex: resolved.patternIndex,
      finishIndex: resolved.finishIndex,
      accentDrops: design.hasPearlDrops,
      dropCount: design.dropCount,
      filigreeTrim: design.filigreeTrim,
      kundanBeads: design.kundanBeads,
      ornateness: design.ornateness,
      backdrop: resolved.backdrop,
      customName: design.customName,
    );
    _editingDesignId = design.id;
    _state = loaded;
    _savedBaseline = loaded;
    _undoStack.clear();
    _redoStack.clear();
    _syncNameController(loaded.customName);
    if (notify) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _showToast('Opened "${design.title}" for editing');
      });
    }
  }

  void _startNewDesign() {
    final fresh = _EditorSnapshot.fromTemplate(
      OrnivaTemplates.forType(_currentType).first,
      backdrop: _state.backdrop,
    );
    setState(() {
      _editingDesignId = null;
      _state = fresh;
      _savedBaseline = fresh;
      _undoStack.clear();
      _redoStack.clear();
    });
    _syncNameController('');
    _showToast('Started a fresh design canvas');
  }

  String get _currentType => OrnivaTemplates.types[_state.typeIndex];
  List<JewelleryTemplate> get _currentTemplates =>
      OrnivaTemplates.forType(_currentType);
  bool get _hasUnsavedChanges => _state != _savedBaseline;
  bool get _canUndo => _undoStack.isNotEmpty;
  bool get _canRedo => _redoStack.isNotEmpty;

  int get _estimatedPriceInr {
    final typeMultiplier = switch (_currentType) {
      'Necklace' => 1.45,
      'Bangles' => 1.15,
      'Earrings' => 0.78,
      'Rings' => 0.72,
      'Anklets' => 0.65,
      _ => 1.0,
    };
    final raw = (OrnivaTemplates.metals[_state.metalIndex].baseInr +
            OrnivaTemplates.enamelAccents[_state.enamelIndex].addInr +
            OrnivaTemplates.stones[_state.stoneIndex].addInr +
            OrnivaTemplates.stoneSizes[_state.stoneSizeIndex].addInr +
            (_state.accentDrops ? _state.dropCount * 1800 : 0) +
            (_state.filigreeTrim ? 8500 : 0) +
            (_state.kundanBeads ? 4500 : 0)) *
        typeMultiplier *
        _state.ornateness;
    return (raw / 500).round() * 500;
  }

  void _syncNameController(String value) {
    if (_nameController.text != value) {
      _nameController.value = TextEditingValue(
        text: value,
        selection: TextSelection.collapsed(offset: value.length),
      );
    }
  }

  void _pushUndo(_EditorSnapshot previous) {
    _undoStack.add(previous);
    if (_undoStack.length > _maxHistory) {
      _undoStack.removeAt(0);
    }
    _redoStack.clear();
  }

  void _commit(_EditorSnapshot next) {
    if (next == _state) return;
    setState(() {
      _pushUndo(_state);
      _state = next;
    });
    _syncNameController(next.customName);
  }

  void _undo() {
    if (!_canUndo) return;
    setState(() {
      _redoStack.add(_state);
      _state = _undoStack.removeLast();
    });
    _syncNameController(_state.customName);
  }

  void _redo() {
    if (!_canRedo) return;
    setState(() {
      _undoStack.add(_state);
      _state = _redoStack.removeLast();
    });
    _syncNameController(_state.customName);
  }

  void _resetToTemplate() {
    final resetState = _EditorSnapshot.fromTemplate(
      _state.template,
      backdrop: _state.backdrop,
    );
    if (resetState == _state) {
      _showToast('Already at default template settings');
      return;
    }
    _commit(resetState);
    _showToast('Reset "${_state.template.name}" to defaults');
  }

  void _cancelChanges() {
    if (!_hasUnsavedChanges) {
      _showToast('No unsaved changes to discard');
      return;
    }
    final previous = _state;
    setState(() {
      _pushUndo(previous);
      _state = _savedBaseline;
    });
    _syncNameController(_state.customName);
    _showToast('Unsaved changes discarded');
  }

  void _loadTemplate(JewelleryTemplate tpl) {
    _commit(
      _EditorSnapshot.fromTemplate(
        tpl,
        backdrop: _state.backdrop,
      ),
    );
  }

  void _selectType(int index) {
    if (index == _state.typeIndex) return;
    final nextType = OrnivaTemplates.types[index];
    _loadTemplate(OrnivaTemplates.forType(nextType).first);
  }

  Future<void> _openTemplatesGallery() async {
    final chosen = await Navigator.of(context).push<JewelleryTemplate>(
      ornivaSilkRoute<JewelleryTemplate>(
        JewelleryTemplatesScreen(initialType: _currentType),
      ),
    );
    if (chosen != null && mounted) {
      _loadTemplate(chosen);
      _showToast('Loaded "${chosen.name}" template into editor');
    }
  }

  void _randomize() {
    final pool = _currentTemplates;
    final stoneIdx = _random.nextInt(OrnivaTemplates.stones.length);
    _commit(
      _EditorSnapshot(
        typeIndex: _state.typeIndex,
        template: pool[_random.nextInt(pool.length)],
        metalIndex: _random.nextInt(OrnivaTemplates.metals.length),
        enamelIndex: _random.nextInt(OrnivaTemplates.enamelAccents.length),
        stoneIndex: stoneIdx,
        stoneShadeIndex:
            _random.nextInt(OrnivaTemplates.stones[stoneIdx].shades.length),
        stonePlacementIndex:
            _random.nextInt(OrnivaTemplates.stonePlacements.length),
        stoneSizeIndex: _random.nextInt(OrnivaTemplates.stoneSizes.length),
        patternIndex: _random.nextInt(OrnivaTemplates.patterns.length),
        finishIndex: _random.nextInt(OrnivaTemplates.finishes.length),
        accentDrops: _random.nextBool(),
        dropCount: 4 + _random.nextInt(8),
        filigreeTrim: _random.nextBool(),
        kundanBeads: _random.nextBool(),
        ornateness: 0.8 + _random.nextDouble() * 0.42,
        backdrop: _state.backdrop,
        customName: _state.customName,
      ),
    );
  }

  void _saveDesign() {
    final metal = OrnivaTemplates.metals[_state.metalIndex];
    final enamel = OrnivaTemplates.enamelAccents[_state.enamelIndex];
    final stone = OrnivaTemplates.stones[_state.stoneIndex];
    final shade =
        stone.shades[_state.stoneShadeIndex.clamp(0, stone.shades.length - 1)];
    final placement =
        OrnivaTemplates.stonePlacements[_state.stonePlacementIndex];
    final size = OrnivaTemplates.stoneSizes[_state.stoneSizeIndex];
    final isUpdate = _editingDesignId != null;
    final design = CreatedDesign(
      id: _editingDesignId ?? 'dsn_${DateTime.now().microsecondsSinceEpoch}',
      silhouette: _currentType,
      metalName: metal.name,
      purity: metal.purity,
      stoneName: stone.name,
      templateId: _state.template.id,
      templateName: _state.template.name,
      enamelName: enamel.name,
      stoneShadeLabel: shade.label,
      stonePlacement: placement,
      stoneSizeLabel: size.label,
      finish: OrnivaTemplates.finishes[_state.finishIndex],
      pattern: OrnivaTemplates.patterns[_state.patternIndex],
      customName: _state.customName.trim(),
      estimatedPriceInr: _estimatedPriceInr,
      hasPearlDrops: _state.accentDrops,
      dropCount: _state.dropCount,
      filigreeTrim: _state.filigreeTrim,
      kundanBeads: _state.kundanBeads,
      ornateness: _state.ornateness,
      backdropName: _state.backdrop.label,
      createdAtIso: DateTime.now().toIso8601String(),
    );
    widget.onSaveDesign?.call(design);
    setState(() {
      _editingDesignId = design.id;
      _savedBaseline = _state;
    });
    _showToast(
      isUpdate
          ? 'Updated "${design.title}" in My Designs'
          : 'Saved "${design.title}" to My Designs',
    );
  }

  Future<void> _exportCurrentPng() async {
    if (_isExporting) return;
    setState(() => _isExporting = true);
    final metal = OrnivaTemplates.metals[_state.metalIndex];
    final stone = OrnivaTemplates.stones[_state.stoneIndex];
    final activeSize = OrnivaTemplates.stoneSizes[_state.stoneSizeIndex];
    final title = _state.customName.trim().isNotEmpty
        ? _state.customName.trim()
        : '${metal.name} ${_state.template.name}';
    try {
      await OrnivaDesignExporter.exportAndShare(
        context: context,
        boundaryKey: _canvasBoundaryKey,
        title: title,
        summary:
            '${metal.purity} ${metal.name} • ${stone.name} (${activeSize.label}) • ${OrnivaTemplates.patterns[_state.patternIndex]} • ${OrnivaTemplates.finishes[_state.finishIndex]}',
        estimatedPriceInr: _estimatedPriceInr,
        pixelRatio: 3.0,
      );
      if (mounted) _showToast('Prepared high-res PNG for "$title"');
    } catch (_) {
      if (mounted) _showToast('Unable to export PNG on this device right now');
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  void _showToast(String message) {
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
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final metal = OrnivaTemplates.metals[_state.metalIndex];
    final enamel = OrnivaTemplates.enamelAccents[_state.enamelIndex];
    final stone = OrnivaTemplates.stones[_state.stoneIndex];
    final activeShade =
        stone.shades[_state.stoneShadeIndex.clamp(0, stone.shades.length - 1)];
    final activePlacement =
        OrnivaTemplates.stonePlacements[_state.stonePlacementIndex];
    final activeSize = OrnivaTemplates.stoneSizes[_state.stoneSizeIndex];
    final displayTitle = _state.customName.trim().isNotEmpty
        ? _state.customName.trim()
        : '${metal.name} ${_state.template.name}';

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
            onPressed: _resetToTemplate,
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
              'Shape colours, gemstones, decorative elements and motif patterns live with full undo & redo control.',
              style: context.textTheme.bodyMedium?.copyWith(height: 1.48),
            ),
            const SizedBox(height: OrnivaSpacing.lg),

            if (_editingDesignId != null) ...<Widget>[
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: OrnivaSpacing.md),
                padding: const EdgeInsets.symmetric(
                  horizontal: OrnivaSpacing.md,
                  vertical: OrnivaSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: ext.goldTint,
                  borderRadius: OrnivaRadius.input,
                  border: Border.all(
                    color: ext.goldAccent.withValues(alpha: 0.5),
                    width: OrnivaBorder.hairline,
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(Icons.edit_outlined, size: 15, color: ext.goldText),
                    const SizedBox(width: OrnivaSpacing.xs + 2),
                    Expanded(
                      child: Text(
                        'Editing saved design — Save updates it in My Designs.',
                        style: context.textTheme.bodySmall?.copyWith(
                          color: ext.goldText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    OrnivaTextButton(
                      label: 'New',
                      onPressed: _startNewDesign,
                    ),
                  ],
                ),
              ),
            ],

            // 1. Live Interactive Drafting Canvas (wrapped for 3x PNG export)
            RepaintBoundary(
              key: _canvasBoundaryKey,
              child: OrnivaDesignCanvas(
                jewelleryType: _currentType,
                templateIndex: _state.template.variantIndex,
                metalColor: metal.swatch,
                metalHighlight: metal.highlight,
                metalShadow: metal.shadow,
                enamelColor: enamel.color,
                stoneColor: activeShade.color,
                stonePlacement: activePlacement,
                stoneScale: activeSize.scale,
                accentDrops: _state.accentDrops,
                dropCount: _state.dropCount,
                filigreeTrim: _state.filigreeTrim,
                kundanBeads: _state.kundanBeads,
                ornateness: _state.ornateness,
                finish: OrnivaTemplates.finishes[_state.finishIndex],
                pattern: OrnivaTemplates.patterns[_state.patternIndex],
                backdrop: _state.backdrop,
                title: displayTitle,
                subtitle:
                    '${metal.purity} ${metal.name} • ${stone.name} (${activeSize.label}) • ${OrnivaTemplates.patterns[_state.patternIndex]}',
              ),
            ),
            const SizedBox(height: OrnivaSpacing.sm),

            // Editor History Toolbar: Undo, Redo, Reset & Live Edit Status
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: OrnivaSpacing.sm,
                vertical: OrnivaSpacing.xs + 2,
              ),
              decoration: BoxDecoration(
                color: ext.cardSurface,
                borderRadius: OrnivaRadius.card,
                border: Border.all(
                  color: ext.hairlineBorder,
                  width: OrnivaBorder.hairline,
                ),
              ),
              child: Row(
                children: <Widget>[
                  _EditorToolButton(
                    icon: Icons.undo_rounded,
                    label: 'Undo',
                    tooltip: 'Undo last edit',
                    enabled: _canUndo,
                    onTap: _undo,
                  ),
                  const SizedBox(width: OrnivaSpacing.xs),
                  _EditorToolButton(
                    icon: Icons.redo_rounded,
                    label: 'Redo',
                    tooltip: 'Redo edit',
                    enabled: _canRedo,
                    onTap: _redo,
                  ),
                  const SizedBox(width: OrnivaSpacing.xs),
                  _EditorToolButton(
                    icon: Icons.restart_alt_rounded,
                    label: 'Reset',
                    tooltip: 'Reset to template defaults',
                    enabled: true,
                    onTap: _resetToTemplate,
                  ),
                  const Spacer(),
                  Flexible(
                    child: OrnivaBadge(
                      label: _hasUnsavedChanges ? 'UNSAVED' : 'SAVED',
                      tone: _hasUnsavedChanges
                          ? OrnivaBadgeTone.champagne
                          : OrnivaBadgeTone.neutral,
                    ),
                  ),
                ],
              ),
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
                        final active = b == _state.backdrop;
                        return Padding(
                          padding: const EdgeInsets.only(
                            right: OrnivaSpacing.xs + 2,
                          ),
                          child: OrnivaScaleTap(
                            onTap: () => _commit(_state.copyWith(backdrop: b)),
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

            // Quick My Designs Gallery & PNG Export row
            if (widget.onOpenMyDesigns != null) ...<Widget>[
              const SizedBox(height: OrnivaSpacing.sm),
              Row(
                children: <Widget>[
                  Expanded(
                    child: OrnivaSecondaryButton(
                      label: widget.myDesignsCount > 0
                          ? 'My Designs (${widget.myDesignsCount})'
                          : 'My Designs',
                      icon: Icons.collections_bookmark_outlined,
                      onPressed: widget.onOpenMyDesigns,
                    ),
                  ),
                  const SizedBox(width: OrnivaSpacing.sm),
                  Expanded(
                    child: OrnivaSecondaryButton(
                      label: _isExporting ? 'Exporting…' : 'Export PNG',
                      icon: Icons.share_outlined,
                      onPressed: _isExporting ? null : _exportCurrentPng,
                    ),
                  ),
                ],
              ),
            ],

            // Active editable vector layers bar
            const SizedBox(height: OrnivaSpacing.md),
            Wrap(
              spacing: OrnivaSpacing.xs + 2,
              runSpacing: OrnivaSpacing.xs + 2,
              children: _state.template.layers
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
              selectedIndex: _state.typeIndex,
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
                  final active = tpl.id == _state.template.id;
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

            // 4. Metal Color & Enamel Accent Colours
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    '03 • METAL & ENAMEL COLOURS',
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
                  final active = index == _state.metalIndex;
                  return OrnivaScaleTap(
                    onTap: () => _commit(_state.copyWith(metalIndex: index)),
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
            const SizedBox(height: OrnivaSpacing.md),

            // Enamel / Meenakari accent colour selector
            Text(
              'ENAMEL / MEENAKARI ACCENT',
              style: OrnivaTypography.hallmark(color: ext.mutedText),
            ),
            const SizedBox(height: OrnivaSpacing.xs + 2),
            Wrap(
              spacing: OrnivaSpacing.sm,
              runSpacing: OrnivaSpacing.sm,
              children: List<Widget>.generate(
                OrnivaTemplates.enamelAccents.length,
                (index) {
                  final item = OrnivaTemplates.enamelAccents[index];
                  final active = index == _state.enamelIndex;
                  return OrnivaScaleTap(
                    onTap: () => _commit(_state.copyWith(enamelIndex: index)),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 7,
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
                              color: item.color ?? Colors.transparent,
                              border: Border.all(
                                color: item.color != null
                                    ? Colors.black26
                                    : ext.mutedText,
                                width: 0.9,
                              ),
                            ),
                            child: item.color == null
                                ? Icon(
                                    Icons.block_rounded,
                                    size: 9,
                                    color: ext.mutedText,
                                  )
                                : null,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            item.name,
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
                  final active = index == _state.stoneIndex;
                  return OrnivaScaleTap(
                    onTap: () => _commit(
                      _state.copyWith(
                        stoneIndex: index,
                        stoneShadeIndex: 0,
                      ),
                    ),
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
                  final active = idx == _state.stoneShadeIndex;
                  return OrnivaScaleTap(
                    onTap: () =>
                        _commit(_state.copyWith(stoneShadeIndex: idx)),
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
              selectedIndex: _state.stonePlacementIndex,
              onSelected: (idx) =>
                  _commit(_state.copyWith(stonePlacementIndex: idx)),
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
              selectedIndex: _state.stoneSizeIndex,
              onSelected: (idx) =>
                  _commit(_state.copyWith(stoneSizeIndex: idx)),
            ),
            const SizedBox(height: OrnivaSpacing.xl),

            // 6. Motif Pattern & Finish
            Text(
              '05 • MOTIF PATTERN & FINISH',
              style: OrnivaTypography.overline(color: ext.goldText),
            ),
            const SizedBox(height: OrnivaSpacing.sm),
            OrnivaChipGroup(
              items: OrnivaTemplates.patterns,
              selectedIndex: _state.patternIndex,
              onSelected: (index) =>
                  _commit(_state.copyWith(patternIndex: index)),
            ),
            const SizedBox(height: OrnivaSpacing.sm),
            OrnivaChipGroup(
              items: OrnivaTemplates.finishes,
              selectedIndex: _state.finishIndex,
              onSelected: (index) =>
                  _commit(_state.copyWith(finishIndex: index)),
            ),
            const SizedBox(height: OrnivaSpacing.xl),

            // 7. Decorative Elements & Sliders
            Text(
              '06 • DECORATIVE ELEMENTS',
              style: OrnivaTypography.overline(color: ext.goldText),
            ),
            const SizedBox(height: OrnivaSpacing.sm),
            OrnivaCard(
              padding: OrnivaSpacing.cardPaddingLarge,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'Accent Pearl Drops',
                          style: context.textTheme.titleSmall,
                        ),
                      ),
                      Switch(
                        value: _state.accentDrops,
                        onChanged: (val) =>
                            _commit(_state.copyWith(accentDrops: val)),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'Filigree Halo Trim',
                          style: context.textTheme.titleSmall,
                        ),
                      ),
                      Switch(
                        value: _state.filigreeTrim,
                        onChanged: (val) =>
                            _commit(_state.copyWith(filigreeTrim: val)),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'Kundan Granulation Beads',
                          style: context.textTheme.titleSmall,
                        ),
                      ),
                      Switch(
                        value: _state.kundanBeads,
                        onChanged: (val) =>
                            _commit(_state.copyWith(kundanBeads: val)),
                      ),
                    ],
                  ),
                  const SizedBox(height: OrnivaSpacing.xs),
                  Text(
                    'ORNATENESS SCALE (${(_state.ornateness * 100).round()}%)',
                    style: OrnivaTypography.hallmark(color: ext.goldText),
                  ),
                  Slider(
                    value: _state.ornateness,
                    min: 0.78,
                    max: 1.25,
                    activeColor: ext.goldAccent,
                    onChangeStart: (_) => _dragStartSnapshot = _state,
                    onChanged: (val) => setState(
                      () => _state = _state.copyWith(ornateness: val),
                    ),
                    onChangeEnd: (_) {
                      final start = _dragStartSnapshot;
                      _dragStartSnapshot = null;
                      if (start != null && start != _state) {
                        setState(() => _pushUndo(start));
                      }
                    },
                  ),
                  if (_state.accentDrops) ...<Widget>[
                    Text(
                      'GEM / PEARL DENSITY (${_state.dropCount})',
                      style: OrnivaTypography.hallmark(color: ext.goldText),
                    ),
                    Slider(
                      value: _state.dropCount.toDouble(),
                      min: 4,
                      max: 12,
                      divisions: 8,
                      activeColor: ext.goldAccent,
                      onChangeStart: (_) => _dragStartSnapshot = _state,
                      onChanged: (val) => setState(
                        () => _state = _state.copyWith(dropCount: val.round()),
                      ),
                      onChangeEnd: (_) {
                        final start = _dragStartSnapshot;
                        _dragStartSnapshot = null;
                        if (start != null && start != _state) {
                          setState(() => _pushUndo(start));
                        }
                      },
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: OrnivaSpacing.xl),

            // 8. Custom Engraving / Design Name
            OrnivaTextField(
              controller: _nameController,
              label: 'Design Title / Engraving',
              hintText: 'e.g. Ananya Bridal Choker',
              prefixIcon: OrnivaIcons.heirloom,
              onChanged: (val) => _commit(_state.copyWith(customName: val)),
            ),
            const SizedBox(height: OrnivaSpacing.xl),

            // 9. Live Estimate, Save & Cancel CTAs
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
                    label: _editingDesignId != null
                        ? 'Update Saved Design'
                        : 'Save Design to Profile',
                    icon: OrnivaIcons.sparkle,
                    onPressed: _saveDesign,
                  ),
                  const SizedBox(height: OrnivaSpacing.sm),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: OrnivaSecondaryButton(
                          label: 'Cancel Changes',
                          icon: Icons.close_rounded,
                          onPressed: _hasUnsavedChanges ? _cancelChanges : null,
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
    );
  }
}

class _EditorToolButton extends StatelessWidget {
  const _EditorToolButton({
    required this.icon,
    required this.label,
    required this.tooltip,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String tooltip;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final fg = enabled ? context.colorScheme.onSurface : ext.mutedText;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: OrnivaRadius.chip,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, size: 16, color: fg),
              const SizedBox(width: 4),
              Text(
                label,
                style: context.textTheme.labelSmall?.copyWith(
                  color: fg,
                  fontWeight: enabled ? FontWeight.w600 : FontWeight.w400,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
