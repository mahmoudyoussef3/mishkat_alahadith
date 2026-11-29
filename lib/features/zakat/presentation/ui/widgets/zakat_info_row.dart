import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';

/// A label and its value on one line of a result.
class ZakatInfoRow extends StatelessWidget {
  const ZakatInfoRow({
    super.key,
    required this.label,
    required this.value,
    this.emphasized = false,
  });

  final String label;
  final String value;

  /// For totals.
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final weight = emphasized ? FontWeight.w800 : FontWeight.w500;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyles.bodyMedium.copyWith(
                color: emphasized ? palette.primaryText : palette.secondaryText,
                fontWeight: weight,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Text(
            value,
            style: TextStyles.bodyMedium.copyWith(
              color: palette.primaryText,
              fontWeight: emphasized ? FontWeight.w800 : FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// A note under a result: English text from the API (left to right) such
/// as its note or a warning, or an Arabic one of the app's.
class ZakatApiNote extends StatelessWidget {
  const ZakatApiNote({
    super.key,
    required this.text,
    this.warning = false,
    this.fromApi = true,
  });

  final String text;
  final bool warning;

  /// Whether [text] is the API's English, written left to right.
  final bool fromApi;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final background = warning ? palette.goldSoft : palette.primarySoft;
    final foreground = warning ? palette.goldInk : palette.purpleText;
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(top: 10.h),
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            warning ? Icons.warning_amber_rounded : Icons.info_outline_rounded,
            size: 18.r,
            color: foreground,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              text,
              textDirection: fromApi ? TextDirection.ltr : null,
              style: TextStyles.bodySmall.copyWith(
                color: foreground,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
