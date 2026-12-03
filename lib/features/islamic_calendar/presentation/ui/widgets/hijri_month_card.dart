import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';

import '../../../domain/entities/hijri_months.dart';
import '../calendar_labels.dart';
import 'calendar_card_states.dart';

/// A month of the year: its number, Arabic name, length that year, whether
/// it is sacred and what it is known for.
class HijriMonthCard extends StatelessWidget {
  const HijriMonthCard({
    super.key,
    required this.month,
    this.isCurrent = false,
  });

  final HijriMonthDetails month;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final significance = month.significance;
    final name =
        month.nameArabic.isNotEmpty
            ? month.nameArabic
            : hijriMonthArabic(month.number);

    return Semantics(
      container: true,
      label:
          '$name، ${formatDayCount(month.days)}'
          '${month.isSacred ? '، شهر حرام' : ''}'
          '${isCurrent ? '، الشهر الحالي' : ''}',
      child: Container(
        margin: EdgeInsets.only(bottom: AppSpacing.s3.h),
        padding: EdgeInsets.all(AppSpacing.s4.r),
        decoration: BoxDecoration(
          color: isCurrent ? palette.primarySoft : palette.cardBackground,
          borderRadius: BorderRadius.circular(AppRadius.lg.r),
          border: Border.all(
            color: isCurrent ? palette.primaryPurple : palette.border,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                UmmahNumberBadge(number: month.number),
                SizedBox(width: AppSpacing.s3.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: TextStyles.arabicTitle.copyWith(
                          color: palette.primaryText,
                        ),
                      ),
                      if (month.nameEnglish.isNotEmpty)
                        CalendarLatinText(
                          month.nameEnglish,
                          textAlign: TextAlign.right,
                          style: TextStyles.caption.copyWith(
                            color: palette.secondaryText,
                          ),
                        ),
                    ],
                  ),
                ),
                SizedBox(width: AppSpacing.s2.w),
                _DaysPill(days: month.days),
              ],
            ),
            if (month.isSacred || isCurrent) ...[
              SizedBox(height: AppSpacing.s3.h),
              Wrap(
                spacing: AppSpacing.s2.w,
                runSpacing: AppSpacing.s2.h,
                children: [
                  if (isCurrent)
                    UmmahChip(
                      icon: Icons.today_outlined,
                      label: 'الشهر الحالي',
                      foreground: palette.purpleText,
                      background: palette.cardBackground,
                    ),
                  if (month.isSacred)
                    UmmahChip(
                      icon: Icons.star_outline_rounded,
                      label: 'من الأشهر الحُرُم',
                    ),
                ],
              ),
            ],
            if (significance != null && significance.isNotEmpty) ...[
              SizedBox(height: AppSpacing.s3.h),
              CalendarLatinText(
                significance,
                style: TextStyles.bodySmall.copyWith(
                  height: 1.5,
                  color: palette.secondaryText,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The month's length that year, as a sunken badge.
class _DaysPill extends StatelessWidget {
  const _DaysPill({required this.days});

  final int days;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return UmmahChip(
      label: formatDayCount(days),
      foreground: palette.primaryText,
      background: palette.lightGray,
    );
  }
}
