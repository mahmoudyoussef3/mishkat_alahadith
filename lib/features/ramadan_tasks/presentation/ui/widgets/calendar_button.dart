import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';

class CalendarButton extends StatelessWidget {
  final VoidCallback onTap;
  final String hijriDateString;

  const CalendarButton({
    super.key,
    required this.onTap,
    required this.hijriDateString,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final labelStyle = TextStyles.titleLarge.copyWith(
      color: palette.purpleText,
    );
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44.w,
        height: 44.w,
        decoration: BoxDecoration(
          color: palette.primarySoft,
          borderRadius: BorderRadius.circular(AppRadius.md.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            hijriDateString == 'قبل رمضان'
                ? Text('اليوم المتمم لشهر شعبان', style: labelStyle)
                : Text('اليوم $hijriDateString', style: labelStyle),
            Icon(
              Icons.calendar_month_rounded,
              color: palette.purpleText,
              size: AppSizes.icon.r,
            ),
          ],
        ),
      ),
    );
  }
}
