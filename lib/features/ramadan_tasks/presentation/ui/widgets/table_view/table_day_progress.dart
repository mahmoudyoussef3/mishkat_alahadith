import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';

class TableDayProgress extends StatelessWidget {
  final int completed;
  final int total;

  const TableDayProgress({
    super.key,
    required this.completed,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final percent = total > 0 ? (completed / total).clamp(0.0, 1.0) : 0.0;

    return SizedBox(
      width: 52.w,
      height: 40.h,
      child: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: percent),
          duration: AppMotion.base,
          curve: AppMotion.curve,
          builder: (_, value, __) {
            final color =
                value >= 1.0
                    ? palette.success
                    : value >= 0.5
                    ? palette.purpleText
                    : palette.secondaryText;
            return SizedBox(
              width: 32.r,
              height: 32.r,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: value,
                      strokeWidth: 3.r,
                      strokeCap: StrokeCap.round,
                      backgroundColor: palette.lightGray,
                      color: color,
                    ),
                  ),
                  // Below the 12pt floor on purpose: the figure must fit
                  // inside the ring.
                  Text(
                    '${(value * 100).toInt()}',
                    style: TextStyles.caption.copyWith(
                      color: color,
                      fontWeight: FontWeight.w700,
                      fontSize: 10.sp,
                      height: 1,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
