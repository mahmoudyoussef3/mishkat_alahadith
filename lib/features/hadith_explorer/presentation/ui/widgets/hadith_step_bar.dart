import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';

import '../../logic/hadith_detail/hadith_detail_cubit.dart';
import '../hadith_share_text.dart';

/// The number shown between buttons to the previous and next hadith.
class HadithStepBar extends StatelessWidget {
  const HadithStepBar({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return BlocSelector<
      HadithDetailCubit,
      HadithDetailState,
      (String, int?, int?)
    >(
      selector: (state) => (state.number, state.previous, state.next),
      builder: (context, step) {
        final (number, previous, next) = step;
        final cubit = context.read<HadithDetailCubit>();
        return Row(
          children: [
            _StepButton(
              label: 'السابق',
              icon: Icons.arrow_back_rounded,
              iconFirst: true,
              onPressed: previous == null ? null : cubit.showPrevious,
            ),
            Expanded(
              child: Text(
                number.isEmpty ? '' : 'الحديث ${arabicHadithNumber(number)}',
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyles.titleSmall.copyWith(
                  color: palette.primaryText,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            _StepButton(
              label: 'التالي',
              icon: Icons.arrow_forward_rounded,
              iconFirst: false,
              onPressed: next == null ? null : cubit.showNext,
            ),
          ],
        );
      },
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.label,
    required this.icon,
    required this.iconFirst,
    required this.onPressed,
  });

  final String label;
  final IconData icon;

  /// Whether the icon leads (on the reading side) or trails the label.
  final bool iconFirst;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final enabled = onPressed != null;
    final color = enabled ? palette.purpleText : palette.disabledText;
    final iconWidget = Icon(icon, size: 18.r, color: color);
    final text = Text(
      label,
      style: TextStyles.chipLabel.copyWith(color: color),
    );
    return Semantics(
      button: true,
      enabled: enabled,
      label: label == 'السابق' ? 'الحديث السابق' : 'الحديث التالي',
      excludeSemantics: true,
      child: Material(
        color: enabled ? palette.primarySoft : palette.lightGray,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (iconFirst) ...[iconWidget, SizedBox(width: 6.w)],
                text,
                if (!iconFirst) ...[SizedBox(width: 6.w), iconWidget],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
