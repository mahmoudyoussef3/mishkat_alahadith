import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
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
        margin: EdgeInsets.only(bottom: 10.h),
        padding: EdgeInsets.all(14.r),
        decoration: BoxDecoration(
          color: isCurrent ? palette.primarySoft : palette.cardBackground,
          borderRadius: BorderRadius.circular(20.r),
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
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: TextStyles.readingMedium.copyWith(
                          fontSize: 19.sp,
                          height: 1.5,
                          fontWeight: FontWeight.w700,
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
                SizedBox(width: 8.w),
                _DaysPill(days: month.days),
              ],
            ),
            if (month.isSacred || isCurrent) ...[
              SizedBox(height: 10.h),
              Wrap(
                spacing: 8.w,
                runSpacing: 6.h,
                children: [
                  if (isCurrent)
                    UmmahChip(
                      icon: Icons.today_rounded,
                      label: 'الشهر الحالي',
                      foreground: palette.purpleText,
                      background: palette.cardBackground,
                    ),
                  if (month.isSacred)
                    UmmahChip(
                      icon: Icons.star_rounded,
                      label: 'من الأشهر الحُرُم',
                      foreground: palette.goldInk,
                      background: palette.goldSoft,
                    ),
                ],
              ),
            ],
            if (significance != null && significance.isNotEmpty) ...[
              SizedBox(height: 10.h),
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

class _DaysPill extends StatelessWidget {
  const _DaysPill({required this.days});

  final int days;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final full = days >= 30;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: full ? palette.successSoft : palette.secondaryBackground,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: full ? Colors.transparent : palette.border),
      ),
      child: Text(
        formatDayCount(days),
        style: TextStyles.labelSmall.copyWith(
          fontWeight: FontWeight.w800,
          color: full ? palette.success : palette.primaryText,
        ),
      ),
    );
  }
}
