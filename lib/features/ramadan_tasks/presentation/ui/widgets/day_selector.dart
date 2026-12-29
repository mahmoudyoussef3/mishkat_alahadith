import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';

class DaySelector extends StatelessWidget {
  final int selectedDay;
  final int start;
  final int end;
  final int todayDay;
  final ValueChanged<int> onSelect;

  const DaySelector({
    super.key,
    required this.selectedDay,
    required this.start,
    required this.end,
    required this.todayDay,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final days = List<int>.generate(end - start + 1, (i) => start + i);
    return SizedBox(
      height: AppSizes.touchTarget.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsetsDirectional.zero,
        itemCount: days.length,
        separatorBuilder: (_, __) => SizedBox(width: 8.w),
        itemBuilder: (_, idx) {
          final d = days[idx];
          final selected = d == selectedDay;
          final isToday = d == todayDay;
          return GestureDetector(
            onTap: () => onSelect(d),
            child: AnimatedContainer(
              duration: AppMotion.fast,
              curve: AppMotion.curve,
              width: AppSizes.touchTarget.w,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color:
                    selected
                        ? palette.primaryPurple
                        : isToday
                        ? palette.primarySoft
                        : palette.cardBackground,
                borderRadius: BorderRadius.circular(AppRadius.md.r),
                border: Border.all(
                  color:
                      selected || isToday ? Colors.transparent : palette.border,
                ),
              ),
              child: Text(
                '$d',
                style: TextStyles.titleSmall.copyWith(
                  color:
                      selected
                          ? ColorsManager.white
                          : isToday
                          ? palette.purpleText
                          : palette.primaryText,
                  fontWeight:
                      selected || isToday ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
