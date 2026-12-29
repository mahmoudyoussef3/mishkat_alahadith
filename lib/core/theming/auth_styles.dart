import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'colors.dart';
import 'styles.dart';

/// Text styles of the sign-in and sign-up screens, built on [TextStyles].
class AuthTextStyles {
  AuthTextStyles._();

  /// The screen title ("مرحباً بك مرة أخرى").
  static TextStyle get headerTitle => TextStyles.screenTitle;

  /// The short line under the title.
  static TextStyle get headerSubtitle => TextStyles.bodyLarge.copyWith(
    fontSize: 15.sp,
    color: ColorsManager.secondaryText,
  );

  /// Label of an outlined sign-in option.
  static TextStyle get cardLabel =>
      TextStyles.titleMedium.copyWith(color: ColorsManager.primaryText);

  static TextStyle get termsGray =>
      TextStyles.caption.copyWith(color: ColorsManager.gray);

  static TextStyle get termsLink => TextStyles.caption.copyWith(
    color: ColorsManager.purpleText,
    fontWeight: FontWeight.w600,
  );

  /// The question before a text action ("ليس لديك حساب؟").
  static TextStyle get prompt14 =>
      TextStyles.bodyMedium.copyWith(color: ColorsManager.secondaryText);

  static TextStyle actionLink14(Color color) =>
      TextStyles.actionLabel.copyWith(color: color);

  static TextStyle get inputHint =>
      TextStyles.bodyMedium.copyWith(color: ColorsManager.gray);

  static TextStyle get primaryButtonText =>
      TextStyles.buttonText.copyWith(fontSize: 15.sp);

  static TextStyle validationText({required bool validated}) =>
      TextStyles.caption.copyWith(
        fontSize: 13.sp,
        color: validated ? ColorsManager.gray : ColorsManager.primaryText,
      );
}
