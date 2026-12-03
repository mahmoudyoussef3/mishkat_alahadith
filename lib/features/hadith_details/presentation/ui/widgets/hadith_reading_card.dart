import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/helpers/hadith_grade.dart';
import 'package:mishkat_almasabih/core/helpers/hadith_text.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_badge.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/features/read_aloud/domain/entities/speech_track.dart';
import 'package:mishkat_almasabih/features/read_aloud/presentation/ui/read_aloud_text.dart';

/// One icon button in the footer under a hadith (copy, share, card); the
/// [label] is its tooltip and screen-reader name.
class HadithCardAction {
  const HadithCardAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
}

/// The hadith being read, at full length: number and grade at the head,
/// the chain of narrators in a quiet tone, the words in large Amiri, and
/// icon actions in the footer.
///
/// Under a read-aloud host, the word being read aloud is highlighted.
class HadithReadingCard extends StatelessWidget {
  const HadithReadingCard({
    super.key,
    required this.text,
    this.number,
    this.grade,
    this.gradeLabel,
    this.headerAction,
    this.footer,
    this.actions = const [],
  });

  final String text;
  final String? number;
  final HadithGrade? grade;

  /// Shown instead of [grade] when the grade carries more detail
  /// ("حسن · قاله النووي").
  final String? gradeLabel;

  /// Shown at the end of the badge row, such as the listen button.
  final Widget? headerAction;

  /// Extra line under the text, such as where the hadith is recorded.
  final Widget? footer;
  final List<HadithCardAction> actions;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final parts = HadithTextParts.split(text);
    final number = this.number;
    final grade = this.grade;
    final gradeLabel = this.gradeLabel;
    final headerAction = this.headerAction;
    final footer = this.footer;
    final isnad = parts.isnad;
    final hasNumber = number != null && number.isNotEmpty;
    final hasHead =
        hasNumber ||
        grade != null ||
        gradeLabel != null ||
        headerAction != null;

    return Container(
      padding: EdgeInsets.all(AppSpacing.s5.r),
      decoration: AppSurfaces.card(palette),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hasHead) ...[
            // Wraps rather than truncates when a detailed grade is long.
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8.w,
              runSpacing: 8.h,
              children: [
                if (hasNumber)
                  Text(
                    toArabicDigits('حديث $number'),
                    style: TextStyles.chipLabel.copyWith(color: palette.gray),
                  ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (gradeLabel != null)
                      Flexible(
                        child: _GradeLabelBadge(
                          label: gradeLabel,
                          grade: grade,
                        ),
                      )
                    else if (grade != null)
                      GradeBadge(grade: grade),
                    if (headerAction != null) ...[
                      SizedBox(width: 8.w),
                      headerAction,
                    ],
                  ],
                ),
              ],
            ),
            SizedBox(height: 12.h),
          ],
          SelectionArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (isnad != null) ...[
                  ReadAloudText(
                    isnad,
                    part: SpeechPart.isnad,
                    style: TextStyles.readingMedium.copyWith(
                      fontSize: 16.sp,
                      color: palette.secondaryText,
                    ),
                  ),
                  SizedBox(height: 8.h),
                ],
                ReadAloudText(
                  parts.matn,
                  part: SpeechPart.matn,
                  style: TextStyles.readingLarge.copyWith(
                    color: palette.primaryText,
                  ),
                ),
              ],
            ),
          ),
          if (footer != null) ...[SizedBox(height: 12.h), footer],
          if (actions.isNotEmpty) ...[
            SizedBox(height: 12.h),
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: palette.border)),
              ),
              child: Padding(
                padding: EdgeInsets.only(top: 8.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    for (final action in actions)
                      AppIconButton(
                        tooltip: action.label,
                        icon: action.icon,
                        variant: AppIconButtonVariant.ghost,
                        onPressed: action.onTap,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A grade that carries more detail than its word ("حسن · قاله النووي"),
/// drawn like a [GradeBadge]; an unrecognised grade sits on a neutral
/// ground.
class _GradeLabelBadge extends StatelessWidget {
  const _GradeLabelBadge({required this.label, required this.grade});

  final String label;
  final HadithGrade? grade;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final grade = this.grade;
    return Semantics(
      label: 'درجة الحديث: $label',
      excludeSemantics: true,
      child: AppBadge(
        label: label,
        icon: grade == null ? null : GradeBadge.iconFor(grade),
        background:
            grade == null ? palette.lightGray : palette.gradeSoft(grade),
        foreground:
            grade == null ? palette.secondaryText : palette.gradeAccent(grade),
      ),
    );
  }
}
