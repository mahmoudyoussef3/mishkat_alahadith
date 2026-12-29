import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';

class RamadanProgress extends StatelessWidget {
  final int todayDay;
  final double dailyPercent;
  final double overallPercent;
  final double weeklyPercent;
  final int dailyCompleted;
  final int dailyTotal;
  final String? motivationalText;
  final String hijriDateString;

  const RamadanProgress({
    super.key,
    required this.todayDay,
    required this.dailyPercent,
    required this.overallPercent,
    required this.weeklyPercent,
    required this.dailyCompleted,
    required this.dailyTotal,
    this.motivationalText,
    required this.hijriDateString,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Container(
      decoration: AppSurfaces.card(palette, radius: AppRadius.lg.r),
      padding: EdgeInsetsDirectional.all(AppSpacing.s4.w),
      child: Column(
        children: [
          Row(
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: dailyPercent.clamp(0.0, 1.0)),
                duration: AppMotion.base,
                curve: AppMotion.curve,
                builder: (_, value, __) {
                  return SizedBox(
                    width: 72.w,
                    height: 72.w,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 72.w,
                          height: 72.w,
                          child: CircularProgressIndicator(
                            value: value,
                            strokeWidth: 6.w,
                            strokeCap: StrokeCap.round,
                            backgroundColor: palette.lightGray,
                            color: palette.primaryPurple,
                          ),
                        ),
                        Text(
                          '${(value * 100).toInt()}%',
                          style: TextStyles.headlineSmall.copyWith(
                            color: palette.primaryText,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              SizedBox(width: AppSpacing.s4.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'اليوم $hijriDateString',
                      style: TextStyles.titleLarge.copyWith(
                        color: palette.primaryText,
                      ),
                    ),
                    SizedBox(height: AppSpacing.s1.h),
                    Text(
                      '$dailyCompleted من $dailyTotal مهمة مكتملة',
                      style: TextStyles.bodyMedium.copyWith(
                        color: palette.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: AppSpacing.s4.h),

          _ProgressBar(
            label: 'التقدّم الكلي',
            percent: overallPercent,
            barColor: palette.primaryPurple,
          ),
          SizedBox(height: AppSpacing.s3.h),
          _ProgressBar(
            label: 'تقدّم الأسبوع',
            percent: weeklyPercent,
            barColor: palette.primaryPurple,
          ),

          if (motivationalText != null) ...[
            SizedBox(height: AppSpacing.s3.h),
            Container(
              width: double.infinity,
              padding: EdgeInsetsDirectional.symmetric(
                vertical: AppSpacing.s2.h,
                horizontal: AppSpacing.s3.w,
              ),
              decoration: BoxDecoration(
                color: palette.primarySoft,
                borderRadius: BorderRadius.circular(AppRadius.md.r),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.auto_awesome,
                    color: palette.purpleText,
                    size: 18.r,
                  ),
                  SizedBox(width: AppSpacing.s2.w),
                  Flexible(
                    child: Text(
                      motivationalText!,
                      style: TextStyles.titleSmall.copyWith(
                        color: palette.darkPurpleText,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  final String label;
  final double percent;
  final Color barColor;

  const _ProgressBar({
    required this.label,
    required this.percent,
    required this.barColor,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final capped = percent.clamp(0.0, 1.0);
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyles.titleSmall.copyWith(
                  color: palette.secondaryText,
                ),
              ),
            ),
            Text(
              '${(capped * 100).toStringAsFixed(0)}%',
              style: TextStyles.caption.copyWith(color: palette.gray),
            ),
          ],
        ),
        SizedBox(height: AppSpacing.s2.h),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: capped),
            duration: AppMotion.base,
            curve: AppMotion.curve,
            builder: (_, value, __) {
              return LinearProgressIndicator(
                value: value,
                minHeight: 8.h,
                color: barColor,
                backgroundColor: palette.lightGray,
              );
            },
          ),
        ),
      ],
    );
  }
}
