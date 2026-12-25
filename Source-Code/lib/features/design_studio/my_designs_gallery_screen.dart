import 'package:material_ui/material_ui.dart';

import '../../core/design_system.dart';
import '../../core/utils/orniva_design_exporter.dart';
import '../../models/jewellery_item.dart';
import '../../models/jewellery_template.dart';
import '../../models/user_profile.dart';
import '../../widgets/orniva_design_canvas.dart';

/// **My Designs** gallery displaying every locally saved bespoke creation.
///
/// Users can filter by jewellery type, view full high-resolution previews,
/// reopen any design in the Design Studio to continue editing, delete designs
/// with confirmation, and export/share high-quality PNG images via the mobile
/// share sheet.
class MyDesignsGalleryScreen extends StatefulWidget {
  const MyDesignsGalleryScreen({
    super.key,
    required this.getDesigns,
    required this.onEditDesign,
    required this.onDeleteDesign,
    required this.onCreateNew,
  });

  final List<CreatedDesign> Function() getDesigns;
  final ValueChanged<CreatedDesign> onEditDesign;
  final ValueChanged<String> onDeleteDesign;
  final VoidCallback onCreateNew;

  @override
  State<MyDesignsGalleryScreen> createState() => _MyDesignsGalleryScreenState();
}

class _MyDesignsGalleryScreenState extends State<MyDesignsGalleryScreen> {
  static const List<String> _filters = <String>[
    'All',
    ...OrnivaTemplates.types,
  ];

  int _selectedFilterIndex = 0;

