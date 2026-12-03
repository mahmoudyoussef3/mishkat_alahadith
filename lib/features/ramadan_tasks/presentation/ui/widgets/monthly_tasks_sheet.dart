import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_badge.dart';
import '../../../domain/entities/ramadan_task_entity.dart';

class MonthlyTasksSheet extends StatelessWidget {
  final List<RamadanTaskEntity> allTasks;
  final int todayDay;

  const MonthlyTasksSheet({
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
      builder: (_) => MonthlyTasksSheet(allTasks: allTasks, todayDay: todayDay),
    );
  }

  List<RamadanTaskEntity> get _dailyTasks =>
      allTasks.where((t) => t.type == TaskType.daily).toList();

  List<RamadanTaskEntity> _todayOnlyForDay(int day) =>
      allTasks
          .where((t) => t.type == TaskType.todayOnly && t.createdForDay == day)
          .toList();

  List<RamadanTaskEntity> _tasksForDay(int day) => [
    ..._dailyTasks,
    ..._todayOnlyForDay(day),
  ];

  int _completedCountForDay(int day) {
    final tasks = _tasksForDay(day);
    return tasks.where((t) {
      if (t.type == TaskType.daily) return t.completedDays.contains(day);
      return t.completedDays.contains(t.createdForDay);
    }).length;
  }

  double _completionRatio(int day) {
    final tasks = _tasksForDay(day);
    if (tasks.isEmpty) return 0;
    return _completedCountForDay(day) / tasks.length;
  }

  String _toArabicNumerals(int number) {
    const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return number.toString().split('').map((d) => digits[int.parse(d)]).join();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: DraggableScrollableSheet(
        initialChildSize: 0.92,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) {
          return Container(
            decoration: BoxDecoration(
              color: AppPaletteOverride.of(context).elevatedSurface,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(AppRadius.lg.r),
              ),
            ),
            child: Column(
              children: [
                _DragHandle(),

                _SheetHeader(
                  todayDay: todayDay,
                  totalDays: 30,
                  completedDays: _countFullyCompletedDays(),
                ),

                SizedBox(height: AppSpacing.s2.h),

                Expanded(
                  child: ListView.separated(
                    controller: scrollController,
                    padding: EdgeInsetsDirectional.only(
                      start: AppSpacing.s4.w,
                      end: AppSpacing.s4.w,
                      bottom: AppSpacing.s6.h,
                    ),
                    itemCount: 30,
                    separatorBuilder:
                        (_, __) => SizedBox(height: AppSpacing.s2.h),
                    itemBuilder: (_, index) {
                      final day = index + 1;
                      final tasks = _tasksForDay(day);
                      return _DayCard(
                        day: day,
                        todayDay: todayDay,
                        tasks: tasks,
                        completedCount: _completedCountForDay(day),
                        ratio: _completionRatio(day),
                        toArabicNumerals: _toArabicNumerals,
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  int _countFullyCompletedDays() {
    int count = 0;
    for (int day = 1; day <= todayDay; day++) {
      final tasks = _tasksForDay(day);
      if (tasks.isEmpty) continue;
      if (_completedCountForDay(day) == tasks.length) count++;
    }
    return count;
  }
}

class _DragHandle extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(
        top: AppSpacing.s3.h,
        bottom: AppSpacing.s1.h,
      ),
      child: Container(
        width: 36.w,
        height: 4.h,
        decoration: BoxDecoration(
          color: AppPaletteOverride.of(context).border,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
      ),
    );
  }
}

class _SheetHeader extends StatelessWidget {
  final int todayDay;
  final int totalDays;
  final int completedDays;

  const _SheetHeader({
    required this.todayDay,
    required this.totalDays,
    required this.completedDays,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Padding(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.s4.w,
        vertical: AppSpacing.s2.h,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('الخطة الشهرية', style: TextStyles.sectionTitle),
                    Text(
                      'مهامك لكل يوم من أيام رمضان',
                      style: TextStyles.caption.copyWith(color: palette.gray),
                    ),
                  ],
                ),
              ),
              AppBadge(
                label: '$completedDays / $totalDays',
                background: palette.successSoft,
                foreground: palette.success,
              ),
            ],
          ),
          SizedBox(height: AppSpacing.s3.h),
          Divider(height: 1, color: palette.border),
        ],
      ),
    );
  }
}

class _DayCard extends StatelessWidget {
  final int day;
  final int todayDay;
  final List<RamadanTaskEntity> tasks;
  final int completedCount;
  final double ratio;
  final String Function(int) toArabicNumerals;

  const _DayCard({
    required this.day,
    required this.todayDay,
    required this.tasks,
    required this.completedCount,
    required this.ratio,
    required this.toArabicNumerals,
  });

