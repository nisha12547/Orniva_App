import 'package:material_ui/material_ui.dart';

/// Signature luxury Indian jewellery color palette for **ORNIVA**.
///
/// Built around champagne gold, warm ivory, cream, soft beige, and velvety
/// espresso brown — avoiding harsh pure black or glaring neon yellow.
abstract final class OrnivaColors {
  // ── Champagne Gold ──────────────────────────────────────────────────────────
  /// Signature muted champagne gold accent.
  static const Color champagneGold = Color(0xFFC9A96E);

  /// Luminous pale champagne for metallic highlights and gradients.
  static const Color champagneLight = Color(0xFFE5D2AE);

  /// Richer antique champagne for pressed states and deeper accents.
  static const Color champagneDeep = Color(0xFFA88343);

  /// High-contrast antique gold suitable for text and icons on ivory surfaces.
  static const Color antiqueGold = Color(0xFF8C682F);

  /// Delicate gold wash for selected chips, hallmark badges, and soft fills.
  static const Color champagneTint = Color(0xFFF4EBD9);

  /// Highlight tone for warm champagne shimmer placeholders.
  static const Color goldShimmer = Color(0xFFFAF3E3);

  // ── Ivory, Cream & Beige (Light Surfaces) ───────────────────────────────────
  /// Primary warm ivory scaffold canvas.
  static const Color ivory = Color(0xFFFCF9F2);

  /// Elevated card surface with crisp warmth above the ivory canvas.
  static const Color pureIvory = Color(0xFFFFFDF9);

  /// Secondary soft cream fill for inputs, sheets, and subtle sections.
  static const Color cream = Color(0xFFF5EFE2);

  /// Soft warm beige for secondary containers and subtle hover states.
  static const Color warmBeige = Color(0xFFE9DFCD);

  /// Hairline sand-beige border and divider tone.
  static const Color sandBeige = Color(0xFFDDD0B8);

  /// Muted taupe for inactive icons and delicate ornamental strokes.
  static const Color taupe = Color(0xFFB7A68E);

  // ── Elegant Browns (Typography & Deep Anchors) ──────────────────────────────
  /// Primary ink — deep velvety espresso brown.
  static const Color espresso = Color(0xFF2C1E16);

  /// Deep chocolate-brown used for primary luxury CTAs and dark accents.
  static const Color richBrown = Color(0xFF3E2A1E);

  /// Secondary body text and refined subheadings.
  static const Color cocoa = Color(0xFF5C4332);

  /// Tertiary labels, metadata, and refined supporting icons.
  static const Color bronzeBrown = Color(0xFF7A5C46);

  /// Muted mocha for placeholders and subdued helper copy.
  static const Color mochaMuted = Color(0xFF8E7764);

  // ── Royal Velvet Espresso (Dark Theme Surfaces) ─────────────────────────────
  /// Dark scaffold background — rich warm espresso, never cold black.
  static const Color darkScaffold = Color(0xFF16100C);

  /// Dark elevated card and bottom sheet surface.
  static const Color darkSurface = Color(0xFF201711);

  /// Raised dark surface for chips, inputs, and dialogs.
  static const Color darkSurfaceElevated = Color(0xFF2A1E16);

  /// Subtle warm bronze border in dark mode.
  static const Color darkBorder = Color(0xFF3F2E22);

  /// Primary text on dark espresso surfaces.
  static const Color darkIvoryText = Color(0xFFF6EFE2);

  /// Secondary muted cream text on dark surfaces.
  static const Color darkCreamMuted = Color(0xFFCBBBA5);

  /// Luminous champagne accent calibrated for dark backgrounds.
  static const Color darkChampagne = Color(0xFFDFC28B);

  // ── Heritage Jewel Semantic Colors ──────────────────────────────────────────
  static const Color emeraldSuccess = Color(0xFF2F5D4A);
  static const Color emeraldContainer = Color(0xFFE6EFEA);

  static const Color rubyError = Color(0xFF8B2E34);
  static const Color rubyContainer = Color(0xFFF7E9EA);

  static const Color amberWarning = Color(0xFF9C6A24);
  static const Color amberContainer = Color(0xFFF7EFE1);

