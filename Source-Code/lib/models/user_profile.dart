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
  });

  final String id;
  final String silhouette;
  final String metalName;
  final String purity;
  final String stoneName;
  final String createdAtIso;

  String get title => '$metalName $silhouette';

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'silhouette': silhouette,
        'metalName': metalName,
        'purity': purity,
        'stoneName': stoneName,
        'createdAtIso': createdAtIso,
      };

  factory CreatedDesign.fromJson(Map<String, dynamic> json) {
    return CreatedDesign(
      id: json['id'] as String? ?? '',
      silhouette: json['silhouette'] as String? ?? 'Choker',
      metalName: json['metalName'] as String? ?? 'Champagne',
      purity: json['purity'] as String? ?? '22K',
      stoneName: json['stoneName'] as String? ?? 'Uncut Polki',
      createdAtIso: json['createdAtIso'] as String? ?? '',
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
