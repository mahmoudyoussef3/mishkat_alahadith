import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';

/// Surfaces of the hadith details screen, built from the design tokens.
class HadithDetailsDecorations {
  static BoxDecoration contentCard() => AppSurfaces.card(ColorsManager.palette);

  static BoxDecoration labelChip() => AppSurfaces.sunken(ColorsManager.palette);

  static BoxDecoration actionIcon(Color color) => BoxDecoration(
    color: ColorsManager.primarySoft,
    borderRadius: BorderRadius.circular(AppRadius.md.r),
  );

  static BoxDecoration sectionCard() => AppSurfaces.card(ColorsManager.palette);

  static BoxDecoration actionRow() => BoxDecoration(
    borderRadius: BorderRadius.circular(AppRadius.md.r),
    color: ColorsManager.primarySoft,
  );

  /// A hairline rule.
  static BoxDecoration separator() =>
      BoxDecoration(color: ColorsManager.border);

  static BoxDecoration headerInfo() => BoxDecoration(
    color: ColorsManager.primarySoft,
    borderRadius: BorderRadius.circular(AppRadius.md.r),
  );

  static Color circleActionAvatarBg() => ColorsManager.primarySoft;

  static Color gradeChipBg(Color base) => base.withValues(alpha: 0.12);
}