  static const Color sapphireInfo = Color(0xFF324B63);
  static const Color sapphireContainer = Color(0xFFE9EEF2);

  // ── Luxury Gradients ────────────────────────────────────────────────────────
  /// Metallic champagne gold gradient for hero badges and signature buttons.
  static const LinearGradient champagneGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[
      Color(0xFFE8D7B6),
      Color(0xFFC9A96E),
      Color(0xFFB38C4D),
    ],
  );

  /// Soft ivory-to-cream silk wash for editorial cards.
  static const LinearGradient ivorySilkGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[
      Color(0xFFFFFDF9),
      Color(0xFFF5EFE2),
    ],
  );

  /// Deep velvety espresso gradient for prestige dark cards and banners.
  static const LinearGradient royalEspressoGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[
      Color(0xFF453022),
      Color(0xFF261810),
    ],
  );

  /// Subtle ambient gold hairline gradient for ornamental dividers.
  static const LinearGradient goldDividerGradient = LinearGradient(
    colors: <Color>[
      Color(0x00C9A96E),
      Color(0xFFC9A96E),
      Color(0x00C9A96E),
    ],
  );

  /// Warm shimmer gradient for light-mode loading states.
  static const LinearGradient shimmerLight = LinearGradient(
    begin: Alignment(-1.0, -0.3),
    end: Alignment(1.0, 0.3),
    colors: <Color>[
      cream,
      goldShimmer,
      cream,
    ],
  );

  /// Warm bronze shimmer gradient for dark-mode loading states.
  static const LinearGradient shimmerDark = LinearGradient(
    begin: Alignment(-1.0, -0.3),
    end: Alignment(1.0, 0.3),
    colors: <Color>[
      darkSurface,
      darkSurfaceElevated,
      darkSurface,
    ],
  );
}

