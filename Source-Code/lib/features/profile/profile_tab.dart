import 'package:material_ui/material_ui.dart';

import '../../core/design_system.dart';
import '../../core/storage/orniva_preferences.dart';
import '../design_system_showcase/design_system_showcase_screen.dart';
import '../splash/splash_screen.dart';

/// Profile tab — maison membership card, theme preference, design system
/// gallery, and option to replay the splash & onboarding experience.
class ProfileTab extends StatelessWidget {
  const ProfileTab({
    super.key,
    required this.preferences,
    required this.isDarkMode,
    required this.onToggleTheme,
    required this.savedCount,
    this.patronName = 'Guest',
  });

  final OrnivaPreferences preferences;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final int savedCount;
  final String patronName;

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
        title: const Text('PROFILE'),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          OrnivaSpacing.xl,
          OrnivaSpacing.sm,
          OrnivaSpacing.xl,
          OrnivaSpacing.xxxl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            OrnivaCard(
              gradient: ext.heroGradient,
              elevated: true,
              padding: OrnivaSpacing.cardPaddingLarge,
              child: Row(
                children: <Widget>[
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: ext.goldTint,
                      border: Border.all(
                        color: ext.goldAccent,
                        width: OrnivaBorder.thin,
                      ),
                    ),
                    child: Center(
                      child: OrnivaLogoEmblem(
                        size: 38,
                        color: ext.goldText,
                      ),
                    ),
                  ),
                  const SizedBox(width: OrnivaSpacing.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          patronName == 'Guest'
                              ? 'ORNIVA Patron'
                              : patronName,
                          style: context.textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$savedCount saved creations • Stored locally',
                          style: context.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const OrnivaOrnamentalDivider(verticalPadding: OrnivaSpacing.xl),
            const OrnivaSectionHeader(
              overline: 'Preferences',
              title: 'Maison Settings',
            ),
            const SizedBox(height: OrnivaSpacing.lg),
            OrnivaInfoTile(
              icon: isDarkMode ? OrnivaIcons.darkMode : OrnivaIcons.lightMode,
              title: 'Appearance',
              subtitle: isDarkMode
                  ? 'Velvet Espresso (Dark Mode)'
                  : 'Warm Ivory (Light Mode)',
              trailing: Switch(
                value: isDarkMode,
                onChanged: (_) => onToggleTheme(),
              ),
              onTap: onToggleTheme,
            ),
            const SizedBox(height: OrnivaSpacing.md),
            OrnivaInfoTile(
              icon: OrnivaIcons.palette,
              title: 'ORNIVA Design System',
              subtitle: 'Explore colors, typography, cards & components.',
              onTap: () => _openDesignSystem(context),
            ),
            const SizedBox(height: OrnivaSpacing.md),
            OrnivaInfoTile(
              icon: OrnivaIcons.sparkle,
              title: 'Replay Splash & Onboarding',
              subtitle: 'Reset local onboarding state to view first launch.',
              onTap: () => _replayWelcomeFlow(context),
            ),
            const SizedBox(height: OrnivaSpacing.xxl),
            const OrnivaInfoTile(
              icon: OrnivaIcons.lock,
              title: 'Offline-First Privacy',
              subtitle: 'All preferences and saved pieces stay on this device.',
            ),
          ],
        ),
      ),
    );
  }
}
