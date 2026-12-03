import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import '../../../domain/entities/ramadan_task_entity.dart';

class RamadanCalendarSheet extends StatefulWidget {
  final List<RamadanTaskEntity> allTasks;
  final int todayDay;

  const RamadanCalendarSheet({
    super.key,
    required this.allTasks,
    required this.todayDay,
  });

  static void show(
    BuildContext context, {
    required List<RamadanTaskEntity> allTasks,
    required int todayDay,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (_) => RamadanCalendarSheet(allTasks: allTasks, todayDay: todayDay),
    );
  }

  @override
  State<RamadanCalendarSheet> createState() => _RamadanCalendarSheetState();
}

class _RamadanCalendarSheetState extends State<RamadanCalendarSheet> {
  int? _selectedDay;

  List<RamadanTaskEntity> get _dailyTasks =>
      widget.allTasks.where((t) => t.type == TaskType.daily).toList();

  List<RamadanTaskEntity> _todayOnlyForDay(int day) =>
      widget.allTasks
          .where((t) => t.type == TaskType.todayOnly && t.createdForDay == day)
          .toList();

  List<RamadanTaskEntity> get _allTodayOnly =>
      widget.allTasks.where((t) => t.type == TaskType.todayOnly).toList();

  int _dailyCompletedOnDay(int day) =>
      _dailyTasks.where((t) => t.completedDays.contains(day)).length;

  int _todayOnlyCompletedOnDay(int day) =>
      _todayOnlyForDay(day).where((t) => t.completedDays.contains(day)).length;

