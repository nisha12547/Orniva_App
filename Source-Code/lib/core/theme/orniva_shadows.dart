import 'package:material_ui/material_ui.dart';

import 'orniva_colors.dart';

/// Soft, warm espresso-tinted shadows and subtle champagne glows.
///
/// Designed to feel elevated and tactile without heavy grey Material drop
/// shadows that flatten warm ivory and cream palettes.
abstract final class OrnivaShadows {
  /// Whisper-soft lift for standard ivory cards.
  static List<BoxShadow> soft(BuildContext context) {
    final isDark = context.isDarkMode;
    return <BoxShadow>[
      BoxShadow(
        color: (isDark ? const Color(0xFF060403) : OrnivaColors.espresso)
            .withValues(alpha: isDark ? 0.34 : 0.045),
        blurRadius: 18,
        spreadRadius: 0,
        offset: const Offset(0, 8),
      ),
      BoxShadow(
        color: (isDark ? const Color(0xFF060403) : OrnivaColors.espresso)
            .withValues(alpha: isDark ? 0.20 : 0.025),
        blurRadius: 6,
        spreadRadius: 0,
        offset: const Offset(0, 2),
      ),
    ];
  }

  /// Gentle floating elevation for hero banners, dialogs, and bottom sheets.
  static List<BoxShadow> elevated(BuildContext context) {
    final isDark = context.isDarkMode;
    return <BoxShadow>[
      BoxShadow(
        color: (isDark ? const Color(0xFF050302) : OrnivaColors.espresso)
            .withValues(alpha: isDark ? 0.48 : 0.09),
        blurRadius: 32,
        spreadRadius: -2,
        offset: const Offset(0, 14),
      ),
      BoxShadow(
        color: (isDark ? const Color(0xFF050302) : OrnivaColors.bronzeBrown)
            .withValues(alpha: isDark ? 0.25 : 0.04),
        blurRadius: 10,
        spreadRadius: 0,
        offset: const Offset(0, 4),
      ),
    ];
  }

  /// Delicate champagne-gold radiance for signature CTAs and prestige pieces.
  static List<BoxShadow> goldGlow(BuildContext context) {
    final isDark = context.isDarkMode;
    return <BoxShadow>[
      BoxShadow(
        color: OrnivaColors.champagneGold.withValues(
          alpha: isDark ? 0.22 : 0.28,
        ),
        blurRadius: 20,
        spreadRadius: -2,
        offset: const Offset(0, 8),
      ),
    ];
  }

  /// Crisp hairline shadow for pill search bars and floating navigation.
  static List<BoxShadow> subtle(BuildContext context) {
    final isDark = context.isDarkMode;
    return <BoxShadow>[
      BoxShadow(
        color: (isDark ? const Color(0xFF080504) : OrnivaColors.espresso)
            .withValues(alpha: isDark ? 0.28 : 0.035),
        blurRadius: 12,
        offset: const Offset(0, 4),
      ),
    ];
  }
}
