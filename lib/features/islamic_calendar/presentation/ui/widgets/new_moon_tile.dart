import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_time_format.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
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
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: palette.cardBackground,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46.r,
            height: 46.r,
            decoration: BoxDecoration(
              color: palette.heroBackground,
              borderRadius: BorderRadius.circular(15.r),
            ),
            child: Icon(
              Icons.brightness_3_rounded,
              size: 22.r,
              color: palette.goldBright,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'هلال $month ${toArabicDigits('${newMoon.startingHijriYear}')} هـ',
                  style: TextStyles.titleMedium.copyWith(
                    fontWeight: FontWeight.w800,
                    color: palette.primaryText,
                  ),
                ),
                SizedBox(height: 4.h),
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
                  SizedBox(height: 6.h),
                  Row(
                    children: [
                      Icon(
                        Icons.visibility_rounded,
                        size: 15.r,
                        color: palette.goldInk,
                      ),
                      SizedBox(width: 4.w),
                      Expanded(
                        child: Text(
                          'الرؤية المتوقعة: ${formatGregorianArabic(crescent)}',
                          style: TextStyles.caption.copyWith(
                            fontWeight: FontWeight.w700,
                            color: palette.goldInk,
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
