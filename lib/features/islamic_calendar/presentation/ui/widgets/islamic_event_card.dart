import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';

import '../../../domain/entities/islamic_event.dart';
import '../calendar_labels.dart';
import 'calendar_card_states.dart';
import 'event_name_text.dart';

/// An event with its Hijri day and description; the next one is set apart
/// in gold with the days left until it.
class IslamicEventCard extends StatelessWidget {
  const IslamicEventCard({super.key, required this.event, this.upcoming});

  final IslamicEvent event;

  /// Set when [event] is the next one.
  final UpcomingIslamicEvent? upcoming;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final upcoming = this.upcoming;
    final isNext = upcoming != null;
    final days = upcoming?.daysRemaining;
    final hasArabicName = arabicEventName(event.name) != null;

    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: isNext ? palette.goldSoft : palette.cardBackground,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: isNext ? palette.primaryGold : palette.border,
          width: isNext ? 1.5 : 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _DayBlock(month: event.month, day: event.day, highlighted: isNext),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                EventNameText(
                  event.name,
                  style: TextStyles.titleMedium.copyWith(
                    fontWeight: FontWeight.w800,
                    color: palette.primaryText,
                  ),
                ),
                if (hasArabicName)
                  CalendarLatinText(
                    event.name,
                    textAlign: TextAlign.right,
                    style: TextStyles.caption.copyWith(
                      color: palette.secondaryText,
                    ),
                  ),
                if (isNext) ...[
                  SizedBox(height: 6.h),
                  UmmahChip(
                    icon: Icons.upcoming_rounded,
                    label:
                        days == null
                            ? 'المناسبة القادمة'
                            : 'القادمة · ${formatDaysRemaining(days)}',
                    foreground: palette.goldInk,
                    background: palette.cardBackground,
                  ),
                ],
                if (event.description.isNotEmpty) ...[
                  SizedBox(height: 8.h),
                  CalendarLatinText(
                    event.description,
                    style: TextStyles.bodySmall.copyWith(
                      height: 1.5,
                      color: palette.secondaryText,
                    ),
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

/// The event's Hijri day in a rounded square: the day large, the month
/// under it.
class _DayBlock extends StatelessWidget {
  const _DayBlock({
    required this.month,
    required this.day,
    required this.highlighted,
  });

  final int month;
  final int day;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final foreground = highlighted ? palette.onGoldBright : palette.purpleText;
    return Container(
      width: 62.r,
      padding: EdgeInsets.symmetric(vertical: 8.h),
      decoration: BoxDecoration(
        color: highlighted ? palette.goldBright : palette.primarySoft,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        children: [
          Text(
            toArabicDigits('$day'),
            style: TextStyles.sectionTitle.copyWith(
              fontSize: 20.sp,
              height: 1.2,
              color: foreground,
            ),
          ),
          Text(
            hijriMonthArabic(month),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyles.labelSmall.copyWith(
              fontSize: 10.sp,
              fontWeight: FontWeight.w700,
              color: foreground,
            ),
          ),
        ],
      ),
    );
  }
}
