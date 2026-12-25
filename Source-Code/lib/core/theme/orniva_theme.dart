import 'package:material_ui/material_ui.dart';

import 'orniva_colors.dart';
import 'orniva_spacing.dart';
import 'orniva_typography.dart';

/// Material 3 light & dark themes for **ORNIVA**.
///
/// Combines champagne gold, ivory, cream, beige, and espresso brown palettes
/// with refined `Cormorant Garamond` + `Plus Jakarta Sans` typography and
/// subtle rounded luxury component defaults.
abstract final class OrnivaTheme {
  static ThemeData get light => _buildTheme(isDark: false);
  static ThemeData get dark => _buildTheme(isDark: true);

  static ThemeData _buildTheme({required bool isDark}) {
    final colorScheme = isDark ? _darkColorScheme : _lightColorScheme;
    final ext = isDark
        ? OrnivaColorSchemeExtension.dark
        : OrnivaColorSchemeExtension.light;
    final textTheme = OrnivaTypography.textTheme(isDark: isDark);

    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: isDark
          ? OrnivaColors.darkScaffold
          : OrnivaColors.ivory,
      canvasColor: isDark ? OrnivaColors.darkScaffold : OrnivaColors.ivory,
      dividerColor: ext.hairlineBorder,
      splashColor: ext.goldAccent.withValues(alpha: 0.14),
      highlightColor: ext.goldAccent.withValues(alpha: 0.08),
      extensions: <ThemeExtension<dynamic>>[ext],

      // AppBar
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        backgroundColor: isDark
            ? OrnivaColors.darkScaffold
            : OrnivaColors.ivory,
        surfaceTintColor: Colors.transparent,
        foregroundColor: colorScheme.onSurface,
        iconTheme: IconThemeData(
          color: colorScheme.onSurface,
          size: OrnivaIconSize.md,
        ),
        titleTextStyle: OrnivaTypography.brandWordmark(
          fontSize: 22,
          color: colorScheme.onSurface,
        ),
      ),

