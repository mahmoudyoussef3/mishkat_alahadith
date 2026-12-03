import 'package:flutter/material.dart';

import 'app_palette.dart';

/// Non-colour tokens of the مشكاة design system: type families, spacing,
/// radii, elevation and motion. Colours live in [AppPalette].
///
/// Values are in logical pixels before ScreenUtil scaling; widgets that
/// size with `.w`/`.h`/`.r` apply it at the call site.

/// Type families. Two only: one for the interface, one for sacred text.
abstract final class AppFonts {
  /// IBM Plex Sans Arabic: every interface string.
  static const String ui = 'IBMPlexSansArabic';

  /// Amiri: hadith matn, Quranic and chapter titles. Its tall leading is
  /// deliberate: tashkeel needs room.
  static const String matn = 'Amiri';

  /// Line height of matn as a multiple of its size, kept when readers
  /// scale the text in reading preferences.
  static const double matnHeight = 1.85;
}

/// The 4pt spacing scale. [s4] is the screen gutter and default card
/// padding, [s5] the hadith card padding, [s6] the gap between sections.
abstract final class AppSpacing {
  static const double s1 = 4;
  static const double s2 = 8;
  static const double s3 = 12;
  static const double s4 = 16;
  static const double s5 = 20;
  static const double s6 = 24;
  static const double s8 = 32;

  /// Horizontal padding of every screen.
  static const double gutter = s4;
}

/// Corner radii. Inner radius = outer radius − the padding between them.
abstract final class AppRadius {
  /// Badges, source chips, small icon tiles.
  static const double sm = 8;

  /// Fields, buttons, icon tiles, tab segments.
  static const double md = 14;

  /// Cards, sheets, dialogs.
  static const double lg = 20;

  /// Grade badges, filter pills, the nav indicator.
  static const double pill = 999;
}

/// Minimum interactive sizes.
abstract final class AppSizes {
  /// Smallest touch target on any control.
  static const double touchTarget = 44;

  /// Primary and secondary buttons.
  static const double button = 48;

  /// Text and search fields.
  static const double field = 52;

  /// Filter pills and chips.
  static const double chip = 36;

  /// Grade badges.
  static const double badge = 28;

  /// Standard icon inside controls and rows.
  static const double icon = 22;
}

/// One curve and two durations across the app.
abstract final class AppMotion {
  /// Press feedback, colour and surface changes.
  static const Duration fast = Duration(milliseconds: 120);

  /// Sheets, page content, cross-fades.
  static const Duration base = Duration(milliseconds: 220);

  static const Curve curve = Curves.easeOutCubic;
}

/// Elevation is mostly hairlines; shadows are small, neutral and vanish in
/// the dark palette.
abstract final class AppShadows {
  /// Resting cards.
  static List<BoxShadow> card(AppPalette palette) =>
      palette.isDark
          ? const []
          : const [
            BoxShadow(
              color: Color(0x0F1F1A2E),
              blurRadius: 2,
              offset: Offset(0, 1),
            ),
            BoxShadow(
              color: Color(0x0D1F1A2E),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ];

  /// The bottom bar, sheets and the hadith of the day.
  static List<BoxShadow> raised(AppPalette palette) => [
    BoxShadow(
      color: palette.isDark ? const Color(0x80000000) : const Color(0x292E2566),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];
}

/// Surfaces built from the tokens, shared by cards across features.
abstract final class AppSurfaces {
  /// A resting card: surface-100, hairline border, radius-lg, soft shadow.
  static BoxDecoration card(
    AppPalette palette, {
    double radius = AppRadius.lg,
    bool shadow = true,
  }) => BoxDecoration(
    color: palette.cardBackground,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: palette.border),
    boxShadow: shadow ? AppShadows.card(palette) : null,
  );

  /// The header surface: the app bar and the hadith of the day.
  static BoxDecoration header(
    AppPalette palette, {
    BorderRadius? borderRadius,
  }) => BoxDecoration(
    color: palette.heroBackground,
    borderRadius: borderRadius ?? BorderRadius.circular(AppRadius.lg),
    border:
        palette.isDark ? Border.all(color: palette.border) : null,
  );

  /// A sunken chip or tile: surface-200, no border.
  static BoxDecoration sunken(
    AppPalette palette, {
    double radius = AppRadius.sm,
  }) => BoxDecoration(
    color: palette.lightGray,
    borderRadius: BorderRadius.circular(radius),
  );
}
