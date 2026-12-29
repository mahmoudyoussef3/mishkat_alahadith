import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';

class TableOverallProgress extends StatelessWidget {
  final double overallPercent;
  final int todayDay;

  const TableOverallProgress({
    super.key,
    required this.overallPercent,
    required this.todayDay,
  });

  String _toArabicNumerals(int number) {
    const arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return number
        .toString()
        .split('')
        .map((d) => arabicDigits[int.parse(d)])
        .join();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final percent = overallPercent.clamp(0.0, 1.0);
    return Container(
      margin: EdgeInsetsDirectional.only(bottom: AppSpacing.s3.h),
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.s4.w,
        vertical: AppSpacing.s3.h,
      ),
      decoration: AppSurfaces.card(palette, radius: AppRadius.lg.r),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.grid_view_rounded,
                size: 18.r,
                color: palette.secondaryText,
              ),
              SizedBox(width: AppSpacing.s2.w),
              Text(
                'التقدم الكلي',
                style: TextStyles.titleSmall.copyWith(
                  color: palette.primaryText,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                'اليوم ${_toArabicNumerals(todayDay)} من ٣٠',
                style: TextStyles.caption.copyWith(color: palette.gray),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.s3.h),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: percent),
            duration: AppMotion.base,
            curve: AppMotion.curve,
            builder: (_, value, __) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    child: LinearProgressIndicator(
                      value: value,
                      minHeight: 8.h,
                      color: palette.primaryPurple,
                      backgroundColor: palette.lightGray,
                    ),
                  ),
                  SizedBox(height: AppSpacing.s2.h),
                  Text(
                    '${(value * 100).toInt()}%',
                    style: TextStyles.caption.copyWith(
                      color: palette.purpleText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
