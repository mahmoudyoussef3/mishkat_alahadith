import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';

/// Compact on/off switch, 44 by 26: indigo track with a white thumb when
/// on, a sunken track with a hairline when off.
///
/// Pass a null [onChanged] to show it disabled, e.g. while saving.
class AppSwitch extends StatelessWidget {
  const AppSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final enabled = onChanged != null;
    final width = 44.r;
    final height = 26.r;
    final thumb = 20.r;

    return Semantics(
      toggled: value,
      enabled: enabled,
      label: semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? () => onChanged!(!value) : null,
        child: Opacity(
          opacity: enabled ? 1 : 0.5,
          child: AnimatedContainer(
            duration: AppMotion.fast,
            curve: AppMotion.curve,
            width: width,
            height: height,
            // Less the 1px hairline on either side.
            padding: EdgeInsets.all((height - thumb) / 2 - 1),
            decoration: BoxDecoration(
              color: value ? palette.primaryPurple : palette.lightGray,
              borderRadius: BorderRadius.circular(height / 2),
              border: Border.all(
                color: value ? palette.primaryPurple : palette.mediumGray,
              ),
            ),
            child: AnimatedAlign(
              duration: AppMotion.fast,
              curve: AppMotion.curve,
              alignment:
                  value
                      ? AlignmentDirectional.centerStart
                      : AlignmentDirectional.centerEnd,
              child: Container(
                width: thumb,
                height: thumb,
                decoration: BoxDecoration(
                  color: value ? ColorsManager.white : palette.cardBackground,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: palette.shadow,
                      blurRadius: 2,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
