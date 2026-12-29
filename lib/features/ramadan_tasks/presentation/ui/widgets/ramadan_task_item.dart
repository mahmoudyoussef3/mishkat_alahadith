import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_badge.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import '../../../domain/entities/ramadan_task_entity.dart';

class RamadanTaskItem extends StatelessWidget {
  final RamadanTaskEntity task;
  final int todayDay;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final bool readOnly;

  const RamadanTaskItem({
    super.key,
    required this.task,
    required this.todayDay,
    required this.onToggle,
    required this.onDelete,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final isDaily = task.type == TaskType.daily;
    final relevantDay = isDaily ? todayDay : task.createdForDay;
    final isCompleted = task.completedDays.contains(relevantDay);
    final radius = BorderRadius.circular(AppRadius.lg.r);

    return RepaintBoundary(
      child: Container(
        decoration: AppSurfaces.card(palette, radius: AppRadius.lg.r),
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            onTap: readOnly ? null : onToggle,
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                AppSpacing.s4.w,
                AppSpacing.s3.h,
                AppSpacing.s1.w,
                AppSpacing.s3.h,
              ),
              child: Row(
                children: [
                  _AnimatedCheckbox(isCompleted: isCompleted),
                  SizedBox(width: AppSpacing.s3.w),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedDefaultTextStyle(
                          duration: AppMotion.fast,
                          style: TextStyles.titleMedium.copyWith(
                            decoration:
                                isCompleted ? TextDecoration.lineThrough : null,
                            color:
                                isCompleted
                                    ? palette.secondaryText
                                    : palette.primaryText,
                            decorationColor: palette.secondaryText,
                          ),
                          child: Text(
                            task.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (task.description.isNotEmpty) ...[
                          SizedBox(height: AppSpacing.s1.h),
                          Text(
                            task.description,
                            style: TextStyles.bodySmall.copyWith(
                              color: palette.secondaryText,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        SizedBox(height: AppSpacing.s2.h),
                        Row(
                          children: [
                            _TypeBadge(task: task),
                            if (!readOnly) ...[
                              SizedBox(width: AppSpacing.s2.w),
                              _StatusIndicator(isCompleted: isCompleted),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),

                  if (!readOnly)
                    AppIconButton(
                      tooltip: 'حذف',
                      icon: Icons.delete_outline_rounded,
                      variant: AppIconButtonVariant.ghost,
                      onPressed: onDelete,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedCheckbox extends StatelessWidget {
  final bool isCompleted;

  const _AnimatedCheckbox({required this.isCompleted});

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return AnimatedContainer(
      duration: AppMotion.fast,
      curve: AppMotion.curve,
      width: 28.r,
      height: 28.r,
      decoration: BoxDecoration(
        color: isCompleted ? palette.success : Colors.transparent,
        shape: BoxShape.circle,
        border: Border.all(
          color: isCompleted ? palette.success : palette.mediumGray,
          width: 2,
        ),
      ),
      child: AnimatedSwitcher(
        duration: AppMotion.fast,
        child:
            isCompleted
                ? Icon(
                  Icons.check_rounded,
                  key: const ValueKey('check'),
                  size: 16.r,
                  color: ColorsManager.white,
                )
                : const SizedBox.shrink(key: ValueKey('empty')),
      ),
    );
  }
}

class _TypeBadge extends StatelessWidget {
  final RamadanTaskEntity task;

  const _TypeBadge({required this.task});

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final isDaily = task.type == TaskType.daily;
    final label = isDaily ? 'يومياً' : 'اليوم ${task.createdForDay} فقط';
    return isDaily
        ? AppBadge.tag(label)
        : AppBadge(
          label: label,
          background: palette.lightGray,
          foreground: palette.secondaryText,
        );
  }
}

class _StatusIndicator extends StatelessWidget {
  final bool isCompleted;

  const _StatusIndicator({required this.isCompleted});

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6.r,
          height: 6.r,
          decoration: BoxDecoration(
            color: isCompleted ? palette.success : palette.mediumGray,
            shape: BoxShape.circle,
          ),
        ),
        SizedBox(width: AppSpacing.s1.w),
        Text(
          isCompleted ? 'مكتملة' : 'غير مكتملة',
          style: TextStyles.caption.copyWith(
            color: isCompleted ? palette.success : palette.secondaryText,
          ),
        ),
      ],
    );
  }
}
