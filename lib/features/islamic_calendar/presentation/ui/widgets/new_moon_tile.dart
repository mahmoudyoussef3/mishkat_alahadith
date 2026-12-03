import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_time_format.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';

import '../../../domain/entities/moon.dart';
import '../calendar_labels.dart';

/// An upcoming new moon: the month its crescent opens, the conjunction in
/// UTC and on the device's clock, and the day the crescent is expected.
class NewMoonTile extends StatelessWidget {
  const NewMoonTile({super.key, required this.newMoon});

  final NewMoon newMoon;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final conjunction = newMoon.conjunctionUtc;
    final local = conjunction.toLocal();
    final crescent = newMoon.expectedCrescent;
    final month = hijriMonthArabic(newMoon.startingMonth);
    final caption = TextStyles.caption.copyWith(
      height: 1.5,
      color: palette.secondaryText,
    );

    return Container(
      margin: EdgeInsets.only(bottom: AppSpacing.s3.h),
      padding: EdgeInsets.all(AppSpacing.s4.r),
      decoration: AppSurfaces.card(palette, shadow: false),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40.r,
            height: 40.r,
            decoration: BoxDecoration(
              color: palette.primarySoft,
              borderRadius: BorderRadius.circular(AppRadius.md.r),
            ),
            child: Icon(
              Icons.brightness_3_outlined,
              size: 20.r,
              color: palette.purpleText,
            ),
          ),
          SizedBox(width: AppSpacing.s3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'هلال $month ${toArabicDigits('${newMoon.startingHijriYear}')} هـ',
                  style: TextStyles.titleMedium.copyWith(
                    color: palette.primaryText,
                  ),
                ),
                SizedBox(height: AppSpacing.s1.h),
                Text(
                  'الاقتران: ${formatGregorianArabic(conjunction)} · '
                  '${formatUtcClock(conjunction)}',
                  style: caption.copyWith(color: palette.primaryText),
                ),
                Text(
                  'بتوقيت جهازك: '
                  '${formatGregorianArabic(local, withWeekday: false)} '
                  '${formatArabicClock(local)}',
                  style: caption,
                ),
                Text(
                  'يوافق ${formatHijriArabic(newMoon.hijri)}',
                  style: caption,
                ),
                if (crescent != null) ...[
                  SizedBox(height: AppSpacing.s2.h),
                  Row(
                    children: [
                      Icon(
                        Icons.visibility_outlined,
                        size: 16.r,
                        color: palette.purpleText,
                      ),
                      SizedBox(width: 4.w),
                      Expanded(
                        child: Text(
                          'الرؤية المتوقعة: ${formatGregorianArabic(crescent)}',
                          style: TextStyles.caption.copyWith(
                            fontWeight: FontWeight.w600,
                            color: palette.purpleText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
