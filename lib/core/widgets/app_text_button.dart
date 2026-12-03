import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theming/app_palette_override.dart';
import '../theming/mishkat_tokens.dart';

/// The primary button: indigo fill, 48 tall, radius 14, full width unless
/// [buttonWidth] is given.
class AppTextButton extends StatelessWidget {
  final double? borderRadius;
  final Color? backgroundColor;
  final double? horizontalPadding;
  final double? verticalPadding;
  final double? buttonWidth;
  final double? buttonHeight;
  final String buttonText;
  final TextStyle textStyle;
  final VoidCallback onPressed;
  const AppTextButton({
    super.key,
    this.borderRadius,
    this.backgroundColor,
    this.horizontalPadding,
    this.verticalPadding,
    this.buttonHeight,
    this.buttonWidth,
    required this.buttonText,
    required this.textStyle,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return SizedBox(
      width: buttonWidth?.w ?? double.infinity,
      height: buttonHeight ?? AppSizes.button.h,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: backgroundColor ?? palette.primaryPurple,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              (borderRadius ?? AppRadius.md).r,
            ),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding?.w ?? AppSpacing.s5.w,
            vertical: verticalPadding?.h ?? AppSpacing.s3.h,
          ),
        ),
        onPressed: onPressed,
        child: Text(buttonText, style: textStyle),
      ),
    );
  }
}
