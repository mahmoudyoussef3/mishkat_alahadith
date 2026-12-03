import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import '../../../../domain/entities/ramadan_task_entity.dart';
import '../../../logic/ramadan_tasks_cubit.dart';

class CustomTaskDialog extends StatefulWidget {
  const CustomTaskDialog({super.key});

  @override
  State<CustomTaskDialog> createState() => _CustomTaskDialogState();
}

class _CustomTaskDialogState extends State<CustomTaskDialog> {
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  TaskType _type = TaskType.daily;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<RamadanTasksCubit>().addNewTask(
      title: _titleCtrl.text,
      description: _descCtrl.text,
      type: _type,
    );
    Navigator.pop(context);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Dialog(
        insetPadding: EdgeInsets.symmetric(horizontal: AppSpacing.s6.w),
        child: Padding(
          padding: EdgeInsetsDirectional.all(AppSpacing.s6.w),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('إضافة عبادة مخصصة', style: TextStyles.sectionTitle),
                SizedBox(height: AppSpacing.s5.h),

                TextFormField(
                  controller: _titleCtrl,
                  textDirection: TextDirection.rtl,
                  style: TextStyles.bodyLarge,
                  validator:
                      (v) =>
                          (v == null || v.trim().isEmpty)
                              ? 'أدخل اسم العبادة'
                              : null,
                  decoration: const InputDecoration(
                    hintText: 'مثال: الدعاء بعد السحور',
                    labelText: 'اسم العبادة',
                  ),
                ),
                SizedBox(height: AppSpacing.s3.h),

                TextFormField(
                  controller: _descCtrl,
                  textDirection: TextDirection.rtl,
                  style: TextStyles.bodyLarge,
                  maxLines: 2,
                  minLines: 1,
                  decoration: const InputDecoration(
                    hintText: 'وصف إضافي (اختياري)',
                    labelText: 'الوصف',
                  ),
                ),
                SizedBox(height: AppSpacing.s4.h),

                Text('نوع العبادة', style: TextStyles.titleSmall),
                SizedBox(height: AppSpacing.s2.h),
                Row(
                  children: [
                    Expanded(
                      child: _TypeChip(
                        label: 'يومية',
                        subtitle: 'تتكرر كل يوم',
                        icon: Icons.replay_rounded,
                        selected: _type == TaskType.daily,
                        onTap: () => setState(() => _type = TaskType.daily),
                      ),
                    ),
                    SizedBox(width: AppSpacing.s3.w),
                    Expanded(
                      child: _TypeChip(
                        label: 'اليوم فقط',
                        subtitle: 'لهذا اليوم فقط',
                        icon: Icons.today_rounded,
                        selected: _type == TaskType.todayOnly,
                        onTap: () => setState(() => _type = TaskType.todayOnly),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.s6.h),

                FilledButton(onPressed: _submit, child: const Text('إضافة')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TypeChip extends StatelessWidget {
  final String label;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _TypeChip({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Semantics(
      selected: selected,
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppMotion.fast,
          curve: AppMotion.curve,
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.s2.w,
            vertical: AppSpacing.s3.h,
          ),
          decoration: BoxDecoration(
            color: selected ? palette.primarySoft : palette.cardBackground,
            borderRadius: BorderRadius.circular(AppRadius.md.r),
            border: Border.all(
              color: selected ? palette.primaryPurple : palette.border,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: selected ? palette.purpleText : palette.secondaryText,
                size: AppSizes.icon.r,
              ),
              SizedBox(height: AppSpacing.s1.h),
              Text(
                label,
                style: TextStyles.titleSmall.copyWith(
                  color: selected ? palette.purpleText : palette.primaryText,
                ),
              ),
              Text(
                subtitle,
                style: TextStyles.caption.copyWith(color: palette.gray),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
