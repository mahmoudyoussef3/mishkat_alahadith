import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_time_format.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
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
      padding: EdgeInsets.only(top: AppSpacing.s6.h, bottom: AppSpacing.s3.h),
      child: Semantics(
        header: true,
        child: Text(
          TimetableLabels.third(third),
          style: TextStyles.sectionTitle.copyWith(color: palette.primaryText),
        ),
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
        margin: EdgeInsets.only(bottom: AppSpacing.s3.h),
        padding: EdgeInsets.all(AppSpacing.s4.r),
        decoration: BoxDecoration(
          color: isToday ? palette.primarySoft : palette.cardBackground,
          borderRadius: BorderRadius.circular(AppRadius.lg.r),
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
                UmmahNumberBadge(number: day.day),
                SizedBox(width: AppSpacing.s3.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hijri,
                        style: TextStyles.titleSmall.copyWith(
                          color: palette.primaryText,
                          fontWeight: FontWeight.w700,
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
                if (isToday)
                  UmmahChip(label: 'اليوم', icon: Icons.today_rounded),
              ],
            ),
            SizedBox(height: AppSpacing.s3.h),
            Row(
              children: [
                Expanded(
                  child: _FastTime(
                    label: 'السحور',
                    hint: 'حتى الفجر',
                    time: suhoor,
                    icon: Icons.nights_stay_outlined,
                    foreground: palette.purpleText,
                    background: palette.primarySoft,
                  ),
                ),
                SizedBox(width: AppSpacing.s2.w),
                Expanded(
                  child: _FastTime(
                    label: 'الإفطار',
                    hint: 'المغرب',
                    time: iftar,
                    icon: Icons.wb_twilight_rounded,
                    foreground: palette.primaryText,
                    background: palette.lightGray,
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.s3.h),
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
                            fontFeatures: const [FontFeature.tabularFigures()],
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
      padding: EdgeInsets.all(AppSpacing.s3.r),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.md.r),
      ),
      child: Row(
        children: [
          Icon(icon, size: AppSizes.icon.r, color: foreground),
          SizedBox(width: AppSpacing.s2.w),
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
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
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
