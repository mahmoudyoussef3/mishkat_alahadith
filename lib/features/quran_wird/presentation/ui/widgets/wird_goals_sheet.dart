import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/filter_pill.dart';

import '../../../domain/entities/wird_goals.dart';

/// Bottom sheet for choosing the daily goals. Pops with the chosen
/// [WirdGoals], or null when dismissed.
Future<WirdGoals?> showWirdGoalsSheet(
  BuildContext context, {
  required WirdGoals current,
}) => showModalBottomSheet<WirdGoals>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  backgroundColor: ColorsManager.cardBackground,
  builder: (_) => _WirdGoalsSheet(current: current),
);

class _WirdGoalsSheet extends StatefulWidget {
  const _WirdGoalsSheet({required this.current});

  final WirdGoals current;

  @override
  State<_WirdGoalsSheet> createState() => _WirdGoalsSheetState();
}

class _WirdGoalsSheetState extends State<_WirdGoalsSheet> {
  late WirdGoals _goals = widget.current;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 16.h),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('أهدافي اليومية', style: TextStyles.sectionTitle),
                SizedBox(height: 4.h),
                Text(
                  'اختر قدراً يمكنك المداومة عليه؛ أحب العمل إلى الله أدومه وإن قلّ.',
                  style: TextStyles.caption,
                ),
                SizedBox(height: 20.h),
                _GoalPicker(
                  title: 'الاستماع',
                  icon: Icons.headphones_rounded,
                  unit: 'دقيقة',
                  value: _goals.listeningMinutes,
                  presets: WirdGoals.listeningPresets,
                  min: WirdGoals.minListeningMinutes,
                  max: WirdGoals.maxListeningMinutes,
                  step: 5,
                  onChanged:
                      (v) => setState(
                        () => _goals = _goals.copyWith(listeningMinutes: v),
                      ),
                ),
                SizedBox(height: 20.h),
                _GoalPicker(
                  title: 'القراءة',
                  icon: Icons.menu_book_rounded,
                  unit: 'صفحة',
                  value: _goals.readingPages,
                  presets: WirdGoals.readingPresets,
                  min: WirdGoals.minReadingPages,
                  max: WirdGoals.maxReadingPages,
                  step: 1,
                  hint: 'الجزء الواحد ٢٠ صفحة تقريباً',
                  onChanged:
                      (v) => setState(
                        () => _goals = _goals.copyWith(readingPages: v),
                      ),
                ),
                SizedBox(height: 24.h),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: ColorsManager.primaryPurple,
                    foregroundColor: ColorsManager.white,
                    minimumSize: Size.fromHeight(48.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                  ),
                  onPressed: () => Navigator.of(context).pop(_goals),
                  child: Text(
                    'حفظ الأهداف',
                    style: TextStyles.buttonText.copyWith(
                      color: ColorsManager.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GoalPicker extends StatelessWidget {
  const _GoalPicker({
    required this.title,
    required this.icon,
    required this.unit,
    required this.value,
    required this.presets,
    required this.min,
    required this.max,
    required this.step,
    required this.onChanged,
    this.hint,
  });

  final String title;
  final IconData icon;
  final String unit;
  final int value;
  final List<int> presets;
  final int min;
  final int max;
  final int step;
  final String? hint;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(icon, size: 20.r, color: ColorsManager.purpleText),
            SizedBox(width: 8.w),
            Expanded(child: Text(title, style: TextStyles.titleSmall)),
            _StepButton(
              icon: Icons.remove_rounded,
              tooltip: 'إنقاص',
              onPressed:
                  value > min ? () => onChanged((value - step).clamp(min, max)) : null,
            ),
            SizedBox(
              width: 92.w,
              child: Text(
                '${toArabicDigits('$value')} $unit',
                textAlign: TextAlign.center,
                style: TextStyles.titleSmall.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            _StepButton(
              icon: Icons.add_rounded,
              tooltip: 'زيادة',
              onPressed:
                  value < max ? () => onChanged((value + step).clamp(min, max)) : null,
            ),
          ],
        ),
        SizedBox(height: 10.h),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: [
            for (final preset in presets)
              FilterPill(
                label: toArabicDigits('$preset'),
                selected: preset == value,
                onTap: () => onChanged(preset),
              ),
          ],
        ),
        if (hint != null) ...[
          SizedBox(height: 6.h),
          Text(hint!, style: TextStyles.caption),
        ],
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton.filledTonal(
    tooltip: tooltip,
    onPressed: onPressed,
    icon: Icon(icon),
    visualDensity: VisualDensity.compact,
  );
}
