import 'package:material_ui/material_ui.dart';

import '../../core/design_system.dart';
import '../../core/storage/orniva_preferences.dart';
import '../design_system_showcase/design_system_showcase_screen.dart';
import '../splash/splash_screen.dart';

/// Returning-user destination reached after the animated splash screen (or
/// after completing onboarding for the first time).
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.preferences,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  final OrnivaPreferences preferences;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  Future<void> _replayWelcomeFlow(BuildContext context) async {
    await preferences.setOnboardingCompleted(false);
    if (!context.mounted) return;
    Navigator.of(context).pushReplacement(
      ornivaSilkRoute<void>(
        SplashScreen(
          preferences: preferences,
          isDarkMode: isDarkMode,
          onToggleTheme: onToggleTheme,
        ),
      ),
    );
  }

  void _openDesignSystem(BuildContext context) {
    Navigator.of(context).push(
      ornivaSilkRoute<void>(
        DesignSystemShowcaseScreen(
          isDarkMode: isDarkMode,
          onToggleTheme: onToggleTheme,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;

    return Scaffold(
      appBar: AppBar(
        title: const OrnivaBrandWordmark(fontSize: 21, showCrest: false),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: OrnivaSpacing.md),
            child: Center(
              child: OrnivaIconButton(
                size: 38,
                icon: isDarkMode ? OrnivaIcons.lightMode : OrnivaIcons.darkMode,
                iconColor: ext.goldText,
                onPressed: onToggleTheme,
                tooltip: isDarkMode
                    ? 'Switch to Ivory Light'
                    : 'Switch to Velvet Dark',
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: OrnivaSpacing.screenPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            OrnivaFadeSlideIn(
              child: OrnivaFeatureCard(
                overline: 'Welcome Back • ORNIVA',
                title: 'Fine Indian Jewellery',
                description:
                    'Your private maison awaits. Explore signature design tokens or revisit the welcome experience anytime.',
                ctaLabel: 'Open Design System',
                onPressed: () => _openDesignSystem(context),
              ),
            ),
            const OrnivaOrnamentalDivider(verticalPadding: OrnivaSpacing.xl),
            const OrnivaSectionHeader(
              overline: 'Maison Preview',
              title: 'Quick Actions',
            ),
            const SizedBox(height: OrnivaSpacing.lg),
            OrnivaInfoTile(
              icon: OrnivaIcons.palette,
              title: 'ORNIVA Design System',
              subtitle: 'Inspect colors, fonts, cards, buttons & animations.',
              onTap: () => _openDesignSystem(context),
            ),
            const SizedBox(height: OrnivaSpacing.md),
            OrnivaInfoTile(
              icon: OrnivaIcons.sparkle,
              title: 'Replay Splash & Onboarding',
              subtitle: 'Resets local onboarding state to preview first launch.',
              onTap: () => _replayWelcomeFlow(context),
            ),
          ],
        ),
      ),
    );
  }
}