  Future<void> _confirmDelete(CreatedDesign design) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Design?'),
        content: Text(
          'Remove "${design.title}" from your local My Designs gallery? This cannot be undone.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      widget.onDeleteDesign(design.id);
      setState(() {});
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Deleted "${design.title}"'),
            duration: const Duration(seconds: 2),
          ),
        );
    }
  }

  void _openPreviewSheet(CreatedDesign design) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _DesignExportSheet(
        design: design,
        onEdit: () {
          Navigator.of(context).pop(); // close sheet
          Navigator.of(context).pop(); // close gallery
          widget.onEditDesign(design);
        },
        onDelete: () async {
          Navigator.of(context).pop(); // close sheet
          await _confirmDelete(design);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final allDesigns = widget.getDesigns();
    final filter = _filters[_selectedFilterIndex];
    final designs = filter == 'All'
        ? allDesigns
        : allDesigns.where((d) => d.silhouette == filter).toList();
    final width = MediaQuery.sizeOf(context).width;
    final aspectRatio = width < 400 ? 0.56 : 0.62;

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
        title: const Text('MY DESIGNS'),
        actions: <Widget>[
          IconButton(
            icon: Icon(Icons.add_rounded, color: ext.goldText),
            tooltip: 'Create new design',
            onPressed: () {
              Navigator.of(context).pop();
              widget.onCreateNew();
            },
          ),
        ],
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
                    'LOCAL DESIGN VAULT • ${allDesigns.length} SAVED',
                    style: OrnivaTypography.overline(color: ext.goldText),
                  ),
                  const SizedBox(height: OrnivaSpacing.xs),
                  Text(
                    'My Designs',
                    style: context.textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Reopen saved pieces in the Design Studio, delete drafts, or export high-resolution PNG images to share.',
                    style: context.textTheme.bodyMedium?.copyWith(height: 1.48),
                  ),
                  const SizedBox(height: OrnivaSpacing.lg),
                  OrnivaChipGroup(
                    items: _filters,
                    selectedIndex: _selectedFilterIndex,
                    onSelected: (idx) =>
                        setState(() => _selectedFilterIndex = idx),
                  ),
                ],
              ),
            ),
          ),
          if (designs.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.all(OrnivaSpacing.xxl),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: ext.goldTint,
                        border: Border.all(
                          color: ext.goldAccent.withValues(alpha: 0.45),
                          width: OrnivaBorder.hairline,
                        ),
                      ),
                      child: Icon(
                        OrnivaIcons.sparkle,
                        color: ext.goldText,
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: OrnivaSpacing.lg),
                    Text(
                      allDesigns.isEmpty
                          ? 'No Saved Designs Yet'
                          : 'No $filter Designs Saved',
                      textAlign: TextAlign.center,
                      style: context.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: OrnivaSpacing.xs),
                    Text(
                      allDesigns.isEmpty
                          ? 'Craft your first bespoke Indian ornament in the Design Studio and save it locally here.'
                          : 'Try another category filter or create a new $filter design in the Studio.',
                      textAlign: TextAlign.center,
                      style: context.textTheme.bodyMedium?.copyWith(height: 1.5),
                    ),
                    const SizedBox(height: OrnivaSpacing.xl),
                    OrnivaGoldButton(
                      label: 'Create New Design',
                      icon: OrnivaIcons.sparkle,
                      expand: false,
                      onPressed: () {
                        Navigator.of(context).pop();
                        widget.onCreateNew();
                      },
                    ),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                OrnivaSpacing.xl,
                0,
                OrnivaSpacing.xl,
                OrnivaSpacing.section,
              ),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: OrnivaSpacing.md,
                  crossAxisSpacing: OrnivaSpacing.md,
                  childAspectRatio: aspectRatio,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final design = designs[index];
                    return _SavedDesignCard(
                      design: design,
                      onView: () => _openPreviewSheet(design),
                      onEdit: () {
                        Navigator.of(context).pop();
                        widget.onEditDesign(design);
                      },
                      onDelete: () => _confirmDelete(design),
                    );
                  },
                  childCount: designs.length,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SavedDesignCard extends StatelessWidget {
  const _SavedDesignCard({
    required this.design,
    required this.onView,
    required this.onEdit,
    required this.onDelete,
  });

  final CreatedDesign design;
  final VoidCallback onView;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final resolved = ResolvedDesignProps.fromDesign(design);

    return OrnivaCard(
      onTap: onView,
      padding: const EdgeInsets.all(OrnivaSpacing.sm + 2),
      borderRadius: OrnivaRadius.cardLarge,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AspectRatio(
            aspectRatio: 1.05,
            child: OrnivaDesignCanvas(
              jewelleryType: design.silhouette,
              templateIndex: resolved.template.variantIndex,
              metalColor: resolved.metalColor,
              metalHighlight: resolved.metalHighlight,
              metalShadow: resolved.metalShadow,
              enamelColor: resolved.enamelColor,
              stoneColor: resolved.stoneColor,
              stonePlacement: resolved.stonePlacement,
              stoneScale: resolved.stoneScale,
              accentDrops: design.hasPearlDrops,
              dropCount: design.dropCount,
              filigreeTrim: design.filigreeTrim,
              kundanBeads: design.kundanBeads,
              ornateness: design.ornateness,
              finish: resolved.finish,
              pattern: resolved.pattern,
              backdrop: resolved.backdrop,
              title: design.title,
              subtitle: design.silhouette,
              compact: true,
            ),
          ),
          const SizedBox(height: OrnivaSpacing.sm),
          Text(
            '${design.silhouette.toUpperCase()} • ${resolved.metalPurity}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: OrnivaTypography.hallmark(color: ext.goldText)
                .copyWith(fontSize: 8.2, letterSpacing: 0.9),
          ),
          const SizedBox(height: 2),
          Text(
            design.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.headlineSmall?.copyWith(fontSize: 16),
          ),
          Text(
            '${resolved.stoneName} • ${resolved.pattern}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.bodySmall?.copyWith(fontSize: 10.2),
          ),
          if (design.estimatedPriceInr > 0) ...<Widget>[
            const SizedBox(height: 2),
            Text(
              OrnivaCatalogue.formatInr(design.estimatedPriceInr),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: OrnivaTypography.priceTag(
                fontSize: 13.5,
                color: context.colorScheme.onSurface,
              ),
            ),
          ],
          const Spacer(),
          Row(
            children: <Widget>[
              Expanded(
                child: InkWell(
                  onTap: onEdit,
                  borderRadius: OrnivaRadius.chip,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(Icons.edit_outlined, size: 13, color: ext.goldText),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            'EDIT',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: OrnivaTypography.hallmark(
                              color: ext.goldText,
                            ).copyWith(fontSize: 8.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              IconButton(
                constraints: const BoxConstraints(),
                padding: const EdgeInsets.all(4),
                icon: Icon(
                  Icons.delete_outline_rounded,
                  size: 16,
                  color: ext.mutedText,
                ),
                tooltip: 'Delete design',
                onPressed: onDelete,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DesignExportSheet extends StatefulWidget {
  const _DesignExportSheet({
    required this.design,
    required this.onEdit,
    required this.onDelete,
  });

  final CreatedDesign design;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  State<_DesignExportSheet> createState() => _DesignExportSheetState();
}

class _DesignExportSheetState extends State<_DesignExportSheet> {
  final GlobalKey _exportKey = GlobalKey();
  bool _isExporting = false;

  Future<void> _exportPng() async {
    if (_isExporting) return;
    setState(() => _isExporting = true);
    final resolved = ResolvedDesignProps.fromDesign(widget.design);
    try {
      await OrnivaDesignExporter.exportAndShare(
        context: context,
        boundaryKey: _exportKey,
        title: widget.design.title,
        summary:
            '${resolved.metalPurity} ${resolved.metalName} • ${resolved.stoneName} (${resolved.stoneSizeLabel}) • ${resolved.pattern} • ${resolved.finish}',
        estimatedPriceInr: widget.design.estimatedPriceInr,
        pixelRatio: 3.0,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Prepared high-res PNG for "${widget.design.title}"'),
            duration: const Duration(seconds: 2),
          ),
        );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Unable to export PNG on this device right now'),
            duration: Duration(seconds: 2),
          ),
        );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final design = widget.design;
    final resolved = ResolvedDesignProps.fromDesign(design);

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          OrnivaSpacing.xl,
          OrnivaSpacing.sm,
          OrnivaSpacing.xl,
          OrnivaSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'SAVED BESPOKE CREATION',
              style: OrnivaTypography.overline(color: ext.goldText),
            ),
            const SizedBox(height: OrnivaSpacing.xs),
            Text(
              design.title,
              style: context.textTheme.headlineMedium,
            ),
            const SizedBox(height: OrnivaSpacing.md),
            // High-resolution RepaintBoundary captured at 3.0x for PNG export
            RepaintBoundary(
              key: _exportKey,
              child: OrnivaDesignCanvas(
                jewelleryType: design.silhouette,
                templateIndex: resolved.template.variantIndex,
                metalColor: resolved.metalColor,
                metalHighlight: resolved.metalHighlight,
                metalShadow: resolved.metalShadow,
                enamelColor: resolved.enamelColor,
                stoneColor: resolved.stoneColor,
                stonePlacement: resolved.stonePlacement,
                stoneScale: resolved.stoneScale,
                accentDrops: design.hasPearlDrops,
                dropCount: design.dropCount,
                filigreeTrim: design.filigreeTrim,
                kundanBeads: design.kundanBeads,
                ornateness: design.ornateness,
                finish: resolved.finish,
                pattern: resolved.pattern,
                backdrop: resolved.backdrop,
                title: design.title,
                subtitle:
                    '${resolved.metalPurity} ${resolved.metalName} • ${resolved.stoneName} (${resolved.stoneSizeLabel}) • ${resolved.pattern}',
              ),
            ),
            const SizedBox(height: OrnivaSpacing.md),
            Wrap(
              spacing: OrnivaSpacing.xs + 2,
              runSpacing: OrnivaSpacing.xs + 2,
              children: <Widget>[
                OrnivaBadge(label: design.silhouette),
                OrnivaBadge(
                  label: '${resolved.metalPurity} ${resolved.metalName}',
                ),
                OrnivaBadge(
                  label: '${resolved.stoneName} • ${resolved.stoneSizeLabel}',
                  tone: OrnivaBadgeTone.neutral,
                ),
                OrnivaBadge(
                  label: resolved.stonePlacement,
                  tone: OrnivaBadgeTone.neutral,
                ),
                OrnivaBadge(
                  label: resolved.pattern,
                  tone: OrnivaBadgeTone.neutral,
                ),
                if (resolved.enamelName != 'None')
                  OrnivaBadge(
                    label: resolved.enamelName,
                    tone: OrnivaBadgeTone.neutral,
                  ),
                if (design.filigreeTrim)
                  const OrnivaBadge(
                    label: 'Filigree Trim',
                    tone: OrnivaBadgeTone.neutral,
                  ),
              ],
            ),
            const SizedBox(height: OrnivaSpacing.lg),
            OrnivaGoldButton(
              label: _isExporting ? 'Preparing PNG…' : 'Export & Share PNG',
              icon: Icons.share_outlined,
              isLoading: _isExporting,
              onPressed: _isExporting ? null : _exportPng,
            ),
            const SizedBox(height: OrnivaSpacing.sm),
            Row(
              children: <Widget>[
                Expanded(
                  child: OrnivaSecondaryButton(
                    label: 'Edit',
                    icon: Icons.edit_outlined,
                    onPressed: widget.onEdit,
                  ),
                ),
                const SizedBox(width: OrnivaSpacing.sm),
                Expanded(
                  child: OrnivaSecondaryButton(
                    label: 'Delete',
                    icon: Icons.delete_outline_rounded,
                    onPressed: widget.onDelete,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
