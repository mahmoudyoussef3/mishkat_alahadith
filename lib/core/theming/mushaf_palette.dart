import 'package:flutter/painting.dart';
import 'package:mushaf_text/mushaf_text.dart';

import 'app_palette.dart';

/// The mushaf page in the app's colours: the reading surface as paper, the
/// app's ink for the text, sand for the page frame and the surah banners'
/// ground and rule, the orchid accent for banner titles and ayah rosettes,
/// and a brand wash behind a selected ayah.
abstract final class MushafPalette {
  static final MushafColors light = _from(AppPalette.light);

  /// Keeps the package's night tajweed colours, which are lifted towards
  /// white so the rules stay legible on dark paper.
  static final MushafColors dark = _from(
    AppPalette.dark,
    tajweed: MushafColors.dark.tajweedOverrides,
  );

  /// The page drawn in [palette]'s brightness.
  static MushafColors of(AppPalette palette) => palette.isDark ? dark : light;

  static MushafColors _from(
    AppPalette palette, {
    Map<TajweedRule, Color> tajweed = const {},
  }) {
    final paper = palette.secondaryBackground;
    // An opaque blend: the page paints it over its own paper.
    Color over(Color color, double alpha) =>
        Color.alphaBlend(color.withValues(alpha: alpha), paper);

    return MushafColors(
      paper: paper,
      ink: palette.primaryText,
      accent: palette.goldInk,
      // Sand, a deeper step of the paper, so the frame sits with the page
      // instead of outweighing the text it surrounds.
      banner: palette.sandSoft,
      gold: palette.sand,
      highlight: over(palette.primaryPurple, 0.16),
      tajweedOverrides: tajweed,
    );
  }
}
