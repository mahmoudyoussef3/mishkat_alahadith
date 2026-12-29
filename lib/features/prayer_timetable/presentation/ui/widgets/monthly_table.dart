import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_time_format.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_states.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/monthly_timetable.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/prayer_slot.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/logic/monthly_timetable/monthly_timetable_cubit.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/ui/helpers/prayer_timetable_labels.dart';

/// The sizes the table is laid out with; the screen scrolls today's row
/// into view from them.
abstract final class MonthlyTableMetrics {
  static double get rowExtent => 52.h;
  static double get headerExtent => 40.h;
  static const int dayFlex = 13;
  static const int timeFlex = 10;
}

/// The columns of the table: the day, then six times (imsak is left out).
const List<PrayerSlot> _columns = [
  PrayerSlot.fajr,
  PrayerSlot.sunrise,
  PrayerSlot.dhuhr,
  PrayerSlot.asr,
  PrayerSlot.maghrib,
  PrayerSlot.isha,
];

/// The month's table, its header row pinned while the days scroll.
class MonthlyTableSliver extends StatelessWidget {
  const MonthlyTableSliver({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MonthlyTimetableCubit, MonthlyTimetableState>(
      builder:
          (context, state) => switch (state) {
            MonthlyTimetableLoading() => const UmmahLoadingSliver(
              count: 10,
              itemHeight: 44,
            ),
            MonthlyTimetableFailure(:final message) => UmmahErrorSliver(
              message: message,
              onRetry: context.read<MonthlyTimetableCubit>().load,
            ),
            MonthlyTimetableLoaded(:final timetable)
                when timetable.days.isEmpty =>
              const UmmahEmptySliver(
                title: 'لا توجد مواقيت لهذا الشهر',
                icon: Icons.event_busy_rounded,
              ),
            MonthlyTimetableLoaded(:final timetable, :final todayIndex) =>
              SliverMainAxisGroup(
                slivers: [
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _HeaderDelegate(
                      extent: MonthlyTableMetrics.headerExtent,
                    ),
                  ),
                  SliverPadding(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.gutter.w,
                    ),
                    sliver: SliverFixedExtentList.builder(
                      itemExtent: MonthlyTableMetrics.rowExtent,
                      itemCount: timetable.days.length,
                      itemBuilder:
                          (context, index) => _DayRow(
                            day: timetable.days[index],
                            isToday: index == todayIndex,
                            striped: index.isOdd,
                          ),
                    ),
                  ),
                ],
              ),
          },
    );
  }
}

class _HeaderDelegate extends SliverPersistentHeaderDelegate {
  _HeaderDelegate({required this.extent});

  final double extent;

  @override
  double get minExtent => extent;

  @override
  double get maxExtent => extent;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final palette = AppPaletteOverride.of(context);
    final style = TextStyles.labelSmall.copyWith(
      color: palette.secondaryText,
      fontWeight: FontWeight.w600,
    );
    return ColoredBox(
      color: palette.secondaryBackground,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.gutter.w,
          0,
          AppSpacing.gutter.w,
          AppSpacing.s1.h,
        ),
        child: Container(
          decoration: AppSurfaces.sunken(palette, radius: AppRadius.md.r),
          child: Row(
            children: [
              Expanded(
                flex: MonthlyTableMetrics.dayFlex,
                child: Text('اليوم', textAlign: TextAlign.center, style: style),
              ),
              for (final slot in _columns)
                Expanded(
                  flex: MonthlyTableMetrics.timeFlex,
                  child: Text(
                    TimetableLabels.slot(slot),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.fade,
                    softWrap: false,
                    style: style,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(_HeaderDelegate oldDelegate) =>
      oldDelegate.extent != extent;
}

class _DayRow extends StatelessWidget {
  const _DayRow({
    required this.day,
    required this.isToday,
    required this.striped,
  });

  final TimetableDay day;
  final bool isToday;
  final bool striped;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final weekday = arabicWeekday(day.date);
    final timeStyle = TextStyles.bodySmall.copyWith(
      color: palette.primaryText,
      fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final times = [
      for (final slot in _columns)
        switch (day[slot]) {
          final clock? => TimetableLabels.clock(clock, withPeriod: false),
          null => '—',
        },
    ];

    return Semantics(
      label:
          '${isToday ? 'اليوم، ' : ''}$weekday ${toArabicDigits('${day.date.day}')}: '
          '${[for (var i = 0; i < _columns.length; i++) '${TimetableLabels.slot(_columns[i])} ${times[i]}'].join('، ')}',
      excludeSemantics: true,
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 2.h),
        decoration: BoxDecoration(
          color:
              isToday
                  ? palette.primarySoft
                  : striped
                  ? palette.cardBackground
                  : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.sm.r),
          border:
              isToday
                  ? Border.all(color: palette.primaryPurple, width: 1.5)
                  : null,
        ),
        child: Row(
          children: [
            Expanded(
              flex: MonthlyTableMetrics.dayFlex,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    toArabicDigits('${day.date.day}'),
                    style: TextStyles.titleSmall.copyWith(
                      color: isToday ? palette.purpleText : palette.primaryText,
                      fontWeight: FontWeight.w700,
                      height: 1.1,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      weekday,
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyles.caption.copyWith(
                        color: palette.secondaryText,
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            for (final time in times)
              Expanded(
                flex: MonthlyTableMetrics.timeFlex,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(time, style: timeStyle),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
