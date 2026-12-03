import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_time_format.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/hero_surface.dart';

const _tabular = [FontFeature.tabularFigures()];

/// The next prayer on the header surface: its name, its time in large
/// tabular figures, a live countdown, and how far the current prayer
/// window has run.
class NextPrayerCard extends StatelessWidget {
  const NextPrayerCard({
    super.key,
    required this.nextPrayerLabel,
    required this.nextPrayerTime,
    required this.remaining,
    this.previousPrayerLabel,
    this.previousPrayerTime,
  });

  final String nextPrayerLabel;
  final DateTime nextPrayerTime;
  final Duration remaining;
  final String? previousPrayerLabel;
  final DateTime? previousPrayerTime;

  static String _countdown(Duration remaining) {
    final seconds = remaining.inSeconds.clamp(0, 99 * 3600);
    String two(int value) => value.toString().padLeft(2, '0');
    return toArabicDigits(
      '${two(seconds ~/ 3600)}:${two(seconds % 3600 ~/ 60)}:${two(seconds % 60)}',
    );
  }

  double? get _progress {
    final previous = previousPrayerTime;
    if (previous == null) return null;
    final window = nextPrayerTime.difference(previous).inSeconds;
    if (window <= 0) return null;
    return (1 - remaining.inSeconds / window).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final muted = palette.onHeaderMuted;
    final small = TextStyles.caption.copyWith(
      fontSize: 13.sp,
      color: muted,
      fontFeatures: _tabular,
    );
    final progress = _progress;
    final previousLabel = previousPrayerLabel;
    final previousTime = previousPrayerTime;

    return Semantics(
      label:
          'الصلاة القادمة $nextPrayerLabel ${formatArabicClock(nextPrayerTime)}، '
          'بعد ${formatArabicCountdown(remaining)}',
      excludeSemantics: true,
      child: HeroSurface(
        padding: EdgeInsets.all(AppSpacing.s5.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('الصلاة القادمة', style: small),
            SizedBox(height: AppSpacing.s1.h),
            Text(
              nextPrayerLabel,
              style: TextStyles.screenTitle.copyWith(color: palette.onHeader),
            ),
            Text(
              formatArabicClock(nextPrayerTime),
              style: TextStyle(
                fontSize: 40.sp,
                height: 1.2,
                fontWeight: FontWeight.w600,
                color: palette.onHeader,
                fontFeatures: _tabular,
              ),
            ),
            SizedBox(height: AppSpacing.s1.h),
            Row(
              children: [
                Text(
                  'متبقٍ',
                  style: TextStyles.bodyMedium.copyWith(
                    fontSize: 15.sp,
                    color: muted,
                  ),
                ),
                SizedBox(width: AppSpacing.s2.w),
                Text(
                  _countdown(remaining),
                  textDirection: TextDirection.ltr,
                  style: TextStyles.titleLarge.copyWith(
                    height: 1.4,
                    color: palette.onHeader,
                    fontFeatures: _tabular,
                  ),
                ),
              ],
            ),
            if (progress != null &&
                previousLabel != null &&
                previousTime != null) ...[
              SizedBox(height: AppSpacing.s4.h),
              ClipRRect(
                borderRadius: BorderRadius.circular(2.r),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 4.h,
                  color: palette.onHeader,
                  backgroundColor: muted.withValues(alpha: 0.24),
                ),
              ),
              SizedBox(height: AppSpacing.s2.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '$previousLabel ${formatArabicClock(previousTime)}',
                    style: small,
                  ),
                  Text(
                    '$nextPrayerLabel ${formatArabicClock(nextPrayerTime)}',
                    style: small,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
