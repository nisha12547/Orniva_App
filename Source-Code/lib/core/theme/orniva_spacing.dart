import 'package:material_ui/material_ui.dart';

/// Consistent spacing, radius, stroke, icon size, and motion tokens for ORNIVA.
abstract final class OrnivaSpacing {
  // ── 4pt / 8pt Spacing Scale ─────────────────────────────────────────────────
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const double section = 40;
  static const double hero = 56;

  // ── Standard Screen Insets ──────────────────────────────────────────────────
  static const EdgeInsets screenPadding = EdgeInsets.symmetric(
    horizontal: xl,
    vertical: lg,
  );
  static const EdgeInsets cardPadding = EdgeInsets.all(lg);
  static const EdgeInsets cardPaddingLarge = EdgeInsets.all(xl);
  static const EdgeInsets compactPadding = EdgeInsets.symmetric(
    horizontal: md,
    vertical: sm,
  );
}

/// Rounded corner tokens giving ORNIVA a calm, sculptural silhouette.
abstract final class OrnivaRadius {
  static const double xs = 6;
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 18;
  static const double xl = 24;
  static const double xxl = 32;
  static const double pill = 999;

  static final BorderRadius card = BorderRadius.circular(lg);
  static final BorderRadius cardLarge = BorderRadius.circular(xl);
  static final BorderRadius button = BorderRadius.circular(pill);
  static final BorderRadius input = BorderRadius.circular(md);
  static final BorderRadius chip = BorderRadius.circular(pill);
  static final BorderRadius badge = BorderRadius.circular(xs);
  static final BorderRadius sheet = const BorderRadius.vertical(
    top: Radius.circular(xxl),
  );
}

/// Subtle hairline stroke widths suited to fine-jewellery editorial layouts.
abstract final class OrnivaBorder {
  static const double hairline = 0.8;
  static const double thin = 1.0;
  static const double medium = 1.4;
}

/// Consistent icon scale across cards, buttons, toolbars, and navigation.
abstract final class OrnivaIconSize {
  static const double xs = 14;
  static const double sm = 18;
  static const double md = 22;
  static const double lg = 26;
  static const double xl = 34;
  static const double hero = 48;
}

/// Calm, graceful animation durations and easing curves.
abstract final class OrnivaMotion {
  static const Duration quick = Duration(milliseconds: 160);
  static const Duration standard = Duration(milliseconds: 280);
  static const Duration graceful = Duration(milliseconds: 460);
  static const Duration editorial = Duration(milliseconds: 680);
  static const Duration shimmer = Duration(milliseconds: 1500);

  /// Refined deceleration curve resembling silk settling into place.
  static const Curve silkOut = Cubic(0.22, 1.0, 0.36, 1.0);

  /// Smooth symmetrical ease for theme switches and state transitions.
  static const Curve smooth = Curves.easeInOutCubic;

  /// Tactile gentle bounce-free press curve.
  static const Curve press = Curves.easeOutCubic;
}
