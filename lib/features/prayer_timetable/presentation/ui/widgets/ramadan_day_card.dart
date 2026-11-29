import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_time_format.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/prayer_slot.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/ramadan_timetable.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/ui/helpers/prayer_timetable_labels.dart';

/// The heading of one third of Ramadan.
class RamadanThirdHeader extends StatelessWidget {
  const RamadanThirdHeader({super.key, required this.third});

  final RamadanThird third;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Padding(
      padding: EdgeInsets.only(top: 20.h, bottom: 10.h),
      child: Row(
        children: [
          Container(
            width: 4.w,
            height: 20.h,
            decoration: BoxDecoration(
              color: palette.primaryGold,
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                TimetableLabels.third(third),
                style: TextStyles.sectionTitle.copyWith(
                  color: palette.primaryText,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One day of Ramadan: suhoor and iftar first, the other times smaller.
class RamadanDayCard extends StatelessWidget {
  const RamadanDayCard({
    super.key,
    required this.day,
    required this.hijriYear,
    required this.isToday,
  });

  final RamadanDay day;
  final int hijriYear;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final hijri = TimetableLabels.ramadanDay(day.day, hijriYear);
    final gregorian =
        '${arabicWeekday(day.date)} '
        '${formatArabicGregorianDate(day.date)}';
    final suhoor = TimetableLabels.clock(day.suhoorEnds);
    final iftar = TimetableLabels.clock(day.iftar);
    final others = <(PrayerSlot, PrayerClock)>[
      (PrayerSlot.sunrise, day.sunrise),
      (PrayerSlot.dhuhr, day.dhuhr),
      (PrayerSlot.asr, day.asr),
      (PrayerSlot.isha, day.isha),
    ];

    return Semantics(
      label:
          '${isToday ? 'اليوم، ' : ''}$hijri، $gregorian. '
          'السحور حتى $suhoor، الإفطار $iftar',
      child: Container(
        margin: EdgeInsets.only(bottom: 10.h),
        padding: EdgeInsets.all(14.r),
        decoration: BoxDecoration(
          color: isToday ? palette.primarySoft : palette.cardBackground,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: isToday ? palette.primaryPurple : palette.border,
            width: isToday ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                UmmahNumberBadge(number: day.day, size: 40.r),
                SizedBox(width: 10.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hijri,
                        style: TextStyles.titleSmall.copyWith(
                          color: palette.primaryText,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        gregorian,
                        style: TextStyles.caption.copyWith(
                          color: palette.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isToday) UmmahChip(label: 'اليوم', icon: Icons.today_rounded),
              ],
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(
                  child: _FastTime(
                    label: 'السحور',
                    hint: 'حتى الفجر',
                    time: suhoor,
                    icon: Icons.nights_stay_rounded,
                    foreground: palette.purpleText,
                    background: palette.primarySoft,
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: _FastTime(
                    label: 'الإفطار',
                    hint: 'المغرب',
                    time: iftar,
                    icon: Icons.wb_twilight_rounded,
                    foreground: palette.goldInk,
                    background: palette.goldSoft,
                  ),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            Row(
              children: [
                for (final (slot, clock) in others)
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          TimetableLabels.slot(slot),
                          style: TextStyles.labelSmall.copyWith(
                            color: palette.secondaryText,
                          ),
                        ),
                        Text(
                          TimetableLabels.clock(clock),
                          style: TextStyles.bodySmall.copyWith(
                            color: palette.primaryText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FastTime extends StatelessWidget {
  const _FastTime({
    required this.label,
    required this.hint,
    required this.time,
    required this.icon,
    required this.foreground,
    required this.background,
  });

  final String label;
  final String hint;
  final String time;
  final IconData icon;
  final Color foreground;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          Icon(icon, size: 22.r, color: foreground),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$label · $hint',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.labelSmall.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    time,
                    style: TextStyles.titleLarge.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
