import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';

class GridProgressCell extends StatelessWidget {
  final int completed;
  final int total;

  const GridProgressCell({
    super.key,
    required this.completed,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final percent = total > 0 ? (completed / total).clamp(0.0, 1.0) : 0.0;

    return Center(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: percent),
        duration: AppMotion.base,
        curve: AppMotion.curve,
        builder: (_, value, __) {
          final color =
              value >= 1.0
                  ? ColorsManager.success
                  : value >= 0.5
                  ? ColorsManager.purpleText
                  : ColorsManager.secondaryText;
          return SizedBox(
            width: 38.r,
            height: 38.r,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: value,
                    strokeWidth: 3.5,
                    strokeCap: StrokeCap.round,
                    backgroundColor: ColorsManager.lightGray,
                    color: color,
                  ),
                ),
                Text(
                  '${(value * 100).toInt()}%',
                  // Below the 12pt floor on purpose: it fits inside the ring.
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
    );
  }
}
