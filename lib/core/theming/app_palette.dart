import 'package:flutter/material.dart';
import 'package:mishkat_almasabih/core/helpers/hadith_grade.dart';

/// Colour tokens of the مشكاة design system, in a light ("رَقّ", parchment)
/// and a dark ("ليل", night ink) palette.
///
/// One parchment ramp carries every surface, border and text role; colour
/// is reserved for meaning:
/// * indigo ([primaryPurple], [purpleText]) acts: buttons, links, the
///   active tab;
/// * orchid ([primaryGold], [goldSoft]), a warmer step of the same purple
///   family, means Quran and the lamp motif, and stays off buttons. The
///   `gold` field names are kept from before the accent was changed;
/// * grade colours appear only inside a grade badge.
///
/// Field names predate the design system and are kept so the 1,700+ call
/// sites keep compiling; the doc comment on each names its design token.
@immutable
class AppPalette {
  final Brightness brightness;

  /// `primary`: the action fill (buttons, switches, active indicators).
  /// White text sits on it in both themes.
  final Color primaryPurple;

  /// `header`-strength indigo text: titles on [primarySoft], quoted speech.
  final Color darkPurpleText;

  /// `primary` as text and icons: links, inline actions, the active tab.
  final Color purpleText;

  /// `grade-hasan` text, kept under its legacy name.
  final Color hadithGood;

  /// `accent` (orchid): Quran entry points, the lamp, ayah markers.
  /// Text-safe on cards and on [goldSoft].
  final Color primaryGold;
  final Color success;
  final Color warning;
  final Color error;
  final Color info;

  /// A step deeper than the page: drawer, sunken page areas.
  final Color primaryBackground;

  /// `surface-50`: the page.
  final Color secondaryBackground;

  /// Between the page and [lightGray]: grouped backgrounds.
  final Color offWhite;

  /// `surface-100`: cards, fields, the bottom bar.
  final Color cardBackground;

  /// Sheets, dialogs and menus; one step above [cardBackground].
  final Color elevatedSurface;

  /// `surface-200`: sunken chips, tracks, pressed states, skeletons.
  final Color lightGray;

  /// `border` at full strength: dividers and outlines.
  final Color mediumGray;

  /// `ink-subtle`: placeholders, counts, timestamps, inactive icons.
  final Color gray;

  /// `ink-muted` for icons.
  final Color darkGray;

  /// `ink`: primary text and hadith matn.
  final Color primaryText;

  /// `ink-muted`: narrators, authors, subtitles.
  final Color secondaryText;
  final Color disabledText;

  final Color shimmerBase;
  final Color shimmerHighlight;

  /// `primary-soft`: icon tiles, selected chips, the nav indicator.
  final Color primarySoft;

  /// `accent-soft`: Mushaf card ground, accent icon tiles, "today"
  /// highlights.
  final Color goldSoft;

  /// The header surface. Both stops are the same solid colour: the design
  /// system draws headers flat, so legacy gradients render solid.
  final Color headerStart;
  final Color headerEnd;

  /// Shadow tint; near-invisible in dark mode, where borders carry elevation.
  final Color shadow;

  /// `border`: hairline around cards, fields and outlined buttons.
  final Color border;

  /// `header`: the app bar and the hadith of the day. Always paired with
  /// [onHeader] text.
  final Color heroBackground;

  /// The lamp's orchid as drawn on [heroBackground].
  final Color goldBright;

  /// Text on [goldBright]; dark in both themes.
  final Color onGoldBright;

  /// Text and icons drawn on [goldSoft].
  final Color goldInk;

  /// Fill behind the authentic ("sahih") grade and other success states.
  final Color successSoft;

  /// Fill behind the weak ("daif") grade and other error states.
  final Color errorSoft;

  /// Drop shadow under book covers.
  final Color coverShadow;

  /// Frame around featured cards drawn on the page (not on the header).
  final Color featuredBorder;

  /// Rule between a featured card and its footer actions.
  final Color featuredInnerBorder;

  /// Ground of a featured card drawn on the page. Solid: no washes.
  final Color featuredWash;

  /// Kept for callers that still pass a glow; transparent in both themes.
  final Color featuredGlow;

  /// The arch motif drawn as a watermark.
  final Color ornament;

  /// Accent glyphs beside sources and dividers.
  final Color ornamentInk;

  /// `sand`: the mushaf page's illuminated frame and the rule around its
  /// surah banners, a deeper step of the parchment rather than an accent.
  final Color sand;

  /// `sand-soft`: ground of the mushaf frame's band and of surah banners.
  final Color sandSoft;

  /// `sand-ink`: sand at control strength, e.g. the page scrubber's thumb.
  /// Visible (3:1) on cards.
  final Color sandInk;

