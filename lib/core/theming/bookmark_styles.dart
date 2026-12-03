import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'colors.dart';
import 'font_weight_helper.dart';

/// Text styles of the bookmark screens. Weights stop at 700; no italics.
class BookmarkTextStyles {
  BookmarkTextStyles._();

  static TextStyle tabLabel({required bool isActive}) => TextStyle(
    color: isActive ? ColorsManager.white : ColorsManager.secondaryText,
    fontWeight: FontWeightHelper.semiBold,
    fontSize: 14.sp,
  );

  static TextStyle get searchHint =>
      TextStyle(color: ColorsManager.gray, fontSize: 14.sp);

  static TextStyle get emptyStateText => TextStyle(
    color: ColorsManager.secondaryText,
    fontSize: 14.sp,
    fontWeight: FontWeightHelper.medium,
  );

  static TextStyle get headerLabel => TextStyle(
    fontSize: 14.sp,
    fontWeight: FontWeightHelper.semiBold,
    color: ColorsManager.primaryText,
  );

  static TextStyle get deleteAction => TextStyle(
    fontSize: 14.sp,
    fontWeight: FontWeightHelper.semiBold,
    color: ColorsManager.error,
  );

  static TextStyle get notesText =>
      TextStyle(fontSize: 13.sp, color: ColorsManager.secondaryText);

  static TextStyle pillLabel(Color textColor, {double? size}) => TextStyle(
    color: textColor,
    fontWeight: FontWeightHelper.semiBold,
    fontSize: (size ?? 13.sp),
  );

  static TextStyle collectionChipText({required bool isSelected}) => TextStyle(
    color: isSelected ? ColorsManager.white : ColorsManager.secondaryText,
    fontWeight: FontWeightHelper.semiBold,
    fontSize: 13.sp,
  );

  static TextStyle get sectionDescription =>
      TextStyle(color: ColorsManager.secondaryText, fontSize: 14, height: 1.6);

  static TextStyle get createNewLabel =>
      const TextStyle(fontSize: 14, fontWeight: FontWeightHelper.semiBold);

  static TextStyle get dialogTitle => TextStyle(
    fontWeight: FontWeightHelper.semiBold,
    fontSize: 17,
    height: 1.5,
    color: ColorsManager.primaryText,
  );

  static TextStyle get inputLabel => TextStyle(
    color: ColorsManager.secondaryText,
    fontWeight: FontWeightHelper.medium,
  );

  /// Takes the button's own foreground, so it reads on a disabled fill too.
  static TextStyle get primaryButtonLabel =>
      const TextStyle(fontSize: 16, fontWeight: FontWeightHelper.semiBold);
}
