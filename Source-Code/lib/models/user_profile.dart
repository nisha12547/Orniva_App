import 'package:material_ui/material_ui.dart';

/// User-created bespoke design concept saved locally from Design Studio.
@immutable
class CreatedDesign {
  const CreatedDesign({
    required this.id,
    required this.silhouette,
    required this.metalName,
    required this.purity,
    required this.stoneName,
    required this.createdAtIso,
    this.templateId = '',
    this.templateName = 'Signature',
    this.enamelName = 'None',
    this.stoneShadeLabel = '',
    this.stonePlacement = 'All Around',
    this.stoneSizeLabel = 'Classic',
    this.finish = 'High Polish',
    this.pattern = 'Floral',
    this.customName = '',
    this.estimatedPriceInr = 0,
    this.hasPearlDrops = true,
    this.dropCount = 7,
    this.filigreeTrim = false,
    this.kundanBeads = true,
    this.ornateness = 1.0,
    this.backdropName = 'Velvet',
  });

  final String id;
  final String silhouette;
  final String metalName;
  final String purity;
  final String stoneName;
  final String createdAtIso;
  final String templateId;
  final String templateName;
  final String enamelName;
  final String stoneShadeLabel;
  final String stonePlacement;
  final String stoneSizeLabel;
  final String finish;
  final String pattern;
  final String customName;
  final int estimatedPriceInr;
  final bool hasPearlDrops;
  final int dropCount;
  final bool filigreeTrim;
  final bool kundanBeads;
  final double ornateness;
  final String backdropName;

  String get title => customName.trim().isNotEmpty
      ? customName.trim()
      : '$metalName $templateName $silhouette';

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'silhouette': silhouette,
        'metalName': metalName,
        'purity': purity,
        'stoneName': stoneName,
        'createdAtIso': createdAtIso,
        'templateId': templateId,
        'templateName': templateName,
        'enamelName': enamelName,
        'stoneShadeLabel': stoneShadeLabel,
        'stonePlacement': stonePlacement,
        'stoneSizeLabel': stoneSizeLabel,
        'finish': finish,
        'pattern': pattern,
        'customName': customName,
        'estimatedPriceInr': estimatedPriceInr,
        'hasPearlDrops': hasPearlDrops,
        'dropCount': dropCount,
        'filigreeTrim': filigreeTrim,
        'kundanBeads': kundanBeads,
        'ornateness': ornateness,
        'backdropName': backdropName,
      };

  factory CreatedDesign.fromJson(Map<String, dynamic> json) {
    return CreatedDesign(
      id: json['id'] as String? ?? '',
      silhouette: json['silhouette'] as String? ?? 'Necklace',
      metalName: json['metalName'] as String? ?? 'Yellow Gold',
      purity: json['purity'] as String? ?? '22K',
      stoneName: json['stoneName'] as String? ?? 'Ruby',
      createdAtIso: json['createdAtIso'] as String? ?? '',
      templateId: json['templateId'] as String? ?? '',
      templateName: json['templateName'] as String? ?? 'Signature',
      enamelName: json['enamelName'] as String? ?? 'None',
      stoneShadeLabel: json['stoneShadeLabel'] as String? ?? '',
      stonePlacement: json['stonePlacement'] as String? ?? 'All Around',
      stoneSizeLabel: json['stoneSizeLabel'] as String? ?? 'Classic',
      finish: json['finish'] as String? ?? 'High Polish',
      pattern: json['pattern'] as String? ?? 'Floral',
      customName: json['customName'] as String? ?? '',
      estimatedPriceInr: json['estimatedPriceInr'] as int? ?? 0,
      hasPearlDrops: json['hasPearlDrops'] as bool? ?? true,
      dropCount: json['dropCount'] as int? ?? 7,
      filigreeTrim: json['filigreeTrim'] as bool? ?? false,
      kundanBeads: json['kundanBeads'] as bool? ?? true,
      ornateness: (json['ornateness'] as num?)?.toDouble() ?? 1.0,
      backdropName: json['backdropName'] as String? ?? 'Velvet',
    );
  }
}

/// Customizable user jewellery preferences persisted on-device.
@immutable
class OrnivaUserPreferences {
  const OrnivaUserPreferences({
    this.preferredStyle = 'Polki & Kundan',
    this.preferredRegion = 'All India',
    this.preferredMetal = '22K Gold',
  });

  final String preferredStyle;
  final String preferredRegion;
  final String preferredMetal;

  static const List<String> styleOptions = <String>[
    'Bridal',
    'Polki & Kundan',
    'Temple Gold',
    'Minimalist Heritage',
  ];

  static const List<String> regionOptions = <String>[
    'All India',
    'Rajasthan',
    'Tamil Nadu',
    'Kerala',
    'Karnataka',
    'Maharashtra',
    'West Bengal',
  ];

  static const List<String> metalOptions = <String>[
    '22K Gold',
    'Champagne Gold',
    '18K Rose Gold',
    'Antique Finish',
  ];

  OrnivaUserPreferences copyWith({
    String? preferredStyle,
    String? preferredRegion,
    String? preferredMetal,
  }) {
    return OrnivaUserPreferences(
      preferredStyle: preferredStyle ?? this.preferredStyle,
      preferredRegion: preferredRegion ?? this.preferredRegion,
      preferredMetal: preferredMetal ?? this.preferredMetal,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'preferredStyle': preferredStyle,
        'preferredRegion': preferredRegion,
        'preferredMetal': preferredMetal,
      };

  factory OrnivaUserPreferences.fromJson(Map<String, dynamic> json) {
    return OrnivaUserPreferences(
      preferredStyle:
          json['preferredStyle'] as String? ?? 'Polki & Kundan',
      preferredRegion: json['preferredRegion'] as String? ?? 'All India',
      preferredMetal: json['preferredMetal'] as String? ?? '22K Gold',
    );
  }
}

/// Local quiz achievement summary displayed on the Profile screen.
@immutable
class QuizAchievements {
  const QuizAchievements({
    this.quizzesCompleted = 0,
    this.bestScore = 0,
    this.totalQuestions = 5,
  });

  final int quizzesCompleted;
  final int bestScore;
  final int totalQuestions;

  List<String> get unlockedBadges {
    final badges = <String>[];
    if (quizzesCompleted >= 1) badges.add('Heritage Explorer');
    if (bestScore >= 3) badges.add('Craft Scholar');
    if (bestScore >= 4) badges.add('Gold Connoisseur');
    if (bestScore == totalQuestions && quizzesCompleted > 0) {
      badges.add('ORNIVA Master');
    }
    return badges;
  }
}
