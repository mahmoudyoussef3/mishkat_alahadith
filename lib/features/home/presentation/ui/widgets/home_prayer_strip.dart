import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_time_format.dart';
import 'package:mishkat_almasabih/core/helpers/extensions.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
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
              _label(previous) != _label(current) ||
              _date(previous) != _date(current),
      builder: (context, state) {
        final label = _label(state);
        final hijriDate = formatArabicHijriDate(_date(state) ?? DateTime.now());

        if (!AppPaletteOverride.of(context).isDark) {
          return _LightPrayerCard(label: label, hijriDate: hijriDate);
        }

        return Semantics(
          button: true,
          label: '$label، $hijriDate',
          excludeSemantics: true,
          child: Material(
            color: ColorsManager.cardBackground,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md.r),
              side: BorderSide(color: ColorsManager.border),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.md.r),
              onTap: () => openPrayerTimesFromHome(context),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: 48.h),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 8.h,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        size: 20.r,
                        color: ColorsManager.purpleText,
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyles.titleSmall.copyWith(
                            color: ColorsManager.primaryText,
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        hijriDate,
                        style: TextStyles.caption.copyWith(
                          color: ColorsManager.gray,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  static DateTime? _date(PrayerTimesState state) =>
      state is PrayerTimesLoaded ? state.date : null;

  /// A countdown within the last hour ("صلاة العصر بعد ٤٢ دقيقة · ٣:١٢ م"),
  /// otherwise just the time, which stays short enough for one line.
  static String _label(PrayerTimesState state) {
    if (state case PrayerTimesLoaded(
      :final nextPrayerLabel?,
      :final nextPrayerTime?,
      :final remaining?,
    )) {
      final clock = formatArabicClock(nextPrayerTime);
      if (remaining > const Duration(hours: 1)) {
        return 'صلاة $nextPrayerLabel · $clock';
      }
      return 'صلاة $nextPrayerLabel بعد ${formatArabicCountdown(remaining)}'
          ' · $clock';
    }
    return 'مواقيت الصلاة';
  }
}

/// A brass lamp inside the entrance to the daily prayer timetable.
class _LightPrayerCard extends StatelessWidget {
  const _LightPrayerCard({required this.label, required this.hijriDate});

  final String label;
  final String hijriDate;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final radius = BorderRadius.circular(AppRadius.lg.r);
    return Material(
      color: palette.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: palette.ornament),
      ),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [palette.cardBackground, palette.sandSoft],
          ),
          borderRadius: radius,
        ),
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
                          color: palette.goldInk,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        label,
                        style: TextStyles.arabicTitle.copyWith(
                          color: palette.purpleText,
                          fontSize: 23.sp,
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
                        color: palette.sand,
                        showLamp: false,
                      ),
                      MishkatArch(width: 48.r, color: palette.goldInk),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