  /// `grade-sahih` as text or icon.
  final Color gradeSahih;

  /// `grade-sahih-soft`.
  final Color gradeSahihSoft;

  /// `grade-hasan` as text or icon; amber, so a grade never reads as the
  /// Quran accent.
  final Color gradeHasan;

  /// `grade-hasan-soft`.
  final Color gradeHasanSoft;

  /// `grade-daif` as text or icon.
  final Color gradeDaif;

  /// `grade-daif-soft`.
  final Color gradeDaifSoft;

  /// `on-header`: titles and icons on [heroBackground].
  final Color onHeader;

  /// `on-header-muted`: taglines and meta on [heroBackground].
  final Color onHeaderMuted;

  /// `focus`: the 2px ring on focused controls.
  final Color focus;

  /// `scrim`: behind sheets and the drawer.
  final Color scrim;

  const AppPalette._({
    required this.brightness,
    required this.primaryPurple,
    required this.darkPurpleText,
    required this.purpleText,
    required this.hadithGood,
    required this.primaryGold,
    required this.success,
    required this.warning,
    required this.error,
    required this.info,
    required this.primaryBackground,
    required this.secondaryBackground,
    required this.offWhite,
    required this.cardBackground,
    required this.elevatedSurface,
    required this.lightGray,
    required this.mediumGray,
    required this.gray,
    required this.darkGray,
    required this.primaryText,
    required this.secondaryText,
    required this.disabledText,
    required this.shimmerBase,
    required this.shimmerHighlight,
    required this.primarySoft,
    required this.goldSoft,
    required this.headerStart,
    required this.headerEnd,
    required this.shadow,
    required this.border,
    required this.heroBackground,
    required this.goldBright,
    required this.onGoldBright,
    required this.goldInk,
    required this.successSoft,
    required this.errorSoft,
    required this.coverShadow,
    required this.featuredBorder,
    required this.featuredInnerBorder,
    required this.featuredWash,
    required this.featuredGlow,
    required this.ornament,
    required this.ornamentInk,
    required this.sand,
    required this.sandSoft,
    required this.sandInk,
    required this.gradeSahih,
    required this.gradeSahihSoft,
    required this.gradeHasan,
    required this.gradeHasanSoft,
    required this.gradeDaif,
    required this.gradeDaifSoft,
    required this.onHeader,
    required this.onHeaderMuted,
    required this.focus,
    required this.scrim,
  });

  bool get isDark => brightness == Brightness.dark;

  /// Text and icon colour of a [grade] badge.
  Color gradeAccent(HadithGrade grade) => switch (grade) {
    HadithGrade.sahih => gradeSahih,
    HadithGrade.hasan => gradeHasan,
    HadithGrade.daif => gradeDaif,
  };

  /// Fill behind a [grade] badge, paired with [gradeAccent].
  Color gradeSoft(HadithGrade grade) => switch (grade) {
    HadithGrade.sahih => gradeSahihSoft,
    HadithGrade.hasan => gradeHasanSoft,
    HadithGrade.daif => gradeDaifSoft,
  };

  /// رَقّ: warm parchment and iron-gall ink. No pure white surface and no
  /// pure black text; body text sits at 15:1 on the page.
  static const AppPalette light = AppPalette._(
    brightness: Brightness.light,
    primaryPurple: Color(0xFF3B2F7A),
    darkPurpleText: Color(0xFF2E2566),
    purpleText: Color(0xFF3B2F7A),
    hadithGood: Color(0xFF8A5A12),
    primaryGold: Color(0xFF7A3E9D),
    success: Color(0xFF1E6B47),
    warning: Color(0xFFA35F0F),
    error: Color(0xFFA33A2C),
    info: Color(0xFF2D6AA6),
    primaryBackground: Color(0xFFF2EDE2),
    secondaryBackground: Color(0xFFF7F3EA),
    offWhite: Color(0xFFF3EEE4),
    cardBackground: Color(0xFFFFFDF8),
    elevatedSurface: Color(0xFFFFFEFB),
    lightGray: Color(0xFFEFE9DC),
    mediumGray: Color(0xFFE2DACA),
    gray: Color(0xFF736B80),
    darkGray: Color(0xFF5E566C),
    primaryText: Color(0xFF1F1A2E),
    secondaryText: Color(0xFF5E566C),
    disabledText: Color(0xFFADA6B7),
    shimmerBase: Color(0xFFEFE9DC),
    shimmerHighlight: Color(0xFFF8F4EC),
    primarySoft: Color(0xFFECE8F7),
    goldSoft: Color(0xFFF4ECF8),
    headerStart: Color(0xFF2E2566),
    headerEnd: Color(0xFF2E2566),
    shadow: Color(0x141F1A2E),
    border: Color(0xFFE2DACA),
    heroBackground: Color(0xFF2E2566),
    goldBright: Color(0xFFE0B4F5),
    onGoldBright: Color(0xFF2A1240),
    goldInk: Color(0xFF5B2A78),
    successSoft: Color(0xFFE3F1E9),
    errorSoft: Color(0xFFF7E3DF),
    coverShadow: Color(0x661F1A2E),
    featuredBorder: Color(0xFFE2DACA),
    featuredInnerBorder: Color(0xFFE2DACA),
    featuredWash: Color(0xFFFFFDF8),
    featuredGlow: Color(0x00000000),
    ornament: Color(0xFFD8C2EA),
    ornamentInk: Color(0xFF7A3E9D),
    sand: Color(0xFFCDB48A),
    sandSoft: Color(0xFFEFE5D2),
    sandInk: Color(0xFF9E8254),
    gradeSahih: Color(0xFF1E6B47),
    gradeSahihSoft: Color(0xFFE3F1E9),
    gradeHasan: Color(0xFF8A5A12),
    gradeHasanSoft: Color(0xFFF6ECD9),
    gradeDaif: Color(0xFFA33A2C),
    gradeDaifSoft: Color(0xFFF7E3DF),
    onHeader: Color(0xFFFFFFFF),
    onHeaderMuted: Color(0xFFD9C7F5),
    focus: Color(0xFF6B5BD6),
    scrim: Color(0x7A14121C),
  );

