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
import 'package:mishkat_almasabih/core/widgets/hadith_card_shimer.dart';
import 'package:mishkat_almasabih/features/reading_preferences/presentation/ui/hadith_text.dart';

/// A hadith in a chapter: its number and grade at the head, the chain of
/// narrators in a quiet tone above the words of the hadith in Amiri, its
/// sub-heading, and a footer with the read cue and sharing.
class ChapterHadithTile extends StatelessWidget {
  const ChapterHadithTile({
    super.key,
    required this.number,
    required this.parts,
    required this.onTap,
    required this.onShare,
    this.grade,
    this.heading,
    this.showIsnad = true,
  });

  final String? number;
  final HadithTextParts parts;
  final HadithGrade? grade;

  /// The sub-chapter ("باب") the hadith sits under, when known.
  final String? heading;

  /// False hides the chain of narrators ("المتن فقط").
  final bool showIsnad;
  final VoidCallback onTap;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final number = this.number;
    final grade = this.grade;
    final isnad = parts.isnad;
    final heading = this.heading?.trim();
    final hasIsnad = isnad != null && showIsnad;
    final hasNumber = number != null && number.isNotEmpty;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.gutter.w,
        vertical: 6.h,
      ),
      child: DecoratedBox(
        decoration: AppSurfaces.card(palette),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.lg.r),
            child: Padding(
              padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 8.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (hasNumber || grade != null) ...[
                    Row(
                      children: [
                        if (hasNumber)
                          Text(
                            toArabicDigits(number),
                            style: TextStyles.chipLabel.copyWith(
                              color: palette.gray,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        const Spacer(),
                        if (grade != null) GradeBadge(grade: grade),
                      ],
                    ),
                    SizedBox(height: 12.h),
                  ],
                  if (hasIsnad) ...[
                    HadithText(
                      isnad,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyles.readingMedium.copyWith(
                        fontSize: 16.sp,
                        height: AppFonts.matnHeight,
                        color: palette.secondaryText,
                      ),
                    ),
                    SizedBox(height: 4.h),
                  ],
                  HadithText(
                    parts.matn,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyles.readingMedium.copyWith(
                      color: palette.primaryText,
                    ),
                  ),
                  if (heading != null && heading.isNotEmpty) ...[
                    SizedBox(height: 8.h),
                    Text(
                      heading,
                      style: TextStyles.matnChapter.copyWith(
                        color: palette.secondaryText,
                      ),
                    ),
                  ],
                  SizedBox(height: 12.h),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border(top: BorderSide(color: palette.border)),
                    ),
                    child: Padding(
                      padding: EdgeInsets.only(top: 4.h),
                      child: Row(
                        children: [
                          Text(
                            'اقرأ مع الشرح',
                            style: TextStyles.actionLabel.copyWith(
                              color: palette.purpleText,
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 18.r,
                            color: palette.purpleText,
                          ),
                          const Spacer(),
                          AppIconButton(
                            tooltip: 'مشاركة',
                            icon: Icons.share_rounded,
                            variant: AppIconButtonVariant.ghost,
                            onPressed: onShare,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Placeholder for [ChapterHadithTile] while a chapter loads, in the
/// card's shape.
class ChapterHadithTileShimmer extends StatelessWidget {
  const ChapterHadithTileShimmer({super.key});

  @override
  Widget build(BuildContext context) => const HadithCardShimmer();
}
