import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_time_format.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';

import '../../../domain/entities/wird_insights.dart';

/// The last seven days as small circles: a check for a day that kept the
/// wird, a primary marker for a day that finished it, a partial ring for one begun.
/// Drawn on the card surface.
class WirdWeekStrip extends StatelessWidget {
  const WirdWeekStrip({super.key, required this.week});

  /// Oldest first, ending with today.
  final List<WirdDayProgress> week;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < week.length; i++)
          Expanded(child: _Day(progress: week[i], isToday: i == week.length - 1)),
      ],
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({required this.progress, required this.isToday});

  final WirdDayProgress progress;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final status = progress.status;
    final size = 28.r;

    final Widget marker = switch (status) {
      WirdDayStatus.complete => _filled(
        size,
        palette.primaryPurple,
        Icon(Icons.check_rounded, size: 18.r, color: ColorsManager.white),
      ),
      WirdDayStatus.kept => _filled(
        size,
        palette.success,
        Icon(Icons.check_rounded, size: 18.r, color: ColorsManager.white),
      ),
      WirdDayStatus.started => _ring(
        size,
        palette.primaryPurple,
        Container(
          width: 8.r,
          height: 8.r,
          decoration: BoxDecoration(
            color: palette.primaryPurple,
            shape: BoxShape.circle,
          ),
        ),
      ),
      WirdDayStatus.none => _ring(
        size,
        isToday ? palette.gray : palette.border,
        null,
      ),
    };

    return Semantics(
      label:
          '${isToday ? 'اليوم' : 'يوم سابق'}: ${switch (status) {
            WirdDayStatus.complete => 'أتممت الوردين',
            WirdDayStatus.kept => 'حققت أحد الهدفين',
            WirdDayStatus.started => 'بدأت',
            WirdDayStatus.none => 'لم تبدأ',
          }}',
      excludeSemantics: true,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 4.h),
        decoration: BoxDecoration(
          color: isToday ? palette.lightGray : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.md.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            marker,
            SizedBox(height: 4.h),
            Text(
              arabicWeekdayInitial(progress.date),
              style: TextStyles.caption.copyWith(
                color: isToday ? palette.primaryText : palette.gray,
                fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filled(double size, Color color, Widget icon) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    child: Center(child: icon),
  );

  Widget _ring(double size, Color color, Widget? inner) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: color, width: 1.6),
    ),
    child: inner == null ? null : Center(child: inner),
  );
}
