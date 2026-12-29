import 'package:flutter/material.dart';
import 'package:mishkat_almasabih/core/helpers/hadith_grade.dart';

/// Colour tokens of the مشكاة design system, in a light ("رَقّ", paper)
/// and a dark ("ليل", night) palette.
///
/// The website's warm paper and charcoal palettes provide the surface,
/// border and text colours for light and dark mode.
/// * royal violet ([primaryPurple], [purpleText]), the logo's family, acts:
///   buttons, links, the active tab, and draws the header;
/// * gold ([primaryGold], [goldSoft]), the lamp's brass and the mushaf's
///   illumination, means Quran and the lamp motif, and stays off buttons;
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

  /// `header`-strength violet text: titles on [primarySoft], quoted speech.
  final Color darkPurpleText;

  /// `primary` as text and icons: links, inline actions, the active tab.
  final Color purpleText;

  /// `grade-hasan` text, kept under its legacy name.
  final Color hadithGood;

  /// `accent` (gold): Quran entry points, the lamp, ayah markers.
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

  /// The lamp's gold as drawn on [heroBackground].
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

  /// `grade-hasan` as text or icon; amber, a browner step than the gold
  /// accent. The badge's word and icon tell it apart.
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

  /// رَقّ (light): the website’s warm paper and violet brand palette.
  static const AppPalette light = AppPalette._(
    brightness: Brightness.light,
    primaryPurple: Color(0xFF7440E9),
    darkPurpleText: Color(0xFF5B2FC4),
    purpleText: Color(0xFF5B2FC4),
    hadithGood: Color(0xFF8A651F),
    primaryGold: Color(0xFF795D33),
    success: Color(0xFF2F7959),
    warning: Color(0xFF8A651F),
    error: Color(0xFFB23B3B),
    info: Color(0xFF3B5BDB),
    primaryBackground: Color(0xFFF3EEE5),
    secondaryBackground: Color(0xFFFAF7F2),
    offWhite: Color(0xFFF3EEE5),
    cardBackground: Color(0xFFFFFDF9),
    elevatedSurface: Color(0xFFFFFDF9),
    lightGray: Color(0xFFECE5D9),
    mediumGray: Color(0xFFD6CBBB),
    gray: Color(0xFF6E675C),
    darkGray: Color(0xFF6E675C),
    primaryText: Color(0xFF1F1D1A),
    secondaryText: Color(0xFF6E675C),
    disabledText: Color(0xFF948B7D),
    shimmerBase: Color(0xFFECE5D9),
    shimmerHighlight: Color(0xFFFAF7F2),
    primarySoft: Color(0xFFF0EBFD),
    goldSoft: Color(0xFFF5EEE1),
    headerStart: Color(0xFF5B2FC4),
    headerEnd: Color(0xFF5B2FC4),
    shadow: Color(0x0A1D1B18),
    border: Color(0xFFE5DED2),
    heroBackground: Color(0xFF5B2FC4),
    goldBright: Color(0xFFE3C27A),
    onGoldBright: Color(0xFF2E2108),
    goldInk: Color(0xFF795D33),
    successSoft: Color(0xFFE9F4EE),
    errorSoft: Color(0xFFFBEAEA),
    coverShadow: Color(0x661D1B18),
    featuredBorder: Color(0xFFE5DED2),
    featuredInnerBorder: Color(0xFFE5DED2),
    featuredWash: Color(0xFFFFFDF9),
    featuredGlow: Color(0x00000000),
    ornament: Color(0xFFE6D5AA),
    ornamentInk: Color(0xFF795D33),
    sand: Color(0xFFCDB48A),
    sandSoft: Color(0xFFEFE5D2),
    sandInk: Color(0xFF9E8254),
    gradeSahih: Color(0xFF2F7959),
    gradeSahihSoft: Color(0xFFE9F4EE),
    gradeHasan: Color(0xFF8A651F),
    gradeHasanSoft: Color(0xFFFBF3DF),
    gradeDaif: Color(0xFFB23B3B),
    gradeDaifSoft: Color(0xFFFBEAEA),
    onHeader: Color(0xFFFFFFFF),
    onHeaderMuted: Color(0xFFF0EBFD),
    focus: Color(0xFF7440E9),
    scrim: Color(0x7A1A140C),
  );

  /// ليل (dark): the website’s charcoal surfaces and lavender accents.
  /// The action fill adapts the website’s violet for contrast with white
  /// labels and charcoal surfaces. The dark-mode brand lavender is used for ink.
  static const AppPalette dark = AppPalette._(
    brightness: Brightness.dark,
    primaryPurple: Color(0xFF8050EB),
    darkPurpleText: Color(0xFFB39AF5),
    purpleText: Color(0xFF9B7BF0),
    hadithGood: Color(0xFFD9B96A),
    primaryGold: Color(0xFFC2A878),
    success: Color(0xFF6EC9A3),
    warning: Color(0xFFD9B96A),
    error: Color(0xFFEF9A9A),
    info: Color(0xFF8FA8F2),
    primaryBackground: Color(0xFF101012),
    secondaryBackground: Color(0xFF121214),
    offWhite: Color(0xFF1B1B1F),
    cardBackground: Color(0xFF17171A),
    elevatedSurface: Color(0xFF1A1A1E),
    lightGray: Color(0xFF232329),
    mediumGray: Color(0xFF3B3A40),
    gray: Color(0xFFA7A094),
    darkGray: Color(0xFFD8D3CA),
    primaryText: Color(0xFFEDE9E1),
    secondaryText: Color(0xFFA7A094),
    disabledText: Color(0xFF7F786D),
    shimmerBase: Color(0xFF1B1B1F),
    shimmerHighlight: Color(0xFF232329),
    primarySoft: Color(0xFF241E36),
    goldSoft: Color(0xFF2A251D),
    headerStart: Color(0xFF241E36),
    headerEnd: Color(0xFF241E36),
    shadow: Color(0x33000000),
    border: Color(0xFF2C2B30),
    heroBackground: Color(0xFF241E36),
    goldBright: Color(0xFFE3C27A),
    onGoldBright: Color(0xFF2E2108),
    goldInk: Color(0xFFC2A878),
    successSoft: Color(0xFF16281F),
    errorSoft: Color(0xFF2C1A1A),
    coverShadow: Color(0x99000000),
    featuredBorder: Color(0xFF2C2B30),
    featuredInnerBorder: Color(0xFF2C2B30),
    featuredWash: Color(0xFF17171A),
    featuredGlow: Color(0x00000000),
    ornament: Color(0xFF5E4C26),
    ornamentInk: Color(0xFFC2A878),
    sand: Color(0xFF7E6C4F),
    sandSoft: Color(0xFF26211B),
    sandInk: Color(0xFFC4AA7E),
    gradeSahih: Color(0xFF6EC9A3),
    gradeSahihSoft: Color(0xFF16281F),
    gradeHasan: Color(0xFFD9B96A),
    gradeHasanSoft: Color(0xFF2A2317),
    gradeDaif: Color(0xFFEF9A9A),
    gradeDaifSoft: Color(0xFF2C1A1A),
    onHeader: Color(0xFFEDE9E1),
    onHeaderMuted: Color(0xFFD8D3CA),
    focus: Color(0xFF9B7BF0),
    scrim: Color(0x99000000),
  );
}
