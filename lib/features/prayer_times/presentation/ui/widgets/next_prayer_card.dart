import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_time_format.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/mishkat_arch.dart';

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
    final ink = palette.isDark ? palette.onHeader : palette.primaryText;
    final muted = palette.isDark ? palette.onHeaderMuted : palette.goldInk;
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
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: palette.isDark ? palette.heroBackground : palette.goldSoft,
          borderRadius: BorderRadius.circular(AppRadius.lg.r),
          border: Border.all(
            color: palette.isDark ? palette.border : palette.ornament,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.s4.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('الصلاة القادمة', style: small),
                        Text(
                          nextPrayerLabel,
                          style: TextStyles.arabicTitle.copyWith(
                            fontSize: 29.sp,
                            color: ink,
                          ),
                        ),
                        Text(
                          formatArabicClock(nextPrayerTime),
                          style: TextStyles.titleLarge.copyWith(
                            color: ink,
                            fontFeatures: _tabular,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 12.w),
                  MishkatArch(
                    width: 52.r,
                    color:
                        palette.isDark ? palette.goldBright : palette.goldInk,
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.s3.h),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 10.w,
                runSpacing: 4.h,
                children: [
                  Text('الوقت المتبقي', style: small),
                  Text(
                    _countdown(remaining),
                    textDirection: TextDirection.ltr,
                    style: TextStyles.titleLarge.copyWith(
                      height: 1.3,
                      color: ink,
                      fontFeatures: _tabular,
                    ),
                  ),
                ],
              ),
              if (progress != null &&
                  previousLabel != null &&
                  previousTime != null) ...[
                SizedBox(height: AppSpacing.s2.h),
                LinearProgressIndicator(
                  value: progress,
                  minHeight: 3.h,
                  borderRadius: BorderRadius.circular(3.r),
                  color: palette.isDark ? palette.onHeader : palette.goldInk,
                  backgroundColor: muted.withValues(alpha: 0.24),
                ),
                SizedBox(height: AppSpacing.s2.h),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 8.w,
                  runSpacing: 4.h,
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
      ),
    );
  }
}
