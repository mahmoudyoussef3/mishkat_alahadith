import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_badge.dart';
import '../../../domain/entities/ramadan_task_entity.dart';
import '../../logic/ramadan_tasks_cubit.dart';

void showEditTaskSheet(BuildContext parentContext, RamadanTaskEntity task) {
  final cubit = parentContext.read<RamadanTasksCubit>();
  final titleController = TextEditingController(text: task.title);
  final descriptionController = TextEditingController(text: task.description);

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
          child: _EditTaskSheetBody(
            titleController: titleController,
            descriptionController: descriptionController,
            taskType: task.type,
            onSave: (title, description) {
              if (title.trim().isNotEmpty) {
                cubit.editTask(
                  id: task.id,
                  title: title,
                  description: description,
                );
                Navigator.pop(sheetContext);
              }
            },
            onDelete: () {
              Navigator.pop(sheetContext);
              _showDeleteConfirm(parentContext, cubit, task);
            },
          ),
        ),
      );
    },
  );
}

void _showDeleteConfirm(
  BuildContext context,
  RamadanTasksCubit cubit,
  RamadanTaskEntity task,
) {
  showDialog(
    context: context,
    builder:
        (dialogCtx) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('حذف المهمة'),
            content: Text('هل أنت متأكد من حذف "${task.title}"؟'),
            actions: [
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: ColorsManager.error,
                      ),
                      onPressed: () {
                        Navigator.pop(dialogCtx);
                        cubit.deleteById(task.id);
                      },
                      child: const Text('حذف'),
                    ),
                  ),
                  SizedBox(width: AppSpacing.s2.w),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(dialogCtx),
                      child: const Text('إلغاء'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
  );
}

class _EditTaskSheetBody extends StatelessWidget {
  final TextEditingController titleController;
  final TextEditingController descriptionController;
  final TaskType taskType;
  final void Function(String title, String description) onSave;
  final VoidCallback onDelete;

  const _EditTaskSheetBody({
    required this.titleController,
    required this.descriptionController,
    required this.taskType,
    required this.onSave,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('تعديل المهمة', style: TextStyles.sectionTitle),
              ),
              taskType == TaskType.daily
                  ? AppBadge.tag('يومية')
                  : AppBadge(
                    label: 'اليوم فقط',
                    background: palette.lightGray,
                    foreground: palette.secondaryText,
                  ),
            ],
          ),
          SizedBox(height: AppSpacing.s4.h),

          TextField(
            controller: titleController,
            textDirection: TextDirection.rtl,
            style: TextStyles.bodyLarge,
            decoration: const InputDecoration(labelText: 'اسم المهمة'),
          ),
          SizedBox(height: AppSpacing.s3.h),

          TextField(
            controller: descriptionController,
            textDirection: TextDirection.rtl,
            style: TextStyles.bodyLarge,
            maxLines: 3,
            minLines: 1,
            decoration: const InputDecoration(labelText: 'الوصف (اختياري)'),
          ),
          SizedBox(height: AppSpacing.s6.h),

          Row(
            children: [
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: palette.error),
                onPressed: onDelete,
                icon: Icon(Icons.delete_outline_rounded, size: 20.r),
                label: const Text('حذف'),
              ),
              SizedBox(width: AppSpacing.s3.w),
              Expanded(
                child: FilledButton.icon(
                  onPressed:
                      () => onSave(
                        titleController.text,
                        descriptionController.text,
                      ),
                  icon: Icon(Icons.check_rounded, size: 20.r),
                  label: const Text('حفظ التعديلات'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
