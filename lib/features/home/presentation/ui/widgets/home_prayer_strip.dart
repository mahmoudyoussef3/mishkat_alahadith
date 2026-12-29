import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_time_format.dart';
import 'package:mishkat_almasabih/core/helpers/extensions.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/mishkat_arch.dart';
import 'package:mishkat_almasabih/features/prayer_times/presentation/logic/prayer_times_cubit.dart';

/// Opens the prayer times screen, then reloads Home's countdown in case the
/// location was changed there.
Future<void> openPrayerTimesFromHome(BuildContext context) async {
  final cubit = context.read<PrayerTimesCubit>();
  await context.pushNamed(Routes.prayerTimesScreen);
  if (!cubit.isClosed) await cubit.init();
}

/// The next prayer countdown and today's Hijri date.
class HomePrayerStrip extends StatelessWidget {
  const HomePrayerStrip({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PrayerTimesCubit, PrayerTimesState>(
      // The cubit ticks every second; the strip only shows minutes, and the
      // cubit moves its date at midnight.
      buildWhen:
          (previous, current) =>
              _details(previous) != _details(current) ||
              _date(previous) != _date(current),
      builder: (context, state) {
        final (:title, :timing) = _details(state);
        final hijriDate = formatArabicHijriDate(_date(state) ?? DateTime.now());

        return _PrayerCard(title: title, timing: timing, hijriDate: hijriDate);
      },
    );
  }

  static DateTime? _date(PrayerTimesState state) =>
      state is PrayerTimesLoaded ? state.date : null;

  static ({String title, String? timing}) _details(PrayerTimesState state) {
    if (state case PrayerTimesLoaded(
      :final nextPrayerLabel?,
      :final nextPrayerTime?,
      :final remaining?,
    )) {
      final clock = formatArabicClock(nextPrayerTime);
      return (
        title: 'صلاة $nextPrayerLabel',
        timing:
            remaining > const Duration(hours: 1)
                ? clock
                : 'بعد ${formatArabicCountdown(remaining)} · $clock',
      );
    }
    return (title: 'مواقيت الصلاة', timing: null);
  }
}

/// A brass lamp inside the entrance to the daily prayer timetable.
class _PrayerCard extends StatelessWidget {
  const _PrayerCard({
    required this.title,
    required this.timing,
    required this.hijriDate,
  });

  final String title;
  final String? timing;
  final String hijriDate;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final radius = BorderRadius.circular(AppRadius.lg.r);
    return Material(
      color: palette.isDark ? palette.cardBackground : palette.goldSoft,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: palette.isDark ? palette.border : palette.ornament,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openPrayerTimesFromHome(context),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(18.w, 14.h, 12.w, 14.h),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hijriDate,
                      style: TextStyles.caption.copyWith(
                        color: palette.isDark ? palette.gray : palette.goldInk,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      title,
                      style: TextStyles.arabicTitle.copyWith(
                        color: palette.primaryText,
                        fontSize: 23.sp,
                      ),
                    ),
                    if (timing case final value?)
                      Text(
                        value,
                        style: TextStyles.caption.copyWith(
                          color: palette.secondaryText,
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              ExcludeSemantics(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    MishkatArch(
                      width: 62.r,
                      color: palette.isDark ? palette.ornament : palette.sand,
                      showLamp: false,
                    ),
                    MishkatArch(
                      width: 48.r,
                      color:
                          palette.isDark ? palette.purpleText : palette.goldInk,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
