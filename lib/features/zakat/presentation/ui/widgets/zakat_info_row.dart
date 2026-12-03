import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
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
    final weight = emphasized ? FontWeight.w700 : FontWeight.w500;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.s2.h),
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
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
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
    // A warning keeps the neutral ground and says so with its icon; colour
    // stays for meaning, and gold is the Quran's.
    final background = warning ? palette.lightGray : palette.primarySoft;
    final foreground = warning ? palette.primaryText : palette.purpleText;
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(top: AppSpacing.s3.h),
      padding: EdgeInsets.all(AppSpacing.s3.r),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.md.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            warning ? Icons.warning_amber_rounded : Icons.info_outline_rounded,
            size: 18.r,
            color: warning ? palette.warning : foreground,
          ),
          SizedBox(width: AppSpacing.s2.w),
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
