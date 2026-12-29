import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'colors.dart';
import 'mishkat_tokens.dart';

/// Shapes of the sign-in and sign-up screens. Flat: no glows or shadows.
class AuthDecorations {
  AuthDecorations._();

  /// Shape of a full-width sign-in option.
  static ShapeDecoration socialCardShape() => ShapeDecoration(
    color: ColorsManager.cardBackground,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.md.r),
      side: BorderSide(color: ColorsManager.border),
    ),
  );

  static BoxDecoration suffixIconChip(Color accent) => BoxDecoration(
    color: ColorsManager.lightGray,
    borderRadius: BorderRadius.circular(AppRadius.sm.r),
  );
}
