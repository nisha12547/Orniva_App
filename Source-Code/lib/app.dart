import 'package:material_ui/material_ui.dart';

import 'core/design_system.dart';
import 'core/storage/orniva_preferences.dart';
import 'features/splash/splash_screen.dart';

/// Root application widget configuring **ORNIVA**'s luxury Material 3 light
/// and dark themes and starting on the animated [SplashScreen].
class OrnivaApp extends StatefulWidget {
  const OrnivaApp({
    super.key,
    this.preferences,
    this.splashDuration = const Duration(milliseconds: 2500),
  });

  final OrnivaPreferences? preferences;
  final Duration splashDuration;

  @override
  State<OrnivaApp> createState() => _OrnivaAppState();
}

class _OrnivaAppState extends State<OrnivaApp> {
  ThemeMode _themeMode = ThemeMode.light;
  late final OrnivaPreferences _preferences =
      widget.preferences ?? OrnivaPreferences();

  @override
  void initState() {
    super.initState();
    _hydrateThemeMode();
  }

  Future<void> _hydrateThemeMode() async {
    final isDark = await _preferences.getDarkMode();
    if (!mounted) return;
    setState(() {
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    });
  }

  void _toggleTheme() {
    final nextDark = _themeMode != ThemeMode.dark;
    setState(() {
      _themeMode = nextDark ? ThemeMode.dark : ThemeMode.light;
    });
    _preferences.setDarkMode(nextDark);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ORNIVA',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: OrnivaTheme.light,
      darkTheme: OrnivaTheme.dark,
      themeAnimationDuration: OrnivaMotion.standard,
      themeAnimationCurve: OrnivaMotion.smooth,
      home: SplashScreen(
        preferences: _preferences,
        isDarkMode: _themeMode == ThemeMode.dark,
        onToggleTheme: _toggleTheme,
        displayDuration: widget.splashDuration,
      ),
    );
  }
}
