import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';

/// Single-choice filter pill, 36 tall; the selected one is filled with the
/// action indigo.
class FilterPill extends StatelessWidget {
  const FilterPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground =
        selected ? ColorsManager.white : ColorsManager.secondaryText;

    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color:
            selected
                ? ColorsManager.primaryPurple
                : ColorsManager.cardBackground,
        shape: StadiumBorder(
          side: BorderSide(
            color:
                selected ? ColorsManager.primaryPurple : ColorsManager.border,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: BoxConstraints(minHeight: 36.h),
            alignment: Alignment.center,
            padding: EdgeInsets.symmetric(horizontal: 14.w),
            child: Text(
              label,
              style: TextStyles.chipLabel.copyWith(
                fontSize: 14.sp,
                color: foreground,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
