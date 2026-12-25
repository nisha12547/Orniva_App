import 'package:material_ui/material_ui.dart';

import '../../core/design_system.dart';
import '../../models/jewellery_template.dart';
import '../../widgets/orniva_design_canvas.dart';

/// Gallery of **20 editable layered vector jewellery templates** across
/// **Necklace**, **Earrings**, **Rings**, **Bangles**, and **Anklets**.
///
/// Every card renders a live `CustomPainter` vector preview (never a static
/// photograph). Tapping a template returns it straight to the Design Editor.
class JewelleryTemplatesScreen extends StatefulWidget {
  const JewelleryTemplatesScreen({
    super.key,
    this.initialType = 'All',
  });

  final String initialType;

  @override
  State<JewelleryTemplatesScreen> createState() =>
      _JewelleryTemplatesScreenState();
}

class _JewelleryTemplatesScreenState extends State<JewelleryTemplatesScreen> {
  static const List<String> _filters = <String>[
    'All',
    ...OrnivaTemplates.types,
  ];

  late int _selectedFilterIndex =
      _filters.indexOf(widget.initialType).clamp(0, _filters.length - 1);

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final activeFilter = _filters[_selectedFilterIndex];
    final templates = OrnivaTemplates.forType(activeFilter);
    final width = MediaQuery.sizeOf(context).width;
    final aspectRatio = width < 400 ? 0.62 : 0.68;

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
        title: const Text('TEMPLATES'),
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
                    'EDITABLE VECTOR LIBRARY • ${OrnivaTemplates.all.length} TEMPLATES',
                    style: OrnivaTypography.overline(color: ext.goldText),
                  ),
                  const SizedBox(height: OrnivaSpacing.xs),
                  Text(
                    'Jewellery Templates',
                    style: context.textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Select any layered vector template below to open and customize it live inside the Design Editor.',
                    style: context.textTheme.bodyMedium?.copyWith(height: 1.48),
                  ),
                  const SizedBox(height: OrnivaSpacing.lg),
                  OrnivaChipGroup(
                    items: _filters,
                    selectedIndex: _selectedFilterIndex,
                    onSelected: (index) =>
                        setState(() => _selectedFilterIndex = index),
                  ),
                  const SizedBox(height: OrnivaSpacing.md),
                  Text(
                    '${templates.length} editable ${templates.length == 1 ? 'template' : 'templates'}',
                    style: context.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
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
                  final tpl = templates[index];
                  return _TemplateCard(
                    template: tpl,
                    onTap: () => Navigator.of(context).pop(tpl),
                  );
                },
                childCount: templates.length,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TemplateCard extends StatelessWidget {
  const _TemplateCard({
    required this.template,
    required this.onTap,
  });

  final JewelleryTemplate template;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final metal = OrnivaTemplates.metals[template.metalIndex];
    final stone = OrnivaTemplates.stones[template.stoneIndex];

    return OrnivaCard(
      onTap: onTap,
      padding: const EdgeInsets.all(OrnivaSpacing.sm + 2),
      borderRadius: OrnivaRadius.cardLarge,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Live layered vector preview (not a static photograph)
          AspectRatio(
            aspectRatio: 1.05,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                OrnivaDesignCanvas(
                  jewelleryType: template.jewelleryType,
                  templateIndex: template.variantIndex,
                  metalColor: metal.swatch,
                  metalHighlight: metal.highlight,
                  metalShadow: metal.shadow,
                  stoneColor: stone.swatch,
                  accentDrops: template.accentDrops,
                  dropCount: template.dropCount,
                  ornateness: template.ornateness,
                  finish: OrnivaTemplates.finishes[template.finishIndex],
                  pattern: OrnivaTemplates.patterns[template.patternIndex],
                  backdrop: StudioBackdrop.velvet,
                  title: template.name,
                  subtitle: template.jewelleryType,
                  compact: true,
                ),
                Positioned(
                  top: 6,
                  left: 6,
                  child: OrnivaBadge(
                    label: '${template.layers.length} LAYERS',
                    tone: OrnivaBadgeTone.champagne,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: OrnivaSpacing.sm),
          Text(
            '${template.jewelleryType.toUpperCase()} • ${template.regionOrigin.toUpperCase()}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: OrnivaTypography.hallmark(color: ext.goldText)
                .copyWith(fontSize: 8.2, letterSpacing: 1.0),
          ),
          const SizedBox(height: 3),
          Text(
            template.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.headlineSmall?.copyWith(fontSize: 17),
          ),
          const SizedBox(height: 2),
          Text(
            template.subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.bodySmall?.copyWith(fontSize: 10.6),
          ),
          const Spacer(),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'EDIT TEMPLATE',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: OrnivaTypography.hallmark(color: ext.goldText)
                      .copyWith(fontSize: 8.8),
                ),
              ),
              Icon(
                OrnivaIcons.arrowRight,
                size: 14,
                color: ext.goldText,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
