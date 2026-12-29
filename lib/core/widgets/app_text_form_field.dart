import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theming/app_palette_override.dart';
import '../theming/mishkat_tokens.dart';
import '../theming/styles.dart';

/// The app's text field: an optional label above a 52-tall field drawn by
/// the theme (hairline border, 14 radius, 2px focus ring), with the
/// validation message below it.
///
/// The border, fill and text overrides are kept for callers that need
/// them; leave them null to get the design system's field.
class AppTextFormField extends StatelessWidget {
  final EdgeInsetsGeometry? contentPadding;
  final InputBorder? focusedBorder;
  final InputBorder? enabledBorder;
  final TextStyle? inputTextStyle;
  final TextStyle? hintStyle;
  final String hintText;
  final String? helperText;

  /// Shown above the field. Without it, [hintText] is the only label.
  final String? label;
  final bool? isObscureText;
  final Widget? suffixIcon;
  final Color? backgroundColor;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Function(String?) validator;
  const AppTextFormField({
    super.key,
    this.contentPadding,
    this.focusedBorder,
    this.enabledBorder,
    this.inputTextStyle,
    this.hintStyle,
    required this.hintText,
    this.helperText,
    this.label,
    this.isObscureText,
    this.suffixIcon,
    this.backgroundColor,
    this.controller,
    this.keyboardType,
    this.textInputAction,
    required this.validator,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final label = this.label;

    final field = TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      decoration: InputDecoration(
        contentPadding:
            contentPadding ??
            EdgeInsets.symmetric(horizontal: AppSpacing.s4.w, vertical: 13.h),
        focusedBorder: focusedBorder,
        enabledBorder: enabledBorder,
        hintStyle: hintStyle,
        hintText: hintText,
        helperText: helperText,
        helperMaxLines: 2,
        suffixIcon: suffixIcon,
        fillColor: backgroundColor,
        errorMaxLines: 2,
      ),
      obscureText: isObscureText ?? false,
      style:
          inputTextStyle ??
          TextStyles.bodyLarge.copyWith(
            fontSize: 15.sp,
            color: palette.primaryText,
          ),
      validator: (value) {
        return validator(value);
      },
    );

    if (label == null) return field;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: TextStyles.labelLarge.copyWith(color: palette.primaryText),
        ),
        SizedBox(height: 6.h),
        field,
      ],
    );
  }
}
