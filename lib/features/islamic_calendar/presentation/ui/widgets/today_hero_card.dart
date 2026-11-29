import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/core/widgets/hero_surface.dart';

import '../../../domain/entities/date_conversion.dart';
import '../../logic/calendar_home/islamic_calendar_home_cubit.dart';
import '../../logic/calendar_section.dart';
import '../calendar_labels.dart';
import 'calendar_card_states.dart';

/// Today's Hijri date, large, with the Gregorian date under it.
class TodayHeroCard extends StatelessWidget {
  const TodayHeroCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      IslamicCalendarHomeCubit,
      IslamicCalendarHomeState,
      CalendarSection<DateConversion>
    >(
      selector: (state) => state.today,
      builder:
          (context, today) => switch (today) {
            SectionLoading() => CalendarCardShimmer(height: 196.h),
            SectionFailure(:final message) => _TodayFailure(
              message: message,
              onRetry: context.read<IslamicCalendarHomeCubit>().loadToday,
            ),
            SectionLoaded(:final data) => _TodayHero(today: data),
          },
    );
  }
}

class _TodayHero extends StatelessWidget {
  const _TodayHero({required this.today});

  final DateConversion today;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final hijri = today.hijri;
    final month =
        hijri.monthNameArabic.isNotEmpty
            ? hijri.monthNameArabic
            : hijriMonthArabic(hijri.month);
    final muted = Colors.white.withValues(alpha: 0.75);
    final daysInMonth = hijri.daysInMonth;

    return Semantics(
      container: true,
      label:
          'اليوم ${formatHijriArabic(hijri)}، '
          'الموافق ${formatGregorianArabic(today.gregorian)}',
      excludeSemantics: true,
      child: HeroSurface(
        radius: 24.r,
        padding: EdgeInsets.all(20.r),
        imageOpacity: 0.26,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  Icons.today_rounded,
                  size: 18.r,
                  color: palette.goldBright,
                ),
                SizedBox(width: 6.w),
                Text(
                  'اليوم',
                  style: TextStyles.caption.copyWith(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    color: muted,
                  ),
                ),
                const Spacer(),
                if (daysInMonth != null)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 3.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Text(
                      'الشهر ${formatDayCount(daysInMonth)}',
                      style: TextStyles.labelSmall.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(height: 14.h),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  toArabicDigits('${hijri.day}'),
                  style: TextStyles.screenTitle.copyWith(
                    fontSize: 58.sp,
                    height: 1.1,
                    color: palette.goldBright,
                  ),
                ),
                SizedBox(width: 14.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        month,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyles.readingMedium.copyWith(
                          fontSize: 24.sp,
                          height: 1.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        '${toArabicDigits('${hijri.year}')} هـ',
                        style: TextStyles.titleLarge.copyWith(
                          fontWeight: FontWeight.w700,
                          color: muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 14.h),
            Container(height: 1, color: Colors.white.withValues(alpha: 0.12)),
            SizedBox(height: 12.h),
            Row(
              children: [
                Icon(Icons.wb_sunny_outlined, size: 16.r, color: muted),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    formatGregorianArabic(today.gregorian),
                    style: TextStyles.titleSmall.copyWith(
                      fontWeight: FontWeight.w600,
                      color: muted,
                    ),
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

class _TodayFailure extends StatelessWidget {
  const _TodayFailure({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return HeroSurface(
      radius: 24.r,
      showImage: false,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'تعذر جلب تاريخ اليوم',
                  style: TextStyles.titleMedium.copyWith(
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  message,
                  style: TextStyles.caption.copyWith(
                    color: Colors.white.withValues(alpha: 0.72),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          AppIconButton(
            tooltip: 'إعادة المحاولة',
            icon: Icons.refresh_rounded,
            variant: AppIconButtonVariant.glass,
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}
