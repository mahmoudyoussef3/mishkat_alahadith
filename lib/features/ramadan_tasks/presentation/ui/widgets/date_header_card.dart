import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';

class DateHeaderCard extends StatelessWidget {
  final String hijriDate;
  final String gregorianDate;

  const DateHeaderCard({
    super.key,
    required this.hijriDate,
    required this.gregorianDate,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.s4.w,
        vertical: AppSpacing.s3.h,
      ),
      decoration: AppSurfaces.card(palette, radius: AppRadius.lg.r),
      child: Row(
        children: [
          Container(
            width: 36.r,
            height: 36.r,
            decoration: BoxDecoration(
              color: palette.primarySoft,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(
              Icons.nights_stay_rounded,
              color: palette.purpleText,
              size: 20.r,
            ),
          ),
          SizedBox(width: AppSpacing.s3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hijriDate,
                  style: TextStyles.titleMedium.copyWith(
                    color: palette.primaryText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: AppSpacing.s1.h),
                Text(
                  gregorianDate,
                  style: TextStyles.caption.copyWith(color: palette.gray),
                ),
              ],
            ),
          ),
          Icon(Icons.calendar_today_rounded, color: palette.gray, size: 20.r),
        ],
      ),
    );
  }
}
