import 'package:flutter/material.dart';

import 'app_palette.dart';

/// Static access to the active [AppPalette], switched by `AppPaletteScope`
/// when the theme's brightness changes.
///
/// Prefer `AppPaletteOverride.of(context)` in new widgets: it also follows
/// subtrees drawn in another palette (the night mushaf). Every getter here
/// resolves to a design-system token; the legacy names (`primaryGreen`,
/// `mainBlue`, `secondaryPurple`…) are kept as aliases so old call sites
/// render in the system's colours instead of their own.
class ColorsManager {
  static AppPalette _palette = AppPalette.light;

  static AppPalette get palette => _palette;

  static bool get isDark => _palette.isDark;

  static void usePalette(AppPalette palette) => _palette = palette;

  static Color get primaryPurple => _palette.primaryPurple;

  static Color get primaryGold => _palette.primaryGold;

  static Color get primaryBackground => _palette.primaryBackground;

  static Color get secondaryBackground => _palette.secondaryBackground;

  static Color get cardBackground => _palette.cardBackground;

  /// Behind dialogs and sheets.
  static Color get overlayBackground => _palette.scrim;

  /// Text and icons on the indigo action fill and on the header. White in
  /// both palettes.
  static const Color white = Color(0xFFFFFFFF);

  /// Text drawn on the action fill.
  static const Color inverseText = white;

  /// Ink at full strength, for shadow tints that call `.withOpacity`.
  static const Color black = Color(0xFF1F1A2E);

  static Color get offWhite => _palette.offWhite;

  static Color get lightGray => _palette.lightGray;

  static Color get mediumGray => _palette.mediumGray;

  static Color get gray => _palette.gray;

  static Color get darkGray => _palette.darkGray;

  static Color get primaryText => _palette.primaryText;

  static Color get secondaryText => _palette.secondaryText;

  static Color get disabledText => _palette.disabledText;

  static Color get purpleText => _palette.purpleText;

  static Color get darkPurpleText => _palette.darkPurpleText;

  static Color get elevatedSurface => _palette.elevatedSurface;

  static Color get shimmerBase => _palette.shimmerBase;
  static Color get shimmerHighlight => _palette.shimmerHighlight;

  static Color get primarySoft => _palette.primarySoft;

  static Color get goldSoft => _palette.goldSoft;

  static Color get headerStart => _palette.headerStart;

  static Color get headerEnd => _palette.headerEnd;

  static Color get shadow => _palette.shadow;

  static Color get border => _palette.border;

  static Color get heroBackground => _palette.heroBackground;

  static Color get goldBright => _palette.goldBright;

  static Color get onGoldBright => _palette.onGoldBright;

  static Color get goldInk => _palette.goldInk;

  static Color get successSoft => _palette.successSoft;

  static Color get errorSoft => _palette.errorSoft;

  static Color get coverShadow => _palette.coverShadow;

  static Color get onHeader => _palette.onHeader;

  static Color get onHeaderMuted => _palette.onHeaderMuted;

  static Color get focus => _palette.focus;

  static Color get scrim => _palette.scrim;

  static Color get success => _palette.success;

  static Color get warning => _palette.warning;

  static Color get error => _palette.error;

  static Color get info => _palette.info;

  static Color get hadithAuthentic => _palette.gradeSahih;

  static Color get hadithGood => _palette.gradeHasan;

  static Color get hadithWeak => _palette.gradeDaif;

  // Legacy aliases. Each used to be its own hue; in the design system they
  // all resolve to the one indigo, so gradients built from two of them
  // render as a solid surface.

  static Color get secondaryPurple => _palette.purpleText;

  static Color get lightPurple => _palette.onHeaderMuted;

  static Color get darkPurple => _palette.primaryPurple;

  static Color get accentPurple => _palette.primaryPurple;

  static Color get primaryGreen => primaryPurple;

  static Color get secondaryGreen => secondaryPurple;

  static Color get primaryNavy => darkPurple;

  static Color get accentOrange => primaryGold;

  static Color get mainBlue => primaryPurple;

  static Color get lightBlue => lightPurple;

  static Color get darkBlue => darkPurple;

  static Color withOpacity(Color color, double opacity) {
    return color.withValues(alpha: opacity);
  }

  static List<Color> get primaryColors => [primaryPurple, primaryPurple];

  static List<Color> get accentColors => [
    primaryGold,
    hadithAuthentic,
    hadithGood,
  ];
}