  bool get _isToday => day == todayDay;
  bool get _isFuture => day > todayDay;
  bool get _isFullyCompleted =>
      tasks.isNotEmpty && completedCount == tasks.length;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: palette.cardBackground,
        borderRadius: BorderRadius.circular(AppRadius.lg.r),
        border: Border.all(
          color: _isToday ? palette.primaryPurple : palette.border,
        ),
        boxShadow: AppShadows.card(palette),
      ),
      child: Column(
        children: [
          _DayHeaderBar(
            day: day,
            isToday: _isToday,
            isFuture: _isFuture,
            isFullyCompleted: _isFullyCompleted,
            completedCount: completedCount,
            totalCount: tasks.length,
            ratio: ratio,
            toArabicNumerals: toArabicNumerals,
          ),

          if (tasks.isEmpty)
            Padding(
              padding: EdgeInsetsDirectional.symmetric(
                vertical: AppSpacing.s3.h,
                horizontal: AppSpacing.s4.w,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox_rounded, size: 16.r, color: palette.gray),
                  SizedBox(width: AppSpacing.s2.w),
                  Text(
                    'لا توجد مهام',
                    style: TextStyles.caption.copyWith(color: palette.gray),
                  ),
                ],
              ),
            )
          else
            Padding(
              padding: EdgeInsetsDirectional.only(
                start: AppSpacing.s3.w,
                end: AppSpacing.s3.w,
                top: AppSpacing.s1.h,
                bottom: AppSpacing.s2.h,
              ),
              child: Column(
                children: [
                  for (int i = 0; i < tasks.length; i++) ...[
                    _TaskRow(task: tasks[i], day: day, isFuture: _isFuture),
                    if (i < tasks.length - 1)
                      Divider(height: 1, color: palette.border),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _DayHeaderBar extends StatelessWidget {
  final int day;
  final bool isToday;
  final bool isFuture;
  final bool isFullyCompleted;
  final int completedCount;
  final int totalCount;
  final double ratio;
  final String Function(int) toArabicNumerals;

  const _DayHeaderBar({
    required this.day,
    required this.isToday,
    required this.isFuture,
    required this.isFullyCompleted,
    required this.completedCount,
    required this.totalCount,
    required this.ratio,
    required this.toArabicNumerals,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final (Color tileColor, Color numberColor) =
        isToday
            ? (palette.primaryPurple, ColorsManager.white)
            : isFullyCompleted
            ? (palette.successSoft, palette.success)
            : isFuture
            ? (palette.lightGray, palette.gray)
            : (palette.lightGray, palette.secondaryText);

    return Container(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.s3.w,
        vertical: AppSpacing.s3.h,
      ),
      color: isToday ? palette.primarySoft : Colors.transparent,
      child: Row(
        children: [
          Container(
            width: 32.r,
            height: 32.r,
            decoration: BoxDecoration(
              color: tileColor,
              borderRadius: BorderRadius.circular(AppRadius.sm.r),
            ),
            alignment: Alignment.center,
            child: Text(
              toArabicNumerals(day),
              style: TextStyles.titleSmall.copyWith(
                color: numberColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          SizedBox(width: AppSpacing.s3.w),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'اليوم ${toArabicNumerals(day)}',
                      style: TextStyles.titleMedium.copyWith(
                        color:
                            isFuture
                                ? palette.secondaryText
                                : palette.primaryText,
                      ),
                    ),
                    if (isToday) ...[
                      SizedBox(width: AppSpacing.s2.w),
                      AppBadge(
                        label: 'اليوم',
                        background: palette.primaryPurple,
                        foreground: ColorsManager.white,
                      ),
                    ],
                  ],
                ),
                if (totalCount > 0) ...[
                  SizedBox(height: AppSpacing.s1.h),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          child: LinearProgressIndicator(
                            value: ratio.clamp(0.0, 1.0),
                            minHeight: 4.h,
                            color:
                                isFullyCompleted
                                    ? palette.success
                                    : palette.primaryPurple,
                            backgroundColor: palette.lightGray,
                          ),
                        ),
                      ),
                      SizedBox(width: AppSpacing.s2.w),
                      Text(
                        '$completedCount / $totalCount',
                        style: TextStyles.caption.copyWith(color: palette.gray),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          if (isFullyCompleted && totalCount > 0) ...[
            SizedBox(width: AppSpacing.s2.w),
            Icon(
              Icons.check_circle_rounded,
              color: palette.success,
              size: AppSizes.icon.r,
            ),
          ],
        ],
      ),
    );
  }
}

class _TaskRow extends StatelessWidget {
  final RamadanTaskEntity task;
  final int day;
  final bool isFuture;

  const _TaskRow({
    required this.task,
    required this.day,
    required this.isFuture,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final isDaily = task.type == TaskType.daily;
    final relevantDay = isDaily ? day : task.createdForDay;
    final isCompleted = task.completedDays.contains(relevantDay);

    return Padding(
      padding: EdgeInsetsDirectional.symmetric(
        vertical: AppSpacing.s2.h,
        horizontal: AppSpacing.s1.w,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsetsDirectional.only(top: 2.h),
            child: AnimatedContainer(
              duration: AppMotion.fast,
              width: 20.r,
              height: 20.r,
              decoration: BoxDecoration(
                color: isCompleted ? palette.success : Colors.transparent,
                borderRadius: BorderRadius.circular(5.r),
                border: Border.all(
                  color: isCompleted ? palette.success : palette.gray,
                  width: 1.5,
                ),
              ),
              child:
                  isCompleted
                      ? Icon(
                        Icons.check_rounded,
                        size: 14.r,
                        color: ColorsManager.white,
                      )
                      : null,
            ),
          ),
          SizedBox(width: AppSpacing.s3.w),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: TextStyles.bodyMedium.copyWith(
                    color:
                        isCompleted || isFuture
                            ? palette.secondaryText
                            : palette.primaryText,
                    decoration: isCompleted ? TextDecoration.lineThrough : null,
                    decorationColor: palette.secondaryText,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (task.description.isNotEmpty)
                  Text(
                    task.description,
                    style: TextStyles.caption.copyWith(color: palette.gray),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          SizedBox(width: AppSpacing.s2.w),

          isDaily
              ? AppBadge.tag('يومية')
              : AppBadge(
                label: 'مخصصة',
                background: palette.lightGray,
                foreground: palette.secondaryText,
              ),
        ],
      ),
    );
  }
}
