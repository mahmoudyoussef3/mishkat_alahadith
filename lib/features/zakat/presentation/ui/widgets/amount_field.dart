import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';

/// A labelled amount box with a numeric keyboard. Only digits (Western or
/// Arabic-Indic) and decimal points can be typed; the rest of the check is
/// the cubit's. The [controller] is owned by the caller's `State`.
class AmountField extends StatelessWidget {
  const AmountField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.unit,
    this.errorText,
    this.textInputAction = TextInputAction.next,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;

  /// Written after the amount, e.g. «ج.م» or «غرام».
  final String? unit;
  final String? errorText;
  final TextInputAction textInputAction;

  static final _allowed = FilteringTextInputFormatter.allow(
    RegExp(r'[0-9٠-٩.٫]'),
  );

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md.r),
          borderSide: BorderSide(color: color, width: width),
        );
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textInputAction: textInputAction,
        inputFormatters: [_allowed, LengthLimitingTextInputFormatter(18)],
        style: TextStyles.bodyLarge.copyWith(
          color: palette.primaryText,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
        decoration: InputDecoration(
          labelText: label,
          helperText: hint,
          suffixText: unit,
          errorText: errorText,
          hintText: '٠',
          filled: true,
          fillColor: palette.cardBackground,
          labelStyle: TextStyles.bodyMedium.copyWith(
            color: palette.secondaryText,
          ),
          helperStyle: TextStyles.caption.copyWith(color: palette.gray),
          suffixStyle: TextStyles.caption.copyWith(
            color: palette.secondaryText,
          ),
          border: border(palette.border),
          enabledBorder: border(palette.border),
          focusedBorder: border(palette.focus, 2),
          errorBorder: border(palette.error),
          focusedErrorBorder: border(palette.error, 2),
        ),
      ),
    );
  }
}
