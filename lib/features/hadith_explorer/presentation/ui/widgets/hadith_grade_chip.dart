import 'package:flutter/material.dart';
import 'package:mishkat_almasabih/core/helpers/hadith_grade.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/widgets/app_badge.dart';

/// A hadith's grade: a [GradeBadge] for «صحيح», «حسن» or «ضعيف», or the
/// source's own words on a neutral badge when they name none of these. The
/// source's wording stays available as a tooltip.
class HadithGradeChip extends StatelessWidget {
  const HadithGradeChip({super.key, required this.grade});

  /// As the source writes it (`Sahih`, `Daif Isnaad`).
  final String grade;

  @override
  Widget build(BuildContext context) {
    final parsed = HadithGrade.tryParse(grade);
    final palette = AppPaletteOverride.of(context);
    return Tooltip(
      message: grade,
      child:
          parsed != null
              ? GradeBadge(grade: parsed)
              : Semantics(
                label: 'درجة الحديث: $grade',
                excludeSemantics: true,
                child: AppBadge(
                  label: grade,
                  background: palette.lightGray,
                  foreground: palette.secondaryText,
                ),
              ),
    );
  }
}