  /// ليل: warm night ink rather than black. Surfaces step up in lightness,
  /// shadows fade out and hairlines carry the edges.
  ///
  /// The action fill ([primaryPurple]) stays a mid indigo so the white text
  /// used on buttons across the app keeps 4.9:1; indigo as text and icons
  /// ([purpleText]) is the system's light lavender.
  static const AppPalette dark = AppPalette._(
    brightness: Brightness.dark,
    primaryPurple: Color(0xFF6E5ED8),
    darkPurpleText: Color(0xFFD2C8F7),
    purpleText: Color(0xFFB7A8F0),
    hadithGood: Color(0xFFE2B566),
    primaryGold: Color(0xFFD6AEF2),
    success: Color(0xFF7BC9A0),
    warning: Color(0xFFD9A05A),
    error: Color(0xFFE47F74),
    info: Color(0xFF7AA9D9),
    primaryBackground: Color(0xFF110F18),
    secondaryBackground: Color(0xFF14121C),
    offWhite: Color(0xFF1A1724),
    cardBackground: Color(0xFF1E1B29),
    elevatedSurface: Color(0xFF24202F),
    lightGray: Color(0xFF282436),
    mediumGray: Color(0xFF363146),
    gray: Color(0xFF958DA3),
    darkGray: Color(0xFFB5ADC2),
    primaryText: Color(0xFFF2EDE3),
    secondaryText: Color(0xFFB5ADC2),
    disabledText: Color(0xFF5D5868),
    shimmerBase: Color(0xFF232030),
    shimmerHighlight: Color(0xFF2C2839),
    primarySoft: Color(0xFF2A2445),
    goldSoft: Color(0xFF2C2238),
    headerStart: Color(0xFF1C1930),
    headerEnd: Color(0xFF1C1930),
    shadow: Color(0x33000000),
    border: Color(0xFF363146),
    heroBackground: Color(0xFF1C1930),
    goldBright: Color(0xFFE0B4F5),
    onGoldBright: Color(0xFF2A1240),
    goldInk: Color(0xFFEBD3FA),
    successSoft: Color(0xFF1A2E24),
    errorSoft: Color(0xFF33201D),
    coverShadow: Color(0x99000000),
    featuredBorder: Color(0xFF363146),
    featuredInnerBorder: Color(0xFF363146),
    featuredWash: Color(0xFF1E1B29),
    featuredGlow: Color(0x00000000),
    ornament: Color(0xFF6B4C86),
    ornamentInk: Color(0xFFD6AEF2),
    sand: Color(0xFF7E6C4F),
    sandSoft: Color(0xFF26211B),
    sandInk: Color(0xFFC4AA7E),
    gradeSahih: Color(0xFF7BC9A0),
    gradeSahihSoft: Color(0xFF1A2E24),
    gradeHasan: Color(0xFFE2B566),
    gradeHasanSoft: Color(0xFF2E2414),
    gradeDaif: Color(0xFFF0948A),
    gradeDaifSoft: Color(0xFF33201D),
    onHeader: Color(0xFFF2EDE3),
    onHeaderMuted: Color(0xFFB9AEDC),
    focus: Color(0xFFC9BDF7),
    scrim: Color(0x99000000),
  );
}