      // Cards
      cardTheme: CardThemeData(
        color: ext.cardSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: OrnivaRadius.card,
          side: BorderSide(
            color: ext.hairlineBorder,
            width: OrnivaBorder.hairline,
          ),
        ),
      ),

      // ElevatedButton (luxury dark espresso pill on light, champagne on dark)
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: isDark
              ? OrnivaColors.darkChampagne
              : OrnivaColors.richBrown,
          foregroundColor: isDark
              ? OrnivaColors.espresso
              : OrnivaColors.pureIvory,
          disabledBackgroundColor: ext.subtleSurface,
          disabledForegroundColor: ext.mutedText,
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 15),
          minimumSize: const Size(0, 50),
          shape: RoundedRectangleBorder(borderRadius: OrnivaRadius.button),
          textStyle: OrnivaTypography.buttonLabel(),
        ),
      ),

      // OutlinedButton (delicate hairline border)
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: isDark
              ? OrnivaColors.darkChampagne
              : OrnivaColors.espresso,
          side: BorderSide(
            color: isDark ? OrnivaColors.darkChampagne : OrnivaColors.taupe,
            width: OrnivaBorder.thin,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(borderRadius: OrnivaRadius.button),
          textStyle: OrnivaTypography.buttonLabel(),
        ),
      ),

      // TextButton
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: ext.goldText,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          textStyle: OrnivaTypography.buttonLabel(fontSize: 12.5),
        ),
      ),

      // Inputs
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ext.subtleSurface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 15,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(color: ext.mutedText),
        labelStyle: textTheme.bodyMedium?.copyWith(color: ext.secondaryText),
        floatingLabelStyle: textTheme.labelMedium?.copyWith(
          color: ext.goldText,
          letterSpacing: 1.0,
        ),
        prefixIconColor: ext.goldText,
        suffixIconColor: ext.mutedText,
        border: OutlineInputBorder(
          borderRadius: OrnivaRadius.input,
          borderSide: BorderSide(
            color: ext.hairlineBorder,
            width: OrnivaBorder.hairline,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: OrnivaRadius.input,
          borderSide: BorderSide(
            color: ext.hairlineBorder,
            width: OrnivaBorder.hairline,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: OrnivaRadius.input,
          borderSide: BorderSide(
            color: ext.goldAccent,
            width: OrnivaBorder.medium,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: OrnivaRadius.input,
          borderSide: BorderSide(
            color: colorScheme.error,
            width: OrnivaBorder.thin,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: OrnivaRadius.input,
          borderSide: BorderSide(
            color: colorScheme.error,
            width: OrnivaBorder.medium,
          ),
        ),
      ),

      // Chips
      chipTheme: ChipThemeData(
        backgroundColor: ext.subtleSurface,
        selectedColor: ext.goldTint,
        disabledColor: ext.subtleSurface.withValues(alpha: 0.5),
        side: BorderSide(
          color: ext.hairlineBorder,
          width: OrnivaBorder.hairline,
        ),
        shape: RoundedRectangleBorder(borderRadius: OrnivaRadius.chip),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        labelStyle: textTheme.labelMedium?.copyWith(color: ext.secondaryText),
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(
          color: ext.goldText,
        ),
      ),

      // Bottom NavigationBar
      navigationBarTheme: NavigationBarThemeData(
        height: 70,
        elevation: 0,
        backgroundColor: isDark
            ? OrnivaColors.darkSurface
            : OrnivaColors.pureIvory,
        surfaceTintColor: Colors.transparent,
        indicatorColor: ext.goldTint,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: OrnivaRadius.button,
        ),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: ext.goldText, size: OrnivaIconSize.md);
          }
          return IconThemeData(color: ext.mutedText, size: OrnivaIconSize.md);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return OrnivaTypography.hallmark(
            color: isSelected ? ext.goldText : ext.mutedText,
          ).copyWith(
            fontSize: 10,
            letterSpacing: 0.9,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          );
        }),
      ),

      // Dividers
      dividerTheme: DividerThemeData(
        color: ext.hairlineBorder,
        thickness: OrnivaBorder.hairline,
        space: 1,
      ),

      // Dialogs
      dialogTheme: DialogThemeData(
        backgroundColor: ext.cardSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: OrnivaRadius.cardLarge,
          side: BorderSide(
            color: ext.hairlineBorder,
            width: OrnivaBorder.hairline,
          ),
        ),
        titleTextStyle: textTheme.headlineSmall,
        contentTextStyle: textTheme.bodyMedium,
      ),

      // Bottom Sheet
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: ext.cardSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: OrnivaRadius.sheet),
        showDragHandle: true,
        dragHandleColor: ext.hairlineBorder,
      ),

      // SnackBar
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark
            ? OrnivaColors.darkSurfaceElevated
            : OrnivaColors.espresso,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: OrnivaColors.pureIvory,
        ),
        actionTextColor: OrnivaColors.champagneLight,
        shape: RoundedRectangleBorder(borderRadius: OrnivaRadius.input),
      ),

      // IconTheme
      iconTheme: IconThemeData(
        color: colorScheme.onSurface,
        size: OrnivaIconSize.md,
      ),

      // TabBar
      tabBarTheme: TabBarThemeData(
        labelColor: ext.goldText,
        unselectedLabelColor: ext.mutedText,
        dividerColor: ext.hairlineBorder,
        indicatorColor: ext.goldAccent,
        indicatorSize: TabBarIndicatorSize.label,
        labelStyle: OrnivaTypography.buttonLabel(fontSize: 12),
        unselectedLabelStyle: OrnivaTypography.buttonLabel(fontSize: 12),
      ),

      // Switch
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return isDark ? OrnivaColors.espresso : OrnivaColors.pureIvory;
          }
          return ext.mutedText;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return ext.goldAccent;
          }
          return ext.subtleSurface;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return Colors.transparent;
          }
          return ext.hairlineBorder;
        }),
      ),
    );
  }

  static const ColorScheme _lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: OrnivaColors.richBrown,
    onPrimary: OrnivaColors.pureIvory,
    primaryContainer: OrnivaColors.warmBeige,
    onPrimaryContainer: OrnivaColors.espresso,
    secondary: OrnivaColors.champagneGold,
    onSecondary: OrnivaColors.espresso,
    secondaryContainer: OrnivaColors.champagneTint,
    onSecondaryContainer: OrnivaColors.espresso,
    tertiary: OrnivaColors.antiqueGold,
    onTertiary: OrnivaColors.pureIvory,
    tertiaryContainer: OrnivaColors.cream,
    onTertiaryContainer: OrnivaColors.cocoa,
    error: OrnivaColors.rubyError,
    onError: OrnivaColors.pureIvory,
    errorContainer: OrnivaColors.rubyContainer,
    onErrorContainer: OrnivaColors.rubyError,
    surface: OrnivaColors.ivory,
    onSurface: OrnivaColors.espresso,
    onSurfaceVariant: OrnivaColors.cocoa,
    surfaceContainerLowest: OrnivaColors.pureIvory,
    surfaceContainerLow: OrnivaColors.ivory,
    surfaceContainer: OrnivaColors.cream,
    surfaceContainerHigh: OrnivaColors.warmBeige,
    surfaceContainerHighest: OrnivaColors.sandBeige,
    outline: OrnivaColors.taupe,
    outlineVariant: OrnivaColors.sandBeige,
    shadow: OrnivaColors.espresso,
    scrim: OrnivaColors.espresso,
    inverseSurface: OrnivaColors.espresso,
    onInverseSurface: OrnivaColors.ivory,
    inversePrimary: OrnivaColors.champagneLight,
  );

  static const ColorScheme _darkColorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: OrnivaColors.darkChampagne,
    onPrimary: OrnivaColors.espresso,
    primaryContainer: OrnivaColors.darkSurfaceElevated,
    onPrimaryContainer: OrnivaColors.darkIvoryText,
    secondary: OrnivaColors.champagneGold,
    onSecondary: OrnivaColors.espresso,
    secondaryContainer: Color(0xFF33261A),
    onSecondaryContainer: OrnivaColors.darkChampagne,
    tertiary: OrnivaColors.champagneLight,
    onTertiary: OrnivaColors.espresso,
    tertiaryContainer: OrnivaColors.darkSurfaceElevated,
    onTertiaryContainer: OrnivaColors.darkCreamMuted,
    error: Color(0xFFE08B90),
    onError: Color(0xFF3B0E11),
    errorContainer: Color(0xFF4D1F22),
    onErrorContainer: Color(0xFFF6D2D4),
    surface: OrnivaColors.darkScaffold,
    onSurface: OrnivaColors.darkIvoryText,
    onSurfaceVariant: OrnivaColors.darkCreamMuted,
    surfaceContainerLowest: Color(0xFF100B08),
    surfaceContainerLow: OrnivaColors.darkScaffold,
    surfaceContainer: OrnivaColors.darkSurface,
    surfaceContainerHigh: OrnivaColors.darkSurfaceElevated,
    surfaceContainerHighest: OrnivaColors.darkBorder,
    outline: OrnivaColors.taupe,
    outlineVariant: OrnivaColors.darkBorder,
    shadow: Color(0xFF060403),
    scrim: Color(0xFF000000),
    inverseSurface: OrnivaColors.ivory,
    onInverseSurface: OrnivaColors.espresso,
    inversePrimary: OrnivaColors.richBrown,
  );
}
