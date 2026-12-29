import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';

/// A short paragraph in a card, led by a 36 icon tile.
class BuildInfoSection extends StatelessWidget {
  const BuildInfoSection({super.key, required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Container(
      padding: EdgeInsets.all(AppSpacing.s4.r),
      decoration: AppSurfaces.card(palette, radius: AppRadius.lg.r),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36.r,
            height: 36.r,
            decoration: BoxDecoration(
              color: palette.primarySoft,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(icon, size: 20.r, color: palette.purpleText),
          ),
          SizedBox(width: AppSpacing.s3.w),
          Expanded(
            child: Text(
              text,
              style: TextStyles.explanationBody.copyWith(
                color: palette.secondaryText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
