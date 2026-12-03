import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_time_format.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/hero_surface.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/daily_prayer_times.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/prayer_slot.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/prayer_status.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/timetable_context.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/logic/timetable_home/prayer_timetable_home_cubit.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/ui/helpers/prayer_timetable_labels.dart';

/// Today at the location: the town, the next prayer counted down, and the
/// seven times with the current one lit.
///
/// Only the countdown rebuilds every second; the times rebuild when the
/// current prayer changes.
class TodayHeroCard extends StatelessWidget {
  const TodayHeroCard({super.key, required this.today, required this.location});

  final DailyPrayerTimes today;
  final TimetableLocation location;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final city =
        today.city?.name ??
        location.cityName ??
        TimetableLabels.unnamedLocation;
    final latin = TimetableLabels.isLatin(city);

    return HeroSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                size: 18.r,
                color: palette.onHeaderMuted,
              ),
              SizedBox(width: AppSpacing.s1.w),
              Expanded(
                child: Text(
                  city,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection: latin ? TextDirection.ltr : null,
                  textAlign: latin ? TextAlign.right : null,
                  style: TextStyles.titleSmall.copyWith(
                    color: palette.onHeader,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Text(
            '${arabicWeekday(today.date)} '
            '${formatArabicGregorianDate(today.date)} · '
            '${formatArabicHijriDate(today.date)}',
            style: TextStyles.caption.copyWith(color: palette.onHeaderMuted),
          ),
          SizedBox(height: AppSpacing.s4.h),
          const _NextPrayerBlock(),
          SizedBox(height: AppSpacing.s5.h),
          _PrayerTimesGrid(today: today),
        ],
      ),
    );
  }
}

class _NextPrayerBlock extends StatelessWidget {
  const _NextPrayerBlock();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      PrayerTimetableHomeCubit,
      PrayerTimetableHomeState,
      ({PrayerStatus status, PrayerClock? clock})?
    >(
      selector:
          (state) => switch (state) {
            PrayerTimetableHomeLoaded(:final status, :final nextClock) => (
              status: status,
              clock: nextClock,
            ),
            _ => null,
          },
      builder: (context, next) {
        if (next == null) return const SizedBox.shrink();
        return _NextPrayerView(status: next.status, clock: next.clock);
      },
    );
  }
}

class _NextPrayerView extends StatelessWidget {
  const _NextPrayerView({required this.status, required this.clock});

  final PrayerStatus status;
  final PrayerClock? clock;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final muted = palette.onHeaderMuted;
    final big = TextStyles.headlineMedium.copyWith(
      color: palette.onHeader,
      fontWeight: FontWeight.w700,
      height: 1.25,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final name = TimetableLabels.slot(status.next);
    final clock = this.clock;
    final countdown = TimetableLabels.countdown(status.remaining);

    return Semantics(
      label:
          'الصلاة القادمة $name'
          '${clock == null ? '' : ' ${TimetableLabels.clock(clock)}'}، '
          'بعد ${formatArabicCountdown(status.remaining)}',
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  status.nextIsTomorrow
                      ? 'الصلاة القادمة (غداً)'
                      : 'الصلاة القادمة',
                  style: TextStyles.caption.copyWith(
                    color: muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(name, style: big),
                if (clock != null)
                  Text(
                    TimetableLabels.clock(clock),
                    style: TextStyles.titleSmall.copyWith(
                      color: palette.onHeader,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'متبقٍ',
                style: TextStyles.caption.copyWith(
                  color: muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(countdown, textDirection: TextDirection.ltr, style: big),
            ],
          ),
        ],
      ),
    );
  }
}

class _PrayerTimesGrid extends StatelessWidget {
  const _PrayerTimesGrid({required this.today});

  final DailyPrayerTimes today;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      PrayerTimetableHomeCubit,
      PrayerTimetableHomeState,
      ({PrayerSlot? current, PrayerSlot? next})
    >(
      selector:
          (state) => switch (state) {
            PrayerTimetableHomeLoaded(:final status) => (
              current: status.current,
              next: status.nextIsTomorrow ? null : status.next,
            ),
            _ => (current: null, next: null),
          },
      builder: (context, marks) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final gap = AppSpacing.s2.w;
            final width = (constraints.maxWidth - gap * 3) / 4;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final time in today.times)
                  _PrayerTimeCell(
                    time: time,
                    width: width,
                    isCurrent: time.slot == marks.current,
                    isNext: time.slot == marks.next,
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

class _PrayerTimeCell extends StatelessWidget {
  const _PrayerTimeCell({
    required this.time,
    required this.width,
    required this.isCurrent,
    required this.isNext,
  });

  final PrayerTime time;
  final double width;
  final bool isCurrent;
  final bool isNext;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final label = TimetableLabels.slot(time.slot);
    final clock = TimetableLabels.clock(time.clock);
    // The current prayer is lit: the header ink as a solid fill.
    final foreground = isCurrent ? palette.heroBackground : palette.onHeader;

    return Semantics(
      label:
          '$label $clock'
          '${isCurrent ? '، الوقت الحالي' : ''}'
          '${isNext ? '، الصلاة القادمة' : ''}',
      excludeSemantics: true,
      child: Container(
        width: width,
        padding: EdgeInsets.symmetric(
          vertical: AppSpacing.s2.h,
          horizontal: AppSpacing.s1.w,
        ),
        decoration: BoxDecoration(
          color: isCurrent ? palette.onHeader : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.md.r),
          border: Border.all(
            color:
                isCurrent || isNext
                    ? palette.onHeader
                    : palette.onHeader.withValues(alpha: 0.24),
            width: isNext ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyles.labelSmall.copyWith(
                color: isCurrent ? foreground : palette.onHeaderMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 2.h),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                clock,
                style: TextStyles.titleSmall.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
