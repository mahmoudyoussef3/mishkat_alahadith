import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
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
        spacing: 10.w,
        runSpacing: 8.h,
        children: [
          for (final letter in letters)
            Container(
              width: 46.r,
              height: 46.r,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: palette.primarySoft,
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: Text(
                letter,
                style: TextStyles.readingMedium.copyWith(
                  fontSize: 22.sp,
                  height: 1.2,
                  fontWeight: FontWeight.w700,
                  color: palette.purpleText,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
