import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';

import '../../../domain/entities/hijri_date.dart';
import '../../../domain/entities/islamic_event.dart';
import '../calendar_labels.dart';
import 'countdown_badge.dart';
import 'event_name_text.dart';

/// The next event with the days left until it.
class NextEventCard extends StatelessWidget {
  const NextEventCard({super.key, required this.upcoming, this.onTap});

  final UpcomingIslamicEvent upcoming;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final event = upcoming.event;
    final days = upcoming.daysRemaining;
    final gregorian = upcoming.gregorianDate;
    final hijri = formatHijriArabic(
      HijriDate(year: upcoming.hijriYear, month: event.month, day: event.day),
    );

    return UmmahCard(
      onTap: onTap,
      child: Row(
        children: [
          CountdownBadge(daysRemaining: days),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  days == null
                      ? 'المناسبة القادمة'
                      : 'المناسبة القادمة · ${formatDaysRemaining(days)}',
                  style: TextStyles.caption.copyWith(
                    fontWeight: FontWeight.w700,
                    color: palette.goldInk,
                  ),
                ),
                SizedBox(height: 2.h),
                EventNameText(
                  event.name,
                  style: TextStyles.titleLarge.copyWith(
                    fontWeight: FontWeight.w800,
                    color: palette.primaryText,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  hijri,
                  style: TextStyles.caption.copyWith(
                    fontSize: 13.sp,
                    color: palette.purpleText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (gregorian != null)
                  Text(
                    formatGregorianArabic(gregorian),
                    style: TextStyles.caption.copyWith(
                      color: palette.secondaryText,
                    ),
                  ),
              ],
            ),
          ),
          if (onTap != null)
            Icon(
              Icons.chevron_right_rounded,
              size: 22.r,
              color: palette.secondaryText,
            ),
        ],
      ),
    );
  }
}
