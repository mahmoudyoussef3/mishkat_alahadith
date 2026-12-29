import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import '../../../domain/entities/ramadan_task_entity.dart';
import '../../logic/ramadan_tasks_cubit.dart';

void showAddTaskSheet(BuildContext parentContext) {
  final cubit = parentContext.read<RamadanTasksCubit>();
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  showModalBottomSheet(
    context: parentContext,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) {
      return Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: EdgeInsetsDirectional.only(
            start: AppSpacing.s4.w,
            end: AppSpacing.s4.w,
            bottom:
                MediaQuery.of(sheetContext).viewInsets.bottom + AppSpacing.s5.h,
          ),
          child: _AddTaskSheetBody(
            titleController: titleController,
            descriptionController: descriptionController,
            onAdd: (title, description, type) {
              if (title.trim().isNotEmpty) {
                cubit.addNewTask(
                  title: title,
                  description: description,
                  type: type,
                );
                Navigator.pop(sheetContext);
              }
            },
          ),
        ),
      );
    },
  );
}

class _AddTaskSheetBody extends StatefulWidget {
  final TextEditingController titleController;
  final TextEditingController descriptionController;
  final void Function(String title, String description, TaskType type) onAdd;

  const _AddTaskSheetBody({
    required this.titleController,
    required this.descriptionController,
    required this.onAdd,
  });

  @override
  State<_AddTaskSheetBody> createState() => _AddTaskSheetBodyState();
}

class _AddTaskSheetBodyState extends State<_AddTaskSheetBody> {
  TaskType _selectedType = TaskType.daily;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('إضافة عبادة', style: TextStyles.sectionTitle),
          SizedBox(height: AppSpacing.s4.h),

          TextField(
            controller: widget.titleController,
            textDirection: TextDirection.rtl,
            style: TextStyles.bodyLarge,
            decoration: const InputDecoration(
              hintText: 'مثال: قراءة جزء من القرآن',
            ),
          ),
          SizedBox(height: AppSpacing.s3.h),

          TextField(
            controller: widget.descriptionController,
            textDirection: TextDirection.rtl,
            style: TextStyles.bodyLarge,
            maxLines: 3,
            minLines: 1,
            decoration: const InputDecoration(hintText: 'وصف المهمة (اختياري)'),
          ),
          SizedBox(height: AppSpacing.s4.h),

          Text('نوع المهمة', style: TextStyles.titleSmall),
          SizedBox(height: AppSpacing.s2.h),
          Row(
            children: [
              Expanded(
                child: _TypePill(
                  label: 'يومياً',
                  subtitle: 'تتكرر كل يوم طوال الشهر',
                  icon: Icons.replay_rounded,
                  isSelected: _selectedType == TaskType.daily,
                  onTap: () => setState(() => _selectedType = TaskType.daily),
                ),
              ),
              SizedBox(width: AppSpacing.s3.w),
              Expanded(
                child: _TypePill(
                  label: 'اليوم فقط',
                  subtitle: 'لهذا اليوم فقط',
                  icon: Icons.today_rounded,
                  isSelected: _selectedType == TaskType.todayOnly,
                  onTap:
                      () => setState(() => _selectedType = TaskType.todayOnly),
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.s6.h),

          FilledButton(
            onPressed:
                () => widget.onAdd(
                  widget.titleController.text,
                  widget.descriptionController.text,
                  _selectedType,
                ),
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
  }
}

class _TypePill extends StatelessWidget {
  final String label;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _TypePill({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Semantics(
      selected: isSelected,
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppMotion.fast,
          curve: AppMotion.curve,
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.s3.w,
            vertical: AppSpacing.s3.h,
          ),
          decoration: BoxDecoration(
            color: isSelected ? palette.primarySoft : palette.cardBackground,
            borderRadius: BorderRadius.circular(AppRadius.md.r),
            border: Border.all(
              color: isSelected ? palette.primaryPurple : palette.border,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: isSelected ? palette.purpleText : palette.secondaryText,
                size: AppSizes.icon.r,
              ),
              SizedBox(height: AppSpacing.s1.h),
              Text(
                label,
                style: TextStyles.titleSmall.copyWith(
                  color: isSelected ? palette.purpleText : palette.primaryText,
                ),
              ),
              SizedBox(height: AppSpacing.s1.h),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: TextStyles.caption.copyWith(color: palette.gray),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
