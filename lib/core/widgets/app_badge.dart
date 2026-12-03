import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/hadith_grade.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';

/// Small pill label, 28 tall: categories, grades, hadith numbers.
class AppBadge extends StatelessWidget {
  const AppBadge({
    super.key,
    required this.label,
    required this.background,
    required this.foreground,
    this.icon,
    this.fontWeight = FontWeight.w600,
  });

  /// Brand-tinted badge for a category or topic.
  factory AppBadge.tag(String label, {Key? key}) => AppBadge(
    key: key,
    label: label,
    background: ColorsManager.primarySoft,
    foreground: ColorsManager.purpleText,
    fontWeight: FontWeight.w600,
  );

  /// High-contrast badge for a hadith number.
  factory AppBadge.ink(String label, {Key? key}) => AppBadge(
    key: key,
    label: label,
    background: ColorsManager.primaryText,
    foreground: ColorsManager.secondaryBackground,
  );

  final String label;
  final Color background;
  final Color foreground;
  final IconData? icon;
  final FontWeight fontWeight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: ShapeDecoration(
        color: background,
        shape: const StadiumBorder(),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14.r, color: foreground),
            SizedBox(width: 4.w),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyles.chipLabel.copyWith(
                color: foreground,
                fontWeight: fontWeight,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A hadith's grade: the word and an icon on the grade's own soft ground,
/// so grades are told apart by word, shape and lightness, never colour
/// alone. Green check صحيح, amber ring حسن, red mark ضعيف.
class GradeBadge extends StatelessWidget {
  const GradeBadge({super.key, required this.grade, this.withIcon = true});

  final HadithGrade grade;

  /// The icon is part of the grade's identity; pass false only where space
  /// is too tight for it.
  final bool withIcon;

  static IconData iconFor(HadithGrade grade) => switch (grade) {
    HadithGrade.sahih => Icons.check_rounded,
    HadithGrade.hasan => Icons.radio_button_unchecked_rounded,
    HadithGrade.daif => Icons.priority_high_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Semantics(
      label: 'درجة الحديث: ${grade.arabicLabel}',
      excludeSemantics: true,
      child: AppBadge(
        label: grade.arabicLabel,
        icon: withIcon ? iconFor(grade) : null,
        background: palette.gradeSoft(grade),
        foreground: palette.gradeAccent(grade),
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