  double _completionRatio(int day) {
    final todayOnlyForThisDay = _todayOnlyForDay(day);
    final total = _dailyTasks.length + todayOnlyForThisDay.length;
    if (total == 0) return 0;
    final completed = _dailyCompletedOnDay(day) + _todayOnlyCompletedOnDay(day);
    return completed / total;
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return SafeArea(
      top: false,
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: DraggableScrollableSheet(
          initialChildSize: 0.75,
          minChildSize: 0.5,
          maxChildSize: 0.92,
          builder: (_, scrollController) {
            return Container(
              decoration: BoxDecoration(
                color: palette.elevatedSurface,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(AppRadius.lg.r),
                ),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      top: AppSpacing.s3.h,
                      bottom: AppSpacing.s2.h,
                    ),
                    child: Container(
                      width: 36.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: palette.border,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                    ),
                  ),

                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: AppSpacing.s4.w,
                      end: AppSpacing.s1.w,
                    ),
                    child: Row(
                      children: [
                        Text('تقويم رمضان', style: TextStyles.sectionTitle),
                        const Spacer(),
                        _LegendDot(color: palette.success, label: 'مكتمل'),
                        SizedBox(width: AppSpacing.s3.w),
                        _LegendDot(color: palette.purpleText, label: 'جزئي'),
                        SizedBox(width: AppSpacing.s2.w),
                        AppIconButton(
                          tooltip: 'إغلاق',
                          icon: Icons.close_rounded,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: AppSpacing.s4.h),

                  Expanded(
                    child: ListView(
                      controller: scrollController,
                      padding: EdgeInsetsDirectional.symmetric(
                        horizontal: AppSpacing.s4.w,
                      ),
                      children: [
                        _buildCalendarGrid(),
                        SizedBox(height: AppSpacing.s3.h),

                        if (_allTodayOnly.isNotEmpty) ...[
                          _buildTodayOnlySection(palette),
                          SizedBox(height: AppSpacing.s3.h),
                        ],

                        if (_selectedDay != null) ...[
                          _buildDayDetail(_selectedDay!, palette),
                          SizedBox(height: AppSpacing.s4.h),
                        ],

                        _buildStatsSummary(palette),
                        SizedBox(height: AppSpacing.s6.h),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildCalendarGrid() {
    final rows = <Widget>[];
    for (int rowStart = 1; rowStart <= 30; rowStart += 7) {
      final rowEnd = (rowStart + 6).clamp(1, 30);
      final cells = <Widget>[];
      for (int day = rowStart; day <= rowEnd; day++) {
        cells.add(
          Expanded(
            child: _DayCell(
              day: day,
              ratio: _completionRatio(day),
              isToday: day == widget.todayDay,
              isFuture: day > widget.todayDay,
              isSelected: day == _selectedDay,
              onTap: () {
                setState(() {
                  _selectedDay = _selectedDay == day ? null : day;
                });
              },
            ),
          ),
        );
      }
      while (cells.length < 7) {
        cells.add(const Expanded(child: SizedBox()));
      }
      rows.add(
        Padding(
          padding: EdgeInsetsDirectional.only(bottom: AppSpacing.s1.h),
          child: Row(children: cells),
        ),
      );
    }
    return Column(children: rows);
  }

  Widget _buildTodayOnlySection(AppPalette palette) {
    final completed =
        _allTodayOnly
            .where((t) => t.completedDays.contains(t.createdForDay))
            .length;
    return Container(
      padding: EdgeInsetsDirectional.all(AppSpacing.s4.w),
      decoration: AppSurfaces.card(palette, radius: AppRadius.lg.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.today_rounded,
                color: palette.secondaryText,
                size: 20.r,
              ),
              SizedBox(width: AppSpacing.s2.w),
              Text(
                'مهام اليوم فقط',
                style: TextStyles.titleMedium.copyWith(
                  color: palette.primaryText,
                ),
              ),
              const Spacer(),
              Text(
                '$completed / ${_allTodayOnly.length}',
                style: TextStyles.caption.copyWith(color: palette.gray),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.s3.h),
          ..._allTodayOnly.map((t) {
            final done = t.completedDays.contains(t.createdForDay);
            return Padding(
              padding: EdgeInsetsDirectional.only(bottom: AppSpacing.s2.h),
              child: Row(
                children: [
                  Icon(
                    done
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: done ? palette.success : palette.gray,
                    size: 18.r,
                  ),
                  SizedBox(width: AppSpacing.s2.w),
                  Expanded(
                    child: Text(
                      t.title,
                      style: TextStyles.bodyMedium.copyWith(
                        decoration: done ? TextDecoration.lineThrough : null,
                        decorationColor: palette.secondaryText,
                        color:
                            done ? palette.secondaryText : palette.primaryText,
                      ),
                    ),
                  ),
                  Text(
                    'اليوم ${t.createdForDay}',
                    style: TextStyles.caption.copyWith(color: palette.gray),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildDayDetail(int day, AppPalette palette) {
    final todayOnlyForDay = _todayOnlyForDay(day);
    final allTasksForDay = [..._dailyTasks, ...todayOnlyForDay];
    final completed = _dailyCompletedOnDay(day) + _todayOnlyCompletedOnDay(day);
    final total = allTasksForDay.length;
    final isFuture = day > widget.todayDay;

    return Container(
      padding: EdgeInsetsDirectional.all(AppSpacing.s4.w),
      decoration: AppSurfaces.card(palette, radius: AppRadius.lg.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40.r,
                height: 40.r,
                decoration: BoxDecoration(
                  color: palette.primaryPurple,
                  borderRadius: BorderRadius.circular(AppRadius.md.r),
                ),
                alignment: Alignment.center,
                child: Text(
                  '$day',
                  style: TextStyles.titleLarge.copyWith(
                    color: ColorsManager.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              SizedBox(width: AppSpacing.s3.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'اليوم $day من رمضان',
                      style: TextStyles.titleMedium.copyWith(
                        color: palette.primaryText,
                      ),
                    ),
                    Text(
                      isFuture
                          ? 'لم يأتِ بعد'
                          : day == widget.todayDay
                          ? 'اليوم الحالي'
                          : '$completed من $total مهمة مكتملة',
                      style: TextStyles.caption.copyWith(color: palette.gray),
                    ),
                  ],
                ),
              ),
              if (!isFuture && total > 0)
                _MiniProgressRing(ratio: total == 0 ? 0 : completed / total),
            ],
          ),
          if (!isFuture && allTasksForDay.isNotEmpty) ...[
            SizedBox(height: AppSpacing.s3.h),
            ...allTasksForDay.map((t) {
              final relevantDay =
                  t.type == TaskType.daily ? day : t.createdForDay;
              final done = t.completedDays.contains(relevantDay);
              return Padding(
                padding: EdgeInsetsDirectional.only(bottom: AppSpacing.s1.h),
                child: Row(
                  children: [
                    Icon(
                      done
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      color: done ? palette.success : palette.gray,
                      size: 16.r,
                    ),
                    SizedBox(width: AppSpacing.s2.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.title,
                            style: TextStyles.bodyMedium.copyWith(
                              decoration:
                                  done ? TextDecoration.lineThrough : null,
                              decorationColor: palette.secondaryText,
                              color:
                                  done
                                      ? palette.secondaryText
                                      : palette.primaryText,
                            ),
                          ),
                          if (t.description.isNotEmpty)
                            Text(
                              t.description,
                              style: TextStyles.caption.copyWith(
                                color: palette.gray,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _buildStatsSummary(AppPalette palette) {
    int perfectDays = 0;
    int totalCompletions = 0;
    for (int d = 1; d <= widget.todayDay; d++) {
      final completed = _dailyCompletedOnDay(d);
      totalCompletions += completed;
      if (_dailyTasks.isNotEmpty && completed == _dailyTasks.length) {
        perfectDays++;
      }
    }

    int streak = 0;
    for (int d = widget.todayDay; d >= 1; d--) {
      if (_dailyTasks.isNotEmpty &&
          _dailyCompletedOnDay(d) == _dailyTasks.length) {
        streak++;
      } else {
        break;
      }
    }

    return Container(
      padding: EdgeInsetsDirectional.all(AppSpacing.s4.w),
      decoration: AppSurfaces.card(palette, radius: AppRadius.lg.r),
      child: Row(
        children: [
          Expanded(
            child: _StatItem(
              icon: Icons.local_fire_department_rounded,
              iconColor: palette.purpleText,
              label: 'التوالي',
              value: '$streak يوم',
            ),
          ),
          Container(width: 1, height: 40.h, color: palette.border),
          Expanded(
            child: _StatItem(
              icon: Icons.emoji_events_rounded,
              iconColor: palette.purpleText,
              label: 'أيام مثالية',
              value: '$perfectDays',
            ),
          ),
          Container(width: 1, height: 40.h, color: palette.border),
          Expanded(
            child: _StatItem(
              icon: Icons.done_all_rounded,
              iconColor: palette.success,
              label: 'إنجازات',
              value: '$totalCompletions',
            ),
          ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  final int day;
  final double ratio;
  final bool isToday;
  final bool isFuture;
  final bool isSelected;
  final VoidCallback onTap;

  const _DayCell({
    required this.day,
    required this.ratio,
    required this.isToday,
    required this.isFuture,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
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
        onTap: onTap,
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
                '$day',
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

class _MiniProgressRing extends StatelessWidget {
  final double ratio;
  const _MiniProgressRing({required this.ratio});

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return SizedBox(
      width: 44.r,
      height: 44.r,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: ratio.clamp(0.0, 1.0)),
        duration: AppMotion.base,
        curve: AppMotion.curve,
        builder: (_, value, __) {
          return Stack(
            alignment: Alignment.center,
            children: [
              SizedBox.expand(
                child: CircularProgressIndicator(
                  value: value,
                  strokeWidth: 3.r,
                  strokeCap: StrokeCap.round,
                  backgroundColor: palette.lightGray,
                  color: value >= 1.0 ? palette.success : palette.primaryPurple,
                ),
              ),
              Text(
                '${(value * 100).toInt()}%',
                style: TextStyles.caption.copyWith(
                  fontWeight: FontWeight.w600,
                  color: palette.primaryText,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  const _StatItem({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Column(
      children: [
        Icon(icon, color: iconColor, size: AppSizes.icon.r),
        SizedBox(height: AppSpacing.s1.h),
        Text(
          value,
          style: TextStyles.titleMedium.copyWith(
            fontWeight: FontWeight.w700,
            color: palette.primaryText,
          ),
        ),
        Text(label, style: TextStyles.caption.copyWith(color: palette.gray)),
      ],
    );
  }
}
