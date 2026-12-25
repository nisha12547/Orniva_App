import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';

import '../../models/jewellery_item.dart';
import '../../models/jewellery_template.dart';
import '../../models/user_profile.dart';
import '../../widgets/orniva_design_canvas.dart';

/// Resolved palette & geometry indices for rendering any saved [CreatedDesign]
/// accurately inside [OrnivaDesignCanvas] or reloading it in the Design Editor.
@immutable
class ResolvedDesignProps {
  const ResolvedDesignProps({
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
    required this.backdrop,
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
  final StudioBackdrop backdrop;

  Color get metalColor => OrnivaTemplates.metals[metalIndex].swatch;
  Color get metalHighlight => OrnivaTemplates.metals[metalIndex].highlight;
  Color get metalShadow => OrnivaTemplates.metals[metalIndex].shadow;
  Color? get enamelColor => OrnivaTemplates.enamelAccents[enamelIndex].color;
  Color get stoneColor {
    final shades = OrnivaTemplates.stones[stoneIndex].shades;
    return shades[stoneShadeIndex.clamp(0, shades.length - 1)].color;
  }

  String get stonePlacement =>
      OrnivaTemplates.stonePlacements[stonePlacementIndex];
  double get stoneScale => OrnivaTemplates.stoneSizes[stoneSizeIndex].scale;
  String get stoneSizeLabel => OrnivaTemplates.stoneSizes[stoneSizeIndex].label;
  String get pattern => OrnivaTemplates.patterns[patternIndex];
  String get finish => OrnivaTemplates.finishes[finishIndex];
  String get metalName => OrnivaTemplates.metals[metalIndex].name;
  String get metalPurity => OrnivaTemplates.metals[metalIndex].purity;
  String get stoneName => OrnivaTemplates.stones[stoneIndex].name;
  String get enamelName => OrnivaTemplates.enamelAccents[enamelIndex].name;

  static ResolvedDesignProps fromDesign(CreatedDesign design) {
    final typeIdx = OrnivaTemplates.types.indexOf(design.silhouette);
    final resolvedTypeIdx = typeIdx >= 0 ? typeIdx : 0;
    final resolvedType = OrnivaTemplates.types[resolvedTypeIdx];

    final typeTemplates = OrnivaTemplates.forType(resolvedType);
    JewelleryTemplate template = typeTemplates.first;
    for (final candidate in OrnivaTemplates.all) {
      if ((design.templateId.isNotEmpty && candidate.id == design.templateId) ||
          (design.templateId.isEmpty &&
              candidate.name == design.templateName &&
              candidate.jewelleryType == resolvedType)) {
        template = candidate;
        break;
      }
    }

    int metalIdx =
        OrnivaTemplates.metals.indexWhere((m) => m.name == design.metalName);
    if (metalIdx < 0) metalIdx = template.metalIndex;

    int enamelIdx = OrnivaTemplates.enamelAccents
        .indexWhere((e) => e.name == design.enamelName);
    if (enamelIdx < 0) enamelIdx = 0;

    int stoneIdx =
        OrnivaTemplates.stones.indexWhere((s) => s.name == design.stoneName);
    if (stoneIdx < 0) stoneIdx = template.stoneIndex;

    final shades = OrnivaTemplates.stones[stoneIdx].shades;
    int shadeIdx =
        shades.indexWhere((sh) => sh.label == design.stoneShadeLabel);
    if (shadeIdx < 0) shadeIdx = 0;

    int placementIdx =
        OrnivaTemplates.stonePlacements.indexOf(design.stonePlacement);
    if (placementIdx < 0) placementIdx = 0;

    int sizeIdx = OrnivaTemplates.stoneSizes
        .indexWhere((sz) => sz.label == design.stoneSizeLabel);
    if (sizeIdx < 0) sizeIdx = 1; // Classic

    int patternIdx = OrnivaTemplates.patterns.indexOf(design.pattern);
    if (patternIdx < 0) patternIdx = template.patternIndex;

    int finishIdx = OrnivaTemplates.finishes.indexOf(design.finish);
    if (finishIdx < 0) finishIdx = template.finishIndex;

    StudioBackdrop backdrop = StudioBackdrop.velvet;
    for (final b in StudioBackdrop.values) {
      if (b.label.toLowerCase() == design.backdropName.toLowerCase()) {
        backdrop = b;
        break;
      }
    }

    return ResolvedDesignProps(
      typeIndex: resolvedTypeIdx,
      template: template,
      metalIndex: metalIdx,
      enamelIndex: enamelIdx,
      stoneIndex: stoneIdx,
      stoneShadeIndex: shadeIdx,
      stonePlacementIndex: placementIdx,
      stoneSizeIndex: sizeIdx,
      patternIndex: patternIdx,
      finishIndex: finishIdx,
      backdrop: backdrop,
    );
  }
}

/// Captures live [OrnivaDesignCanvas] artwork as high-resolution PNG bytes
/// and shares it via the native mobile share sheet (`share_plus`).
abstract final class OrnivaDesignExporter {
  static String buildFileName(String title) {
    final cleaned = title
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    return 'orniva_${cleaned.isEmpty ? 'design' : cleaned}.png';
  }

  /// Captures a [RepaintBoundary] identified by [boundaryKey] into crisp PNG bytes.
  static Future<Uint8List?> captureBoundaryAsPng(
    GlobalKey boundaryKey, {
    double pixelRatio = 3.0,
  }) async {
    final context = boundaryKey.currentContext;
    if (context == null) return null;
    final renderObject = context.findRenderObject();
    if (renderObject is! RenderRepaintBoundary) return null;

    final image = await renderObject.toImage(pixelRatio: pixelRatio);
    try {
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  }

  /// Exports a high-resolution PNG image of the canvas and opens the mobile share sheet.
  static Future<ShareResult?> exportAndShare({
    required BuildContext context,
    required GlobalKey boundaryKey,
    required String title,
    required String summary,
    int estimatedPriceInr = 0,
    double pixelRatio = 3.0,
    SharePlus? shareClient,
  }) async {
    final box = context.findRenderObject() as RenderBox?;
    final origin = box != null ? box.localToGlobal(Offset.zero) & box.size : null;

    final pngBytes = await captureBoundaryAsPng(
      boundaryKey,
      pixelRatio: pixelRatio,
    );
    if (pngBytes == null || pngBytes.isEmpty) {
      throw StateError('Unable to render design image for export.');
    }

    final fileName = buildFileName(title);
    final valueLine = estimatedPriceInr > 0
        ? '\nEstimated Artisan Value: ${OrnivaCatalogue.formatInr(estimatedPriceInr)}'
        : '';
    final client = shareClient ?? SharePlus.instance;
    return client.share(
      ShareParams(
        files: <XFile>[
          XFile.fromData(
            pngBytes,
            mimeType: 'image/png',
            name: fileName,
          ),
        ],
        fileNameOverrides: <String>[fileName],
        subject: 'ORNIVA Bespoke Design — $title',
        text: '$title\n$summary$valueLine\nCreated in ORNIVA Design Studio.',
        sharePositionOrigin: origin,
      ),
    );
  }
}
