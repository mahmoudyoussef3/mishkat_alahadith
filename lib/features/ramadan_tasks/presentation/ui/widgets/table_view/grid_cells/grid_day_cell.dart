import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import '../table_utils.dart';

class GridDayCell extends StatelessWidget {
  final int day;
  final bool isToday;

  const GridDayCell({super.key, required this.day, required this.isToday});

  @override
  Widget build(BuildContext context) {
    if (isToday) {
      return Center(
        child: Container(
          width: 44.r,
          padding: EdgeInsetsDirectional.symmetric(vertical: AppSpacing.s1.h),
          decoration: BoxDecoration(
            color: ColorsManager.primaryPurple,
            borderRadius: BorderRadius.circular(AppRadius.sm.r),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                toArabicNumerals(day),
                style: TextStyles.titleSmall.copyWith(
                  color: ColorsManager.white,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ),
              // Below the 12pt floor on purpose: the label sits under the
              // number inside a 44pt cell.
              Text(
                'اليوم',
                style: TextStyles.caption.copyWith(
                  fontSize: 10.sp,
                  color: ColorsManager.white,
                  fontWeight: FontWeight.w600,
                  height: 1,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Center(
      child: Text(
        toArabicNumerals(day),
        style: TextStyles.titleSmall.copyWith(color: ColorsManager.primaryText),
      ),
    );
  }
}
