import 'package:material_ui/material_ui.dart';

import '../core/theme/orniva_colors.dart';
import '../core/theme/orniva_icons.dart';
import '../core/theme/orniva_shadows.dart';
import '../core/theme/orniva_spacing.dart';
import '../core/theme/orniva_typography.dart';

/// Descriptor for one destination in [OrnivaBottomNavBar].
class OrnivaNavDestination {
  const OrnivaNavDestination({
    required this.label,
    required this.icon,
    required this.activeIcon,
    this.isFeatured = false,
    this.badgeCount = 0,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool isFeatured;
  final int badgeCount;
}

/// Bespoke luxury bottom navigation bar for **ORNIVA**.
///
/// Features warm ivory/espresso surface styling, subtle hairline gold border,
/// animated champagne selection pills, a signature elevated **Design Studio**
/// jewel center button, and an optional live badge count on **Saved**.
class OrnivaBottomNavBar extends StatelessWidget {
  const OrnivaBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.savedCount = 0,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final int savedCount;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final destinations = <OrnivaNavDestination>[
      const OrnivaNavDestination(
        label: 'Home',
        icon: OrnivaIcons.home,
        activeIcon: OrnivaIcons.homeFilled,
      ),
      const OrnivaNavDestination(
        label: 'Explore',
        icon: OrnivaIcons.explore,
        activeIcon: OrnivaIcons.exploreFilled,
      ),
      const OrnivaNavDestination(
        label: 'Design Studio',
        icon: OrnivaIcons.sparkle,
        activeIcon: OrnivaIcons.sparkleFilled,
        isFeatured: true,
      ),
      OrnivaNavDestination(
        label: 'Saved',
        icon: OrnivaIcons.wishlist,
        activeIcon: OrnivaIcons.wishlistFilled,
        badgeCount: savedCount,
      ),
      const OrnivaNavDestination(
        label: 'Profile',
        icon: OrnivaIcons.profile,
        activeIcon: OrnivaIcons.profileFilled,
      ),
    ];

    return DecoratedBox(
      decoration: BoxDecoration(
        color: ext.cardSurface,
        border: Border(
          top: BorderSide(
            color: ext.hairlineBorder,
            width: OrnivaBorder.hairline,
          ),
        ),
        boxShadow: OrnivaShadows.elevated(context),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 74,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: OrnivaSpacing.xs,
              vertical: OrnivaSpacing.xs,
            ),
            child: Row(
              children: List<Widget>.generate(destinations.length, (index) {
                final item = destinations[index];
                return Expanded(
                  child: _NavTabItem(
                    destination: item,
                    selected: index == currentIndex,
                    onTap: () => onTap(index),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTabItem extends StatelessWidget {
  const _NavTabItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final OrnivaNavDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    final activeColor = ext.goldText;
    final inactiveColor = ext.mutedText;

    return Semantics(
      selected: selected,
      button: true,
      label: destination.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (destination.isFeatured)
                _FeaturedStudioIcon(
                  selected: selected,
                  icon: selected ? destination.activeIcon : destination.icon,
                )
              else
                AnimatedContainer(
                  duration: OrnivaMotion.standard,
                  curve: OrnivaMotion.silkOut,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: selected ? ext.goldTint : Colors.transparent,
                    borderRadius: OrnivaRadius.chip,
                  ),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: <Widget>[
                      AnimatedScale(
                        scale: selected ? 1.08 : 1.0,
                        duration: OrnivaMotion.standard,
                        curve: OrnivaMotion.silkOut,
                        child: AnimatedSwitcher(
                          duration: OrnivaMotion.quick,
                          child: Icon(
                            selected
                                ? destination.activeIcon
                                : destination.icon,
                            key: ValueKey<bool>(selected),
                            size: 21,
                            color: selected ? activeColor : inactiveColor,
                          ),
                        ),
                      ),
                      if (destination.badgeCount > 0)
                        Positioned(
                          right: -7,
                          top: -4,
                          child: AnimatedContainer(
                            duration: OrnivaMotion.quick,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4.5,
                              vertical: 1.5,
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 15,
                              minHeight: 15,
                            ),
                            decoration: BoxDecoration(
                              color: context.isDarkMode
                                  ? OrnivaColors.darkChampagne
                                  : OrnivaColors.richBrown,
                              borderRadius: OrnivaRadius.chip,
                              border: Border.all(
                                color: ext.cardSurface,
                                width: 1.2,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                destination.badgeCount > 9
                                    ? '9+'
                                    : '${destination.badgeCount}',
                                style: OrnivaTypography.hallmark(
                                  color: context.isDarkMode
                                      ? OrnivaColors.espresso
                                      : OrnivaColors.pureIvory,
                                ).copyWith(
                                  fontSize: 8.5,
                                  letterSpacing: 0,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: AnimatedDefaultTextStyle(
                  duration: OrnivaMotion.quick,
                  style: OrnivaTypography.hallmark(
                    color: selected ? activeColor : inactiveColor,
                  ).copyWith(
                    fontSize: destination.isFeatured ? 8.8 : 9.3,
                    letterSpacing: destination.isFeatured ? 0.45 : 0.65,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                  child: Text(
                    destination.label,
                    maxLines: 1,
                    softWrap: false,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              AnimatedContainer(
                duration: OrnivaMotion.standard,
                curve: OrnivaMotion.silkOut,
                width: selected ? 14 : 0,
                height: 2,
                decoration: BoxDecoration(
                  color: ext.goldAccent,
                  borderRadius: OrnivaRadius.chip,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeaturedStudioIcon extends StatelessWidget {
  const _FeaturedStudioIcon({
    required this.selected,
    required this.icon,
  });

  final bool selected;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final ext = context.ornivaColors;
    return AnimatedScale(
      scale: selected ? 1.07 : 1.0,
      duration: OrnivaMotion.standard,
      curve: OrnivaMotion.silkOut,
      child: AnimatedContainer(
        duration: OrnivaMotion.standard,
        curve: OrnivaMotion.silkOut,
        width: 40,
        height: 32,
        decoration: BoxDecoration(
          gradient: selected ? OrnivaColors.champagneGradient : null,
          color: selected ? null : ext.subtleSurface,
          borderRadius: OrnivaRadius.chip,
          border: Border.all(
            color: selected
                ? OrnivaColors.champagneDeep.withValues(alpha: 0.45)
                : ext.goldAccent.withValues(alpha: 0.48),
            width: OrnivaBorder.thin,
          ),
          boxShadow: selected ? OrnivaShadows.goldGlow(context) : const [],
        ),
        child: Icon(
          icon,
          size: 19,
          color: selected ? OrnivaColors.espresso : ext.goldText,
        ),
      ),
    );
  }
}
