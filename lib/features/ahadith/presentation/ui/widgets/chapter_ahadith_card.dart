import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/hadith_grade.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_badge.dart';

/// Hadith preview card used by every hadith list: topic tag and grade at
/// the head, up to four lines of the text in Amiri, and the full source
/// with a read cue.
class ChapterAhadithCard extends StatelessWidget {
  const ChapterAhadithCard({
    super.key,
    required this.number,
    required this.text,
    this.narrator,
    this.grade,
    this.reference,
    this.bookName,
    this.hadithCategory,
  });

  final String number;
  final String text;
  final String? narrator;

  /// A grade ("صحيح") or, on some lists, the hadith's position.
  final String? grade;
  final String? reference;
  final String? bookName;
  final String? hadithCategory;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final parsedGrade = HadithGrade.tryParse(grade);
    final position = parsedGrade == null ? _nonEmpty(grade) : null;
    final category = _nonEmpty(hadithCategory);
    final source = _source();
    final hasBadges =
        category != null || parsedGrade != null || position != null;

    return Container(
      margin: EdgeInsets.symmetric(
        vertical: 6.h,
        horizontal: AppSpacing.gutter.w,
      ),
      padding: EdgeInsets.all(20.r),
      decoration: AppSurfaces.card(palette),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hasBadges) ...[
            Row(
              children: [
                Expanded(
                  child:
                      category == null
                          ? const SizedBox.shrink()
                          : Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: AppBadge.tag(category),
                          ),
                ),
                if (parsedGrade != null || position != null)
                  SizedBox(width: 8.w),
                if (parsedGrade != null)
                  GradeBadge(grade: parsedGrade)
                else if (position != null)
                  AppBadge(
                    label: position,
                    background: palette.lightGray,
                    foreground: palette.secondaryText,
                  ),
              ],
            ),
            SizedBox(height: 12.h),
          ],
          if (text.isNotEmpty)
            Text(
              text,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: TextStyles.readingMedium.copyWith(
                color: palette.primaryText,
              ),
            ),
          SizedBox(height: 12.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // The source wraps rather than being cut short.
              Expanded(
                child: Text(
                  source,
                  style: TextStyles.caption.copyWith(color: palette.gray),
                ),
              ),
              SizedBox(width: 12.w),
              Text(
                'اقرأ',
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
    );
  }

  String _source() {
    final parts = [bookName, reference].map(_nonEmpty).nonNulls;
    if (parts.isNotEmpty) return parts.join(' · ');
    return _nonEmpty(narrator) ?? '';
  }

  static String? _nonEmpty(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
