import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_time_format.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';

/// Seven bars, one per day, with the goal marked across them. A bar that
/// reaches the goal is drawn in full colour, the others softer.
class WirdWeekChart extends StatelessWidget {
  const WirdWeekChart({
    super.key,
    required this.title,
    required this.unit,
    required this.dates,
    required this.values,
    required this.goal,
    required this.color,
  }) : assert(dates.length == values.length);

  final String title;
  final String unit;

  /// Oldest first.
  final List<DateTime> dates;
  final List<int> values;
  final int goal;
  final Color color;

  static const double _barAreaHeight = 96;

  @override
  Widget build(BuildContext context) {
    final peak = values.fold(goal, (a, b) => b > a ? b : a);
    final height = _barAreaHeight.h;

    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 12.h),
      decoration: BoxDecoration(
        color: ColorsManager.cardBackground,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: ColorsManager.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: TextStyles.titleSmall)),
              Text(
                'الهدف ${toArabicDigits('$goal')} $unit',
                style: TextStyles.caption,
              ),
            ],
          ),
          SizedBox(height: 14.h),
          SizedBox(
            height: height,
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: height * (goal / peak),
                  child: Divider(
                    height: 1,
                    thickness: 1,
                    color: color.withValues(alpha: 0.55),
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (var i = 0; i < values.length; i++)
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 5.w),
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: TweenAnimationBuilder<double>(
                              tween: Tween(end: values[i] / peak),
                              duration: const Duration(milliseconds: 500),
                              curve: Curves.easeOutCubic,
                              builder:
                                  (context, fraction, _) => Container(
                                    height: values[i] == 0
                                        ? 4.h
                                        : (height * fraction).clamp(4.h, height),
                                    decoration: BoxDecoration(
                                      color:
                                          values[i] >= goal
                                              ? color
                                              : color.withValues(alpha: 0.35),
                                      borderRadius: BorderRadius.circular(6.r),
                                    ),
                                  ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              for (var i = 0; i < dates.length; i++)
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        toArabicDigits('${values[i]}'),
                        style: TextStyles.caption.copyWith(
                          color: ColorsManager.primaryText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        arabicWeekdayInitial(dates[i]),
                        style: TextStyles.caption,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
