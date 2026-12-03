import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import '../../../../../domain/entities/ramadan_task_entity.dart';
import '../../../../logic/ramadan_tasks_cubit.dart';
import '../../edit_task_sheet.dart';

class GridHeaderCell extends StatelessWidget {
  final String title;
  final IconData icon;
  final TaskType taskType;
  final RamadanTaskEntity task;

  const GridHeaderCell({
    super.key,
    required this.title,
    required this.icon,
    required this.taskType,
    required this.task,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: title,
      preferBelow: true,
      waitDuration: const Duration(milliseconds: 400),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => showEditTaskSheet(context, task),
          onLongPress: () => _showContextMenu(context),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 18.r, color: ColorsManager.secondaryText),
                SizedBox(height: 2.h),
                Text(
                  _shortLabel(title),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  // Two lines must fit the header row, so this stays under
                  // the 12pt caption floor.
                  style: TextStyles.caption.copyWith(
                    fontSize: 11.sp,
                    height: 1.3,
                    color: ColorsManager.primaryText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showContextMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder:
          (sheetCtx) => Directionality(
            textDirection: TextDirection.rtl,
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                start: AppSpacing.s4.w,
                end: AppSpacing.s4.w,
                bottom: AppSpacing.s4.h,
              ),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      title,
                      style: TextStyles.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: AppSpacing.s3.h),
                    ListTile(
                      leading: Icon(
                        Icons.edit_rounded,
                        color: ColorsManager.purpleText,
                        size: AppSizes.icon.r,
                      ),
                      title: const Text('تعديل المهمة'),
                      onTap: () {
                        Navigator.pop(sheetCtx);
                        showEditTaskSheet(context, task);
                      },
                    ),
                    ListTile(
                      leading: Icon(
                        Icons.delete_outline_rounded,
                        color: ColorsManager.error,
                        size: AppSizes.icon.r,
                      ),
                      title: Text(
                        'حذف المهمة',
                        style: TextStyle(color: ColorsManager.error),
                      ),
                      onTap: () {
                        Navigator.pop(sheetCtx);
                        _confirmDelete(context);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (dialogCtx) => Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              title: const Text('حذف المهمة'),
              content: Text('هل أنت متأكد من حذف "$title"؟'),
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

  String _shortLabel(String title) {
    if (title.length <= 10) return title;
    final words = title.split(' ');
    if (words.length <= 2) {
      return title.length <= 14 ? title : '${title.substring(0, 10)}…';
    }
    final twoWords = words.take(2).join(' ');
    return twoWords.length <= 14 ? twoWords : '${twoWords.substring(0, 10)}…';
  }
}