/// Theme-aware extension exposing extra ORNIVA semantic colors on [ThemeData].
@immutable
class OrnivaColorSchemeExtension
    extends ThemeExtension<OrnivaColorSchemeExtension> {
  const OrnivaColorSchemeExtension({
    required this.goldAccent,
    required this.goldText,
    required this.goldTint,
    required this.cardSurface,
    required this.subtleSurface,
    required this.hairlineBorder,
    required this.secondaryText,
    required this.mutedText,
    required this.success,
    required this.successContainer,
    required this.warning,
    required this.warningContainer,
    required this.info,
    required this.infoContainer,
    required this.heroGradient,
    required this.shimmerGradient,
    required this.shadowColor,
  });

  final Color goldAccent;
  final Color goldText;
  final Color goldTint;
  final Color cardSurface;
  final Color subtleSurface;
  final Color hairlineBorder;
  final Color secondaryText;
  final Color mutedText;
  final Color success;
  final Color successContainer;
  final Color warning;
  final Color warningContainer;
  final Color info;
  final Color infoContainer;
  final LinearGradient heroGradient;
  final LinearGradient shimmerGradient;
  final Color shadowColor;

  static const OrnivaColorSchemeExtension light = OrnivaColorSchemeExtension(
    goldAccent: OrnivaColors.champagneGold,
    goldText: OrnivaColors.antiqueGold,
    goldTint: OrnivaColors.champagneTint,
    cardSurface: OrnivaColors.pureIvory,
    subtleSurface: OrnivaColors.cream,
    hairlineBorder: OrnivaColors.sandBeige,
    secondaryText: OrnivaColors.cocoa,
    mutedText: OrnivaColors.mochaMuted,
    success: OrnivaColors.emeraldSuccess,
    successContainer: OrnivaColors.emeraldContainer,
    warning: OrnivaColors.amberWarning,
    warningContainer: OrnivaColors.amberContainer,
    info: OrnivaColors.sapphireInfo,
    infoContainer: OrnivaColors.sapphireContainer,
    heroGradient: OrnivaColors.ivorySilkGradient,
    shimmerGradient: OrnivaColors.shimmerLight,
    shadowColor: OrnivaColors.espresso,
  );

  static const OrnivaColorSchemeExtension dark = OrnivaColorSchemeExtension(
    goldAccent: OrnivaColors.darkChampagne,
    goldText: OrnivaColors.darkChampagne,
    goldTint: Color(0xFF33261A),
    cardSurface: OrnivaColors.darkSurface,
    subtleSurface: OrnivaColors.darkSurfaceElevated,
    hairlineBorder: OrnivaColors.darkBorder,
    secondaryText: OrnivaColors.darkCreamMuted,
    mutedText: OrnivaColors.taupe,
    success: Color(0xFF77B49A),
    successContainer: Color(0xFF1C2E26),
    warning: Color(0xFFE0B46C),
    warningContainer: Color(0xFF332714),
    info: Color(0xFF8FAEC8),
    infoContainer: Color(0xFF1C2733),
    heroGradient: OrnivaColors.royalEspressoGradient,
    shimmerGradient: OrnivaColors.shimmerDark,
    shadowColor: Color(0xFF0A0705),
  );

  @override
  OrnivaColorSchemeExtension copyWith({
    Color? goldAccent,
    Color? goldText,
    Color? goldTint,
    Color? cardSurface,
    Color? subtleSurface,
    Color? hairlineBorder,
    Color? secondaryText,
    Color? mutedText,
    Color? success,
    Color? successContainer,
    Color? warning,
    Color? warningContainer,
    Color? info,
    Color? infoContainer,
    LinearGradient? heroGradient,
    LinearGradient? shimmerGradient,
    Color? shadowColor,
  }) {
    return OrnivaColorSchemeExtension(
      goldAccent: goldAccent ?? this.goldAccent,
      goldText: goldText ?? this.goldText,
      goldTint: goldTint ?? this.goldTint,
      cardSurface: cardSurface ?? this.cardSurface,
      subtleSurface: subtleSurface ?? this.subtleSurface,
      hairlineBorder: hairlineBorder ?? this.hairlineBorder,
      secondaryText: secondaryText ?? this.secondaryText,
      mutedText: mutedText ?? this.mutedText,
      success: success ?? this.success,
      successContainer: successContainer ?? this.successContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      info: info ?? this.info,
      infoContainer: infoContainer ?? this.infoContainer,
      heroGradient: heroGradient ?? this.heroGradient,
      shimmerGradient: shimmerGradient ?? this.shimmerGradient,
      shadowColor: shadowColor ?? this.shadowColor,
    );
  }

  @override
  OrnivaColorSchemeExtension lerp(
    covariant ThemeExtension<OrnivaColorSchemeExtension>? other,
    double t,
  ) {
    if (other is! OrnivaColorSchemeExtension) return this;
    return OrnivaColorSchemeExtension(
      goldAccent: Color.lerp(goldAccent, other.goldAccent, t)!,
      goldText: Color.lerp(goldText, other.goldText, t)!,
      goldTint: Color.lerp(goldTint, other.goldTint, t)!,
      cardSurface: Color.lerp(cardSurface, other.cardSurface, t)!,
      subtleSurface: Color.lerp(subtleSurface, other.subtleSurface, t)!,
      hairlineBorder: Color.lerp(hairlineBorder, other.hairlineBorder, t)!,
      secondaryText: Color.lerp(secondaryText, other.secondaryText, t)!,
      mutedText: Color.lerp(mutedText, other.mutedText, t)!,
      success: Color.lerp(success, other.success, t)!,
      successContainer:
          Color.lerp(successContainer, other.successContainer, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningContainer:
          Color.lerp(warningContainer, other.warningContainer, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoContainer: Color.lerp(infoContainer, other.infoContainer, t)!,
      heroGradient: LinearGradient.lerp(heroGradient, other.heroGradient, t)!,
      shimmerGradient:
          LinearGradient.lerp(shimmerGradient, other.shimmerGradient, t)!,
      shadowColor: Color.lerp(shadowColor, other.shadowColor, t)!,
    );
  }
}

/// Convenience getter for accessing ORNIVA custom palette tokens from context.
extension OrnivaThemeContextX on BuildContext {
  OrnivaColorSchemeExtension get ornivaColors =>
      Theme.of(this).extension<OrnivaColorSchemeExtension>() ??
      OrnivaColorSchemeExtension.light;

  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  TextTheme get textTheme => Theme.of(this).textTheme;
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
}
