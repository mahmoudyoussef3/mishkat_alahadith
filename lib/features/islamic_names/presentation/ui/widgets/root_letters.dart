import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';

/// A root's letters, each in its own rounded square: «ح · م · د».
class RootLetters extends StatelessWidget {
  const RootLetters({super.key, required this.letters});

  final List<String> letters;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Semantics(
      label: 'الجذر: ${letters.join(' ')}',
      excludeSemantics: true,
      child: Wrap(
        spacing: AppSpacing.s2.w,
        runSpacing: AppSpacing.s2.h,
        children: [
          for (final letter in letters)
            Container(
              width: 44.r,
              height: 44.r,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: palette.primarySoft,
                borderRadius: BorderRadius.circular(AppRadius.md.r),
              ),
              child: Text(
                letter,
                style: TextStyles.readingMedium.copyWith(
                  fontSize: 22.sp,
                  height: 1.2,
                  fontWeight: FontWeight.w700,
                  color: palette.darkPurpleText,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
