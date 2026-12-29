import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import '../../../domain/entities/ramadan_task_entity.dart';
import '../../logic/ramadan_tasks_cubit.dart';

void showDeleteConfirmDialog(BuildContext context, RamadanTaskEntity task) {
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
                        context.read<RamadanTasksCubit>().deleteById(task.id);
                      },
                      child: const Text('حذف'),
                    ),
                  ),
                  SizedBox(width: 8.w),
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
