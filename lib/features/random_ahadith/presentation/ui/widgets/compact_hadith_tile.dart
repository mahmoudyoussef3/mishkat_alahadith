import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/hadith_grade.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_badge.dart';
import 'package:mishkat_almasabih/features/reading_preferences/presentation/ui/hadith_text.dart';

/// The hadith card in lists: topic and grade at the head, up to three lines
/// of matn in Amiri, then its source beside a way into its explanation.
class CompactHadithTile extends StatelessWidget {
  const CompactHadithTile({
    super.key,
    required this.text,
    this.category,
    this.grade,
    this.source,
    this.onTap,
  });

  final String text;
  final String? category;
  final HadithGrade? grade;
  final String? source;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final category = this.category;
    final grade = this.grade;

    final radius = BorderRadius.circular(AppRadius.lg.r);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: AppShadows.card(palette),
      ),
      child: Material(
        color: palette.cardBackground,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: palette.border),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 12.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (category != null || grade != null) ...[
                  Row(
                    children: [
                      Expanded(
                        child:
                            category == null
                                ? const SizedBox.shrink()
                                : Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  child: AppBadge(
                                    label: category,
                                    background: palette.primaryPurple,
                                    foreground: Colors.white,
                                  ),
                                ),
                      ),
                      if (grade != null) ...[
                        SizedBox(width: 8.w),
                        GradeBadge(grade: grade),
                      ],
                    ],
                  ),
                  SizedBox(height: 12.h),
                ],
                HadithText(
                  text,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.readingMedium.copyWith(
                    color: palette.primaryText,
                  ),
                ),
                SizedBox(height: 12.h),
                Divider(height: 1, color: palette.border),
                SizedBox(height: 4.h),
                Row(
                  children: [
                    // The source wraps rather than truncating: trust is never
                    // the part that gets cut.
                    Expanded(
                      child: Text(
                        source ?? '',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyles.caption.copyWith(
                          color: palette.secondaryText,
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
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
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
