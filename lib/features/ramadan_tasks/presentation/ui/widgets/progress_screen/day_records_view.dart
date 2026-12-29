import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_badge.dart';
import 'package:mishkat_almasabih/core/widgets/state_message.dart';
import '../../../../domain/entities/ramadan_task_entity.dart';

enum DayRecordsMode { card, table }

class DayRecordsView extends StatelessWidget {
  final int day;
  final int todayDay;
  final List<RamadanTaskEntity> allTasks;
  final DayRecordsMode mode;
  final ValueChanged<DayRecordsMode> onModeChanged;

  const DayRecordsView({
    super.key,
    required this.day,
    required this.todayDay,
    required this.allTasks,
    required this.mode,
    required this.onModeChanged,
  });

  List<RamadanTaskEntity> get _dailyTasks =>
      allTasks.where((t) => t.type == TaskType.daily).toList();

  List<RamadanTaskEntity> _todayOnlyForDay(int d) =>
      allTasks
          .where((t) => t.type == TaskType.todayOnly && t.createdForDay == d)
          .toList();

  List<RamadanTaskEntity> get _tasksForDay => [
    ..._dailyTasks,
    ..._todayOnlyForDay(day),
  ];

  bool _isCompleted(RamadanTaskEntity task) {
    return task.completedDays.contains(day);
  }

  int get _completedCount => _tasksForDay.where((t) => _isCompleted(t)).length;

  bool get _isFuture => day > todayDay;

