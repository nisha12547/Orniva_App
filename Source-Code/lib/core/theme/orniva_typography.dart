import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'orniva_colors.dart';

/// Editorial luxury typography pairing for **ORNIVA**.
///
/// - **Display & Headings**: `Cormorant Garamond` — a classic high-contrast
///   serif reminiscent of royal Indian fine-jewellery houses.
/// - **Body & UI**: `Plus Jakarta Sans` — crisp, airy geometric sans for
///   flawless legibility on prices, hallmarks, specs, and controls.
abstract final class OrnivaTypography {
  /// Builds the complete Material 3 [TextTheme] for the requested brightness.
  static TextTheme textTheme({required bool isDark}) {
    final primary =
        isDark ? OrnivaColors.darkIvoryText : OrnivaColors.espresso;
    final secondary =
        isDark ? OrnivaColors.darkCreamMuted : OrnivaColors.cocoa;
    final muted = isDark ? OrnivaColors.taupe : OrnivaColors.bronzeBrown;

    return TextTheme(
      // Editorial display scale (Cormorant Garamond)
      displayLarge: GoogleFonts.cormorantGaramond(
        fontSize: 48,
        fontWeight: FontWeight.w500,
        height: 1.08,
        letterSpacing: 1.2,
        color: primary,
      ),
      displayMedium: GoogleFonts.cormorantGaramond(
        fontSize: 38,
        fontWeight: FontWeight.w500,
        height: 1.12,
        letterSpacing: 0.8,
        color: primary,
      ),
      displaySmall: GoogleFonts.cormorantGaramond(
        fontSize: 32,
        fontWeight: FontWeight.w600,
        height: 1.16,
        letterSpacing: 0.5,
        color: primary,
      ),
      headlineLarge: GoogleFonts.cormorantGaramond(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: 0.4,
        color: primary,
      ),
      headlineMedium: GoogleFonts.cormorantGaramond(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        height: 1.24,
        letterSpacing: 0.3,
        color: primary,
      ),
      headlineSmall: GoogleFonts.cormorantGaramond(
        fontSize: 21,
        fontWeight: FontWeight.w600,
        height: 1.28,
        letterSpacing: 0.25,
        color: primary,
      ),

      // Balanced UI & Card titles (Plus Jakarta Sans)
      titleLarge: GoogleFonts.plusJakartaSans(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.32,
        letterSpacing: -0.1,
        color: primary,
      ),
      titleMedium: GoogleFonts.plusJakartaSans(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.35,
        letterSpacing: 0.05,
        color: primary,
      ),
      titleSmall: GoogleFonts.plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.38,
        letterSpacing: 0.1,
        color: primary,
      ),

      // Readable body copy
      bodyLarge: GoogleFonts.plusJakartaSans(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.55,
        letterSpacing: 0.1,
        color: secondary,
      ),
      bodyMedium: GoogleFonts.plusJakartaSans(
        fontSize: 13.5,
        fontWeight: FontWeight.w400,
        height: 1.5,
        letterSpacing: 0.12,
        color: secondary,
      ),
      bodySmall: GoogleFonts.plusJakartaSans(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.45,
        letterSpacing: 0.15,
        color: muted,
      ),

      // Crisp labels & microcopy
      labelLarge: GoogleFonts.plusJakartaSans(
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: 1.0,
        color: primary,
      ),
      labelMedium: GoogleFonts.plusJakartaSans(
        fontSize: 11.5,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: 0.9,
        color: secondary,
      ),
      labelSmall: GoogleFonts.plusJakartaSans(
        fontSize: 10.5,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: 1.2,
        color: muted,
      ),
    );
  }

  // ── Signature Brand & Domain Text Styles ────────────────────────────────────
  /// Wide-tracked luxury wordmark used for **ORNIVA**.
  static TextStyle brandWordmark({
    double fontSize = 28,
    Color? color,
  }) =>
      GoogleFonts.cormorantGaramond(
        fontSize: fontSize,
        fontWeight: FontWeight.w600,
        letterSpacing: fontSize * 0.28,
        height: 1.0,
        color: color,
      );

  /// Refined uppercase overline (e.g. "HERITAGE COLLECTION • 22K").
  static TextStyle overline({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 10.5,
        fontWeight: FontWeight.w600,
        letterSpacing: 2.2,
        height: 1.2,
        color: color,
      );

  /// Prominent jewellery price display (supports tabular numerals & `₹`).
  static TextStyle priceTag({
    double fontSize = 20,
    Color? color,
  }) =>
      GoogleFonts.cormorantGaramond(
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.4,
        height: 1.1,
        fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
        color: color,
      );

  /// Compact price tag for dense product grids.
  static TextStyle priceTagSmall({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 14.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.1,
        height: 1.2,
        fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
        color: color,
      );

  /// Italic editorial quote style for heritage storytelling.
  static TextStyle editorialQuote({
    double fontSize = 18,
    Color? color,
  }) =>
      GoogleFonts.cormorantGaramond(
        fontSize: fontSize,
        fontStyle: FontStyle.italic,
        fontWeight: FontWeight.w500,
        height: 1.45,
        letterSpacing: 0.2,
        color: color,
      );

  /// Crisp hallmark & purity micro-badge style (e.g. "BIS 916").
  static TextStyle hallmark({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 9.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.3,
        height: 1.0,
        color: color,
      );

  /// Button uppercase-ready refined label.
  static TextStyle buttonLabel({
    double fontSize = 13.5,
    Color? color,
  }) =>
      GoogleFonts.plusJakartaSans(
        fontSize: fontSize,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.15,
        height: 1.1,
        color: color,
      );
}
