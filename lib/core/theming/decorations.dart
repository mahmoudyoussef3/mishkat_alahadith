import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'colors.dart';
import 'mishkat_tokens.dart';

/// Shared surfaces built from the design tokens. Prefer [AppSurfaces] in
/// new code; these remain for existing callers.
class Decorations {
  Decorations._();

  /// Soft elevation for cards. Dark mode relies on borders and surface
  /// tones instead, because shadows on near-black backgrounds read as smudges.
  static List<BoxShadow> get cardShadow =>
      AppShadows.card(ColorsManager.palette);

  /// The standard content card: surface-100, hairline border, soft shadow.
  static BoxDecoration card({double radius = AppRadius.lg}) => BoxDecoration(
    color: ColorsManager.cardBackground,
    borderRadius: BorderRadius.circular(radius.r),
    border: Border.all(color: ColorsManager.border),
    boxShadow: cardShadow,
  );

  static BoxDecoration get infoCard => card();

  /// Surface for long-form reading (hadith text). A neutral paper card:
  /// colour stays out of the way of the words.
  static BoxDecoration readingCard() => card();

  /// Secondary content panel (explanations, word meanings, lessons).
  static BoxDecoration contentPanel() => BoxDecoration(
    color: ColorsManager.cardBackground,
    borderRadius: BorderRadius.circular(AppRadius.lg.r),
    border: Border.all(color: ColorsManager.border),
  );

  /// Track that holds a row of [tabPill]s.
  static BoxDecoration tabsTrack() => BoxDecoration(
    color: ColorsManager.lightGray,
    borderRadius: BorderRadius.circular(AppRadius.md.r),
  );

  /// A segment inside [tabsTrack]: the track's radius less its 4 padding.
  static BoxDecoration tabPill({required bool isSelected}) => BoxDecoration(
    color: isSelected ? ColorsManager.primaryPurple : Colors.transparent,
    borderRadius: BorderRadius.circular((AppRadius.md - AppSpacing.s1).r),
  );

  /// Tinted square that holds an icon in [color].
  static BoxDecoration iconWell(Color color, {double radius = AppRadius.md}) =>
      BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(radius.r),
      );

  /// Small tinted label; pair with text in [color].
  static BoxDecoration softChip(Color color) => BoxDecoration(
    color: color.withValues(alpha: 0.12),
    borderRadius: BorderRadius.circular(AppRadius.sm.r),
  );
}
