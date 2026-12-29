import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/utils/app_name.dart';
import 'package:mishkat_almasabih/features/about_us/presentation/ui/widgets/social_icons_row.dart';

/// The page footer: the app mark, what it is, where to follow it and the
/// copyright line.
class BuildMishkatInfSection extends StatelessWidget {
  const BuildMishkatInfSection({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.gutter.w,
          AppSpacing.s2.h,
          AppSpacing.gutter.w,
          AppSpacing.s8.h,
        ),
        child: Column(
          children: [
            Divider(height: 1, color: palette.border),
            SizedBox(height: AppSpacing.s6.h),
            Image.asset(
              'assets/images/app_logo.png',
              width: 56.r,
              height: 56.r,
              fit: BoxFit.contain,
              excludeFromSemantics: true,
            ),
            SizedBox(height: AppSpacing.s3.h),
            Text(
              'منصة رقمية متكاملة لدراسة الأحاديث النبوية الشريفة مع تحليل ذكي وفوائد عملية',
              style: TextStyles.bodyMedium.copyWith(
                color: palette.secondaryText,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: AppSpacing.s4.h),
            const SocialIconsRow(),
            SizedBox(height: AppSpacing.s4.h),
            Text(
              "© جميع الحقوق محفوظة لتطبيق $mishkatAppName 2026",
              style: TextStyles.caption,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
