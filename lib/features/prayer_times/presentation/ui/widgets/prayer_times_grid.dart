import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_time_format.dart';
import 'package:mishkat_almasabih/core/prayer/prayer_defaults.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_badge.dart';
import 'package:mishkat_almasabih/features/prayer_times/domain/entities/daily_prayer_times.dart';

enum _RowState { past, next, upcoming }

/// The six times of a day as one card of rows. On today the prayers
/// already prayed are muted and the next one sits on primary-soft.
class PrayerTimesList extends StatelessWidget {
  const PrayerTimesList({
    super.key,
    required this.times,
    required this.isToday,
    required this.isPastDay,
    required this.notificationsEnabled,
    this.nextPrayerTime,
  });

  final DailyPrayerTimes times;
  final bool isToday;

  /// True when the listed day is before today.
  final bool isPastDay;
  final bool notificationsEnabled;

  /// When the next prayer is due; its row is marked. Matched by time, not
  /// name, so after Isha today's (past) Fajr is not taken for tomorrow's.
  final DateTime? nextPrayerTime;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final now = DateTime.now();
    final rows = [
      (PrayerNames.fajr, times.fajr),
      (PrayerNames.sunrise, times.sunrise),
      (PrayerNames.dhuhr, times.dhuhr),
      (PrayerNames.asr, times.asr),
      (PrayerNames.maghrib, times.maghrib),
      (PrayerNames.isha, times.isha),
    ];

    return DecoratedBox(
      decoration: AppSurfaces.card(palette, shadow: false),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.lg.r),
        child: Column(
          children: [
            for (final (index, (name, time)) in rows.indexed)
              _PrayerRow(
                name: name,
                time: time,
                isSunrise: name == PrayerNames.sunrise,
                notificationsEnabled: notificationsEnabled,
                showDivider: index < rows.length - 1,
                state:
                    isPastDay
                        ? _RowState.past
                        : !isToday
                        ? _RowState.upcoming
                        : time == nextPrayerTime
                        ? _RowState.next
                        : time.isBefore(now)
                        ? _RowState.past
                        : _RowState.upcoming,
              ),
          ],
        ),
      ),
    );
  }
}

class _PrayerRow extends StatelessWidget {
  const _PrayerRow({
    required this.name,
    required this.time,
    required this.state,
    required this.isSunrise,
    required this.notificationsEnabled,
    required this.showDivider,
  });

  final String name;
  final DateTime time;
  final _RowState state;
  final bool isSunrise;
  final bool notificationsEnabled;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final next = state == _RowState.next;
    final muted = state == _RowState.past || isSunrise;
    final ink =
        next
            ? palette.darkPurpleText
            : muted
            ? palette.secondaryText
            : palette.primaryText;
    final alerts = notificationsEnabled && !isSunrise;

    return Semantics(
      label:
          '$name ${formatArabicClock(time)}'
          '${next ? '، الصلاة التالية' : ''}'
          '${alerts ? '، التنبيه مفعّل' : ''}',
      excludeSemantics: true,
      child: Container(
        constraints: BoxConstraints(minHeight: 54.h),
        padding: EdgeInsetsDirectional.fromSTEB(
          AppSpacing.s4.w,
          6.h,
          AppSpacing.s1.w,
          6.h,
        ),
        decoration: BoxDecoration(
          color: next ? palette.primarySoft : null,
          border:
              showDivider
                  ? Border(bottom: BorderSide(color: palette.border))
                  : null,
        ),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Wrap(
                spacing: AppSpacing.s2.w,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    name,
                    style: TextStyles.bodyLarge.copyWith(
                      fontSize: 15.sp,
                      height: 1.4,
                      fontWeight: isSunrise ? FontWeight.w400 : FontWeight.w600,
                      color: ink,
                    ),
                  ),
                  if (next)
                    AppBadge(
                      label: 'التالية',
                      background: palette.cardBackground,
                      foreground: palette.purpleText,
                    ),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                formatArabicClock(time),
                textAlign: TextAlign.end,
                style: TextStyles.bodyLarge.copyWith(
                  fontSize: 15.sp,
                  height: 1.4,
                  fontWeight: next ? FontWeight.w600 : FontWeight.w400,
                  color: ink,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            // The bell shows whether this prayer's alert is on; sunrise has
            // none, so it keeps the column with an empty slot.
            SizedBox.square(
              dimension: AppSizes.touchTarget.r,
              child:
                  isSunrise
                      ? null
                      : Icon(
                        alerts
                            ? next
                                ? Icons.notifications_active_rounded
                                : Icons.notifications_none_rounded
                            : Icons.notifications_off_outlined,
                        size: 20.r,
                        color:
                            alerts && next ? palette.purpleText : palette.gray,
                      ),
            ),
          ],
        ),
      ),
    );
  }
}
