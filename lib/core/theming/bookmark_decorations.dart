import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'colors.dart';
import 'mishkat_tokens.dart';

/// Surfaces of the bookmark screens, built from the design tokens. Flat:
/// no gradients and no coloured shadows.
class BookmarkDecorations {
  BookmarkDecorations._();

  static BoxDecoration tabContainer({required bool isActive}) => BoxDecoration(
    color: isActive ? ColorsManager.primaryPurple : ColorsManager.lightGray,
    borderRadius: BorderRadius.circular(AppRadius.md.r),
  );

  static BoxDecoration searchCard() => AppSurfaces.card(ColorsManager.palette);

  static BoxDecoration collectionsContainer() =>
      AppSurfaces.sunken(ColorsManager.palette, radius: AppRadius.md.r);

  static BoxDecoration collectionChip({
    required bool isSelected,
  }) => BoxDecoration(
    color:
        isSelected ? ColorsManager.primaryPurple : ColorsManager.cardBackground,
    borderRadius: BorderRadius.circular(AppRadius.pill),
    border: Border.all(
      color: isSelected ? ColorsManager.primaryPurple : ColorsManager.border,
    ),
  );

  static BoxDecoration shimmerItem() => BoxDecoration(
    color: ColorsManager.shimmerBase,
    borderRadius: BorderRadius.circular(AppRadius.lg.r),
  );

  static BoxDecoration notesContainer() =>
      AppSurfaces.sunken(ColorsManager.palette);

  static BoxDecoration hadithCard() => AppSurfaces.card(ColorsManager.palette);

  /// A sunken label; [colors] is kept for older callers and only its first
  /// entry, when given, tints the ground.
  static BoxDecoration pill(List<Color> colors) => BoxDecoration(
    color: colors.isEmpty ? ColorsManager.lightGray : colors.first,
    borderRadius: BorderRadius.circular(AppRadius.sm.r),
  );

  /// The icon tile beside a dialog title.
  static BoxDecoration iconCircleGradient() => BoxDecoration(
    color: ColorsManager.primarySoft,
    borderRadius: BorderRadius.circular(AppRadius.md),
  );

  static BoxDecoration outlinedButtonContainer() => BoxDecoration(
    border: Border.all(color: ColorsManager.border),
    borderRadius: BorderRadius.circular(AppRadius.md.r),
    color: ColorsManager.cardBackground,
  );
}
