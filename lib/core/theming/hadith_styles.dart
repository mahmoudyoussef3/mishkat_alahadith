import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'colors.dart';
import 'styles.dart';
import 'mishkat_tokens.dart';

class HadithTextStyles {
  HadithTextStyles._();

  static TextStyle get headerCategoryTitle => TextStyle(
    fontSize: 15.sp,
    fontWeight: FontWeight.w700,
    color: ColorsManager.primaryText,
    fontFamily: AppFonts.ui,
  );

  static TextStyle gradeLabel(Color gradeColor) => TextStyle(
    color: gradeColor,
    fontWeight: FontWeight.w700,
    fontSize: 16.sp,
    fontFamily: AppFonts.ui,
  );

  static TextStyle get hadithArabic => TextStyles.readingMedium;

  static TextStyle pillLabel(Color textColor, {double? fontSize}) => TextStyle(
    color: textColor,
    fontWeight: FontWeight.w600,
    fontSize: (fontSize ?? 12.sp),
    fontFamily: AppFonts.ui,
  );

  static TextStyle get emptyTitle => TextStyle(
    fontSize: 20.sp,
    fontWeight: FontWeight.w700,
    color: ColorsManager.primaryText,
    fontFamily: AppFonts.ui,
  );

  static TextStyle get emptySubtitle => TextStyle(
    fontSize: 16.sp,
    color: ColorsManager.secondaryText,
    fontFamily: AppFonts.ui,
  );
}
