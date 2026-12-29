import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';

import '../../../domain/entities/islamic_event.dart';
import '../calendar_labels.dart';
import 'calendar_card_states.dart';
import 'event_name_text.dart';

/// An event with its Hijri day and description; the next one is set apart
/// on primary-soft with the days left until it.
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
      margin: EdgeInsets.only(bottom: AppSpacing.s3.h),
      padding: EdgeInsets.all(AppSpacing.s4.r),
      decoration: BoxDecoration(
        color: isNext ? palette.primarySoft : palette.cardBackground,
        borderRadius: BorderRadius.circular(AppRadius.lg.r),
        border: Border.all(
          color: isNext ? palette.primaryPurple : palette.border,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _DayBlock(month: event.month, day: event.day, highlighted: isNext),
          SizedBox(width: AppSpacing.s3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                EventNameText(
                  event.name,
                  style: TextStyles.titleMedium.copyWith(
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
                  SizedBox(height: AppSpacing.s2.h),
                  UmmahChip(
                    icon: Icons.upcoming_outlined,
                    label:
                        days == null
                            ? 'المناسبة القادمة'
                            : 'القادمة · ${formatDaysRemaining(days)}',
                    foreground: palette.purpleText,
                    background: palette.cardBackground,
                  ),
                ],
                if (event.description.isNotEmpty) ...[
                  SizedBox(height: AppSpacing.s2.h),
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
    final foreground = highlighted ? ColorsManager.white : palette.purpleText;
    return Container(
      width: 64.r,
      padding: EdgeInsets.symmetric(vertical: AppSpacing.s2.h),
      decoration: BoxDecoration(
        color: highlighted ? palette.primaryPurple : palette.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.md.r),
      ),
      child: Column(
        children: [
          Text(
            toArabicDigits('$day'),
            style: TextStyles.sectionTitle.copyWith(
              height: 1.2,
              color: foreground,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          Text(
            hijriMonthArabic(month),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyles.caption.copyWith(
              fontWeight: FontWeight.w600,
              color: foreground,
            ),
          ),
        ],
      ),
    );
  }
}
