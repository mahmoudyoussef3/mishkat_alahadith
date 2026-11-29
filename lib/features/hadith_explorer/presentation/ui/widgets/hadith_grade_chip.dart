import 'package:flutter/material.dart';
import 'package:mishkat_almasabih/core/helpers/hadith_grade.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';

/// A hadith's grade as a chip: «صحيح», «حسن» or «ضعيف» in their colors, or
/// the source's own words when they name none of these.
class HadithGradeChip extends StatelessWidget {
  const HadithGradeChip({super.key, required this.grade});

  /// As the source writes it (`Sahih`, `Daif Isnaad`).
  final String grade;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final parsed = HadithGrade.tryParse(grade);
    final (foreground, background) = switch (parsed) {
      HadithGrade.sahih => (palette.gradeSahih, palette.gradeSahihSoft),
      HadithGrade.hasan => (palette.gradeHasan, palette.goldSoft),
      HadithGrade.daif => (palette.error, palette.errorSoft),
      null => (palette.purpleText, palette.primarySoft),
    };
    return Tooltip(
      message: grade,
      child: Semantics(
        label: 'الدرجة: ${parsed?.arabicLabel ?? grade}',
        excludeSemantics: true,
        child: UmmahChip(
          label: parsed?.arabicLabel ?? grade,
          icon: Icons.verified_outlined,
          foreground: foreground,
          background: background,
        ),
      ),
    );
  }
}
