import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import '../../../../domain/entities/ramadan_task_entity.dart';

class MonthlyCalendarView extends StatelessWidget {
  final List<RamadanTaskEntity> allTasks;
  final int todayDay;
  final int? selectedDay;
  final ValueChanged<int?> onDaySelected;

  const MonthlyCalendarView({
    super.key,
    required this.allTasks,
    required this.todayDay,
    required this.selectedDay,
    required this.onDaySelected,
  });

  List<RamadanTaskEntity> get _dailyTasks =>
      allTasks.where((t) => t.type == TaskType.daily).toList();

  List<RamadanTaskEntity> _todayOnlyForDay(int day) =>
      allTasks
          .where((t) => t.type == TaskType.todayOnly && t.createdForDay == day)
          .toList();

  double _completionRatio(int day) {
    final todayOnly = _todayOnlyForDay(day);
    final total = _dailyTasks.length + todayOnly.length;
    if (total == 0) return 0;
    final dailyDone =
        _dailyTasks.where((t) => t.completedDays.contains(day)).length;
    final todayOnlyDone =
        todayOnly.where((t) => t.completedDays.contains(day)).length;
    return (dailyDone + todayOnlyDone) / total;
  }

  int _completedCount(int day) {
    final todayOnly = _todayOnlyForDay(day);
    final dailyDone =
        _dailyTasks.where((t) => t.completedDays.contains(day)).length;
    final todayOnlyDone =
        todayOnly.where((t) => t.completedDays.contains(day)).length;
    return dailyDone + todayOnlyDone;
  }

  int _totalCount(int day) {
    return _dailyTasks.length + _todayOnlyForDay(day).length;
  }

  static const _weekLabels = [
    'الأسبوع ١',
    'الأسبوع ٢',
    'الأسبوع ٣',
    'الأسبوع ٤',
  ];

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Container(
      decoration: AppSurfaces.card(palette, radius: AppRadius.lg.r),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              AppSpacing.s4.w,
              AppSpacing.s3.h,
              AppSpacing.s4.w,
              AppSpacing.s3.h,
            ),
            child: Row(
              children: [
                Text(
                  'تقويم الشهر',
                  style: TextStyles.titleLarge.copyWith(
                    color: palette.primaryText,
                  ),
                ),
                const Spacer(),
                _LegendDot(color: palette.success, label: 'مكتمل'),
                SizedBox(width: AppSpacing.s2.w),
                _LegendDot(color: palette.purpleText, label: 'جزئي'),
                SizedBox(width: AppSpacing.s2.w),
                _LegendDot(color: palette.mediumGray, label: 'فارغ'),
              ],
            ),
          ),

          Divider(height: 1, color: palette.border),

          for (int week = 0; week < 4; week++) ...[
            _buildWeekSection(week, palette),
            if (week < 3)
              Divider(
                height: 1,
                indent: AppSpacing.s4.w,
                endIndent: AppSpacing.s4.w,
                color: palette.border,
              ),
          ],

          SizedBox(height: AppSpacing.s2.h),
        ],
      ),
    );
  }

  Widget _buildWeekSection(int weekIndex, AppPalette palette) {
    final start = weekIndex * 7 + 1;
    final end = weekIndex == 3 ? 30 : (weekIndex + 1) * 7;

    double weekTotal = 0;
    double weekCompleted = 0;
    for (int d = start; d <= end; d++) {
      if (d <= todayDay) {
        weekTotal += _totalCount(d);
        weekCompleted += _completedCount(d);
      }
    }
    final weekPercent = weekTotal > 0 ? weekCompleted / weekTotal : 0.0;

    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        AppSpacing.s3.w,
        AppSpacing.s3.h,
        AppSpacing.s3.w,
        AppSpacing.s2.h,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                _weekLabels[weekIndex],
                style: TextStyles.chipLabel.copyWith(
                  color: palette.secondaryText,
                ),
              ),
              SizedBox(width: AppSpacing.s2.w),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: weekPercent.clamp(0.0, 1.0)),
                    duration: AppMotion.base,
                    curve: AppMotion.curve,
                    builder: (_, value, __) {
                      return LinearProgressIndicator(
                        value: value,
                        minHeight: 4.h,
                        backgroundColor: palette.lightGray,
                        color:
                            weekPercent >= 1.0
                                ? palette.success
                                : palette.primaryPurple,
                      );
                    },
                  ),
                ),
              ),
              SizedBox(width: AppSpacing.s2.w),
              Text(
                '${(weekPercent * 100).toInt()}%',
                style: TextStyles.caption.copyWith(color: palette.gray),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.s2.h),

          Row(
            children: [
              for (int day = start; day <= end; day++)
                Expanded(child: _buildDayCell(day, palette)),

              for (int i = 0; i < 7 - (end - start + 1); i++)
                const Expanded(child: SizedBox()),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDayCell(int day, AppPalette palette) {
    final isFuture = day > todayDay;
    final ratio = isFuture ? 0.0 : _completionRatio(day);
    final isSelected = day == selectedDay;
    final isToday = day == todayDay;

    final (Color bgColor, Color textColor) =
        isSelected
            ? (palette.primaryPurple, ColorsManager.white)
            : isFuture
            ? (palette.cardBackground, palette.disabledText)
            : ratio >= 1.0
            ? (palette.success, ColorsManager.white)
            : ratio > 0
            ? (palette.primarySoft, palette.primaryText)
            : (palette.lightGray, palette.primaryText);

    return Semantics(
      button: true,
      selected: isSelected,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onDaySelected(isSelected ? null : day);
        },
        child: AnimatedContainer(
          duration: AppMotion.fast,
          curve: AppMotion.curve,
          margin: EdgeInsetsDirectional.all(2.w),
          height: AppSizes.touchTarget.r,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(AppRadius.sm.r),
            border: Border.all(
              color:
                  isToday && !isSelected
                      ? palette.primaryPurple
                      : isFuture
                      ? palette.border
                      : Colors.transparent,
              width: isToday && !isSelected ? 2 : 1,
            ),
          ),
          alignment: Alignment.center,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _toArabicNumerals(day),
                style: TextStyles.titleSmall.copyWith(
                  color: textColor,
                  fontWeight:
                      isToday || isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
              if (!isFuture && ratio > 0 && ratio < 1.0 && !isSelected)
                Container(
                  margin: EdgeInsetsDirectional.only(top: 2.h),
                  width: 4.r,
                  height: 4.r,
                  decoration: BoxDecoration(
                    color: palette.purpleText,
                    shape: BoxShape.circle,
                  ),
                ),
              if (!isFuture && ratio >= 1.0 && !isSelected)
                Icon(
                  Icons.check_rounded,
                  size: 12.r,
                  color: ColorsManager.white,
                ),
            ],
          ),
        ),
      ),
    );
  }

  static String _toArabicNumerals(int number) {
    const arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return number
        .toString()
        .split('')
        .map((d) => arabicDigits[int.parse(d)])
        .join();
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8.r,
          height: 8.r,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        SizedBox(width: AppSpacing.s1.w),
        Text(
          label,
          style: TextStyles.caption.copyWith(
            color: AppPaletteOverride.of(context).secondaryText,
          ),
        ),
      ],
    );
  }
}
