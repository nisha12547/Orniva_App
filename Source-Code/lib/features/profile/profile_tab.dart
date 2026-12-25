import 'package:material_ui/material_ui.dart';

import '../../core/constants/image_credits.dart';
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
    this.viewedCount = 0,
    this.patronName = 'Guest',
    this.onOpenHistory,
    this.onOpenRegional,
    this.onOpenComparison,
  });

  final OrnivaPreferences preferences;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final int savedCount;
  final int viewedCount;
  final String patronName;
  final VoidCallback? onOpenHistory;
  final VoidCallback? onOpenRegional;
  final VoidCallback? onOpenComparison;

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

  void _openImageCredits(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        final ext = sheetContext.ornivaColors;
        return SafeArea(
          top: false,
          child: SizedBox(
            height: MediaQuery.sizeOf(sheetContext).height * 0.72,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                OrnivaSpacing.xl,
                OrnivaSpacing.sm,
                OrnivaSpacing.xl,
                OrnivaSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'PHOTOGRAPH ATTRIBUTION',
                    style: OrnivaTypography.overline(color: ext.goldText),
                  ),
                  const SizedBox(height: OrnivaSpacing.xs),
                  Text(
                    'Image Credits & Licences',
                    style: sheetContext.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: OrnivaSpacing.xs),
                  Text(
                    'Genuine photographs sourced from Wikimedia Commons & open museum archives.',
                    style: sheetContext.textTheme.bodySmall,
                  ),
                  const SizedBox(height: OrnivaSpacing.md),
                  Expanded(
                    child: ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      itemCount: OrnivaImageCredits.all.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: OrnivaSpacing.sm),
                      itemBuilder: (context, index) {
                        final credit = OrnivaImageCredits.all[index];
                        return OrnivaCard(
                          padding: const EdgeInsets.all(OrnivaSpacing.md),
                          child: Row(
                            children: <Widget>[
                              OrnivaJewelleryImage(
                                assetPath: credit.assetPath,
                                width: 48,
                                height: 48,
                                borderRadius: OrnivaRadius.input,
                                fallbackIconSize: 22,
                              ),
                              const SizedBox(width: OrnivaSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      credit.title,
                                      style: context.textTheme.titleSmall,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${credit.author} • ${credit.license}',
                                      style: context.textTheme.bodySmall,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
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
            if (onOpenHistory != null) ...<Widget>[
              const SizedBox(height: OrnivaSpacing.md),
              OrnivaInfoTile(
                icon: Icons.history_rounded,
                title: 'Recently Viewed History',
                subtitle:
                    '$viewedCount unique ${viewedCount == 1 ? 'ornament' : 'ornaments'} recorded locally.',
                onTap: onOpenHistory,
              ),
            ],
            if (onOpenRegional != null) ...<Widget>[
              const SizedBox(height: OrnivaSpacing.md),
              OrnivaInfoTile(
                icon: Icons.public_outlined,
                title: 'Regional Jewellery Explorer',
                subtitle: 'Browse ornaments across 10 Indian heritage states.',
                onTap: onOpenRegional,
              ),
            ],
            if (onOpenComparison != null) ...<Widget>[
              const SizedBox(height: OrnivaSpacing.md),
              OrnivaInfoTile(
                icon: Icons.compare_arrows_rounded,
                title: 'Compare Two Ornaments',
                subtitle: 'Side-by-side material, origin & heritage matrix.',
                onTap: onOpenComparison,
              ),
            ],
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
            OrnivaInfoTile(
              icon: OrnivaIcons.heirloom,
              title: 'Image Credits & Licences',
              subtitle: 'Wikimedia Commons & museum open-access sources.',
              onTap: () => _openImageCredits(context),
            ),
            const SizedBox(height: OrnivaSpacing.md),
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
