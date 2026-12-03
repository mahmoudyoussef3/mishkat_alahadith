import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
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
    final muted = palette.onHeaderMuted;
    final daysInMonth = hijri.daysInMonth;
    const tabular = [FontFeature.tabularFigures()];

    return Semantics(
      container: true,
      label:
          'اليوم ${formatHijriArabic(hijri)}، '
          'الموافق ${formatGregorianArabic(today.gregorian)}',
      excludeSemantics: true,
      child: HeroSurface(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.today_outlined, size: 18.r, color: muted),
                SizedBox(width: AppSpacing.s2.w),
                Text(
                  'اليوم',
                  style: TextStyles.bodyMedium.copyWith(
                    fontSize: 13.sp,
                    color: muted,
                  ),
                ),
                const Spacer(),
                if (daysInMonth != null)
                  Container(
                    constraints: BoxConstraints(minHeight: AppSizes.badge.r),
                    padding: EdgeInsets.symmetric(horizontal: 10.w),
                    decoration: ShapeDecoration(
                      color: palette.onHeader.withValues(alpha: 0.12),
                      shape: const StadiumBorder(),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'الشهر ${formatDayCount(daysInMonth)}',
                          style: TextStyles.chipLabel.copyWith(
                            color: palette.onHeader,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            SizedBox(height: AppSpacing.s3.h),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  toArabicDigits('${hijri.day}'),
                  style: TextStyles.screenTitle.copyWith(
                    fontSize: 56.sp,
                    height: 1.1,
                    color: palette.onHeader,
                    fontFeatures: tabular,
                  ),
                ),
                SizedBox(width: AppSpacing.s4.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        month,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyles.arabicTitle.copyWith(
                          fontSize: 24.sp,
                          color: palette.onHeader,
                        ),
                      ),
                      Text(
                        '${toArabicDigits('${hijri.year}')} هـ',
                        style: TextStyles.titleLarge.copyWith(
                          color: muted,
                          fontFeatures: tabular,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.s3.h),
            Container(
              height: 1,
              color: palette.onHeaderMuted.withValues(alpha: 0.24),
            ),
            SizedBox(height: AppSpacing.s3.h),
            Row(
              children: [
                Icon(Icons.wb_sunny_outlined, size: 16.r, color: muted),
                SizedBox(width: AppSpacing.s2.w),
                Expanded(
                  child: Text(
                    formatGregorianArabic(today.gregorian),
                    style: TextStyles.bodyMedium.copyWith(
                      fontSize: 13.sp,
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
  Widget build(BuildContext context) => CalendarCardError(
    title: 'تعذر جلب تاريخ اليوم',
    message: message,
    onRetry: onRetry,
  );
}