  @override
  Widget build(BuildContext context) {
    final tasks = _tasksForDay;
    final total = tasks.length;

    return Container(
      decoration: AppSurfaces.card(
        AppPaletteOverride.of(context),
        radius: AppRadius.lg.r,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(total),

          Divider(height: 1, color: ColorsManager.border),

          if (_isFuture)
            _buildFutureState()
          else if (tasks.isEmpty)
            _buildEmptyState()
          else
            mode == DayRecordsMode.card
                ? _buildCardList(tasks)
                : _buildTable(tasks),
        ],
      ),
    );
  }

  Widget _buildHeader(int total) {
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        AppSpacing.s4.w,
        AppSpacing.s3.h,
        AppSpacing.s3.w,
        AppSpacing.s3.h,
      ),
      child: Row(
        children: [
          Container(
            width: 40.r,
            height: 40.r,
            decoration: BoxDecoration(
              color: ColorsManager.primaryPurple,
              borderRadius: BorderRadius.circular(AppRadius.md.r),
            ),
            alignment: Alignment.center,
            child: Text(
              _toArabicNumerals(day),
              style: TextStyles.titleMedium.copyWith(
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
                  'اليوم ${_toArabicNumerals(day)} من رمضان',
                  style: TextStyles.titleSmall.copyWith(
                    fontWeight: FontWeight.w700,
                    color: ColorsManager.primaryText,
                  ),
                ),
                Text(
                  _isFuture
                      ? 'لم يأتِ بعد'
                      : day == todayDay
                      ? '${_toArabicNumerals(_completedCount)} من ${_toArabicNumerals(total)} · اليوم الحالي'
                      : '${_toArabicNumerals(_completedCount)} من ${_toArabicNumerals(total)} مهمة مكتملة',
                  style: TextStyles.caption,
                ),
              ],
            ),
          ),

          _MiniModeToggle(mode: mode, onChanged: onModeChanged),
        ],
      ),
    );
  }

  Widget _buildCardList(List<RamadanTaskEntity> tasks) {
    return Padding(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.s3.w,
        vertical: AppSpacing.s2.h,
      ),
      child: Column(
        children:
            tasks.map((task) {
              final done = _isCompleted(task);
              return Padding(
                padding: EdgeInsetsDirectional.only(bottom: AppSpacing.s2.h),
                child: AnimatedContainer(
                  duration: AppMotion.fast,
                  padding: EdgeInsetsDirectional.all(AppSpacing.s3.w),
                  decoration: BoxDecoration(
                    color:
                        done
                            ? ColorsManager.successSoft
                            : ColorsManager.cardBackground,
                    borderRadius: BorderRadius.circular(AppRadius.md.r),
                    border: Border.all(
                      color: done ? Colors.transparent : ColorsManager.border,
                    ),
                  ),
                  child: Row(
                    children: [
                      AnimatedSwitcher(
                        duration: AppMotion.fast,
                        child: Icon(
                          done
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          key: ValueKey(done),
                          color:
                              done ? ColorsManager.success : ColorsManager.gray,
                          size: AppSizes.icon.r,
                        ),
                      ),
                      SizedBox(width: AppSpacing.s3.w),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              task.title,
                              style: TextStyles.titleSmall.copyWith(
                                color:
                                    done
                                        ? ColorsManager.secondaryText
                                        : ColorsManager.primaryText,
                                decoration:
                                    done ? TextDecoration.lineThrough : null,
                                decorationColor: ColorsManager.secondaryText,
                              ),
                            ),
                            if (task.description.isNotEmpty)
                              Text(
                                task.description,
                                style: TextStyles.caption,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),
                      SizedBox(width: AppSpacing.s2.w),

                      task.type == TaskType.daily
                          ? AppBadge.tag('يومية')
                          : AppBadge(
                            label: 'مرة واحدة',
                            background: ColorsManager.lightGray,
                            foreground: ColorsManager.secondaryText,
                          ),
                    ],
                  ),
                ),
              );
            }).toList(),
      ),
    );
  }

  Widget _buildTable(List<RamadanTaskEntity> tasks) {
    return Padding(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.s3.w,
        vertical: AppSpacing.s2.h,
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.md.r),
          border: Border.all(color: ColorsManager.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            Container(
              color: ColorsManager.lightGray,
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.s3.w,
                vertical: AppSpacing.s2.h,
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 28.w,
                    child: Text(
                      '#',
                      style: TextStyles.caption.copyWith(
                        fontWeight: FontWeight.w600,
                        color: ColorsManager.secondaryText,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      'المهمة',
                      style: TextStyles.caption.copyWith(
                        fontWeight: FontWeight.w600,
                        color: ColorsManager.secondaryText,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 64.w,
                    child: Text(
                      'النوع',
                      style: TextStyles.caption.copyWith(
                        fontWeight: FontWeight.w600,
                        color: ColorsManager.secondaryText,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  SizedBox(
                    width: 44.w,
                    child: Text(
                      'الحالة',
                      style: TextStyles.caption.copyWith(
                        fontWeight: FontWeight.w600,
                        color: ColorsManager.secondaryText,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),

            ...tasks.asMap().entries.map((entry) {
              final idx = entry.key;
              final task = entry.value;
              final done = _isCompleted(task);
              final isEven = idx % 2 == 0;
              return Container(
                color: isEven ? Colors.transparent : ColorsManager.offWhite,
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.s3.w,
                  vertical: AppSpacing.s2.h,
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 28.w,
                      child: Text(
                        _toArabicNumerals(idx + 1),
                        style: TextStyles.caption,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        task.title,
                        style: TextStyles.bodyMedium.copyWith(
                          color:
                              done
                                  ? ColorsManager.secondaryText
                                  : ColorsManager.primaryText,
                          decoration: done ? TextDecoration.lineThrough : null,
                          decorationColor: ColorsManager.secondaryText,
                          fontSize: 13.sp,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(
                      width: 64.w,
                      child: Text(
                        task.type == TaskType.daily ? 'يومية' : 'مرة واحدة',
                        style: TextStyles.caption.copyWith(
                          color:
                              task.type == TaskType.daily
                                  ? ColorsManager.purpleText
                                  : ColorsManager.secondaryText,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    SizedBox(
                      width: 44.w,
                      child: Icon(
                        done
                            ? Icons.check_circle_rounded
                            : Icons.cancel_outlined,
                        color:
                            done ? ColorsManager.success : ColorsManager.gray,
                        size: 20.r,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildFutureState() {
    return const Center(
      child: StateMessage(
        icon: Icons.schedule_rounded,
        title: 'هذا اليوم لم يأتِ بعد',
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: StateMessage(
        icon: Icons.inbox_rounded,
        title: 'لا توجد مهام لهذا اليوم',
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

class _MiniModeToggle extends StatelessWidget {
  final DayRecordsMode mode;
  final ValueChanged<DayRecordsMode> onChanged;

  const _MiniModeToggle({required this.mode, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppSurfaces.sunken(
        AppPaletteOverride.of(context),
        radius: AppRadius.md.r,
      ),
      padding: EdgeInsets.all(AppSpacing.s1.r),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _MiniChip(
            icon: Icons.view_agenda_rounded,
            isSelected: mode == DayRecordsMode.card,
            onTap: () => onChanged(DayRecordsMode.card),
          ),
          _MiniChip(
            icon: Icons.table_rows_rounded,
            isSelected: mode == DayRecordsMode.table,
            onTap: () => onChanged(DayRecordsMode.table),
          ),
        ],
      ),
    );
  }
}

class _MiniChip extends StatelessWidget {
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _MiniChip({
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Semantics(
      button: true,
      selected: isSelected,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppMotion.fast,
          curve: AppMotion.curve,
          padding: EdgeInsets.all(AppSpacing.s2.r),
          decoration: BoxDecoration(
            color: isSelected ? palette.cardBackground : Colors.transparent,
            // Nested radius: the 14 track minus its 4 padding.
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(
              color: isSelected ? palette.border : Colors.transparent,
            ),
          ),
          child: Icon(
            icon,
            size: 18.r,
            color: isSelected ? palette.primaryText : palette.secondaryText,
          ),
        ),
      ),
    );
  }
}
