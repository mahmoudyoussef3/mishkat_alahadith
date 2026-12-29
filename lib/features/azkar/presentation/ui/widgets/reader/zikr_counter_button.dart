import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';

/// The round counter: a large tap target on the card surface, ringed with a
/// thin primary arc of the repetitions done, the count in tabular figures
/// over "من N"; a check once the zikr is complete.
class ZikrCounterButton extends StatelessWidget {
  const ZikrCounterButton({
    super.key,
    required this.said,
    required this.count,
    required this.onPressed,
    this.diameter,
  });

  final int said;
  final int count;

  /// Null once the zikr is complete.
  final VoidCallback? onPressed;

  /// 208 by default; never below 200 so it stays an easy target while the
  /// reader counts without looking.
  final double? diameter;

  static const _tabular = [FontFeature.tabularFigures()];

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final done = said >= count;
    final remaining = count - said;
    final dimension = diameter ?? 208.r;
    final ink = done ? palette.success : palette.primaryText;

    return Semantics(
      button: true,
      enabled: !done,
      label: done ? 'تمّ' : 'عدّ، بقي ${toArabicDigits('$remaining')}',
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: dimension,
        child: Material(
          color: palette.cardBackground,
          shape: CircleBorder(side: BorderSide(color: palette.border)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Padding(
                  padding: EdgeInsets.all(AppSpacing.s2.r),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: count == 0 ? 0 : said / count),
                    duration: AppMotion.fast,
                    curve: AppMotion.curve,
                    builder:
                        (context, value, _) => CircularProgressIndicator(
                          value: value,
                          strokeWidth: 4,
                          strokeCap: StrokeCap.round,
                          color: done ? palette.success : palette.primaryPurple,
                          backgroundColor: palette.lightGray,
                        ),
                  ),
                ),
                Center(
                  child: AnimatedSwitcher(
                    duration: AppMotion.fast,
                    child:
                        done
                            ? Icon(
                              Icons.check_rounded,
                              key: const ValueKey('done'),
                              size: dimension * 0.28,
                              color: ink,
                            )
                            : Column(
                              key: const ValueKey('count'),
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    toArabicDigits('$said'),
                                    style: TextStyle(
                                      fontSize: 48.sp,
                                      height: 1.15,
                                      fontWeight: FontWeight.w600,
                                      color: ink,
                                      fontFeatures: _tabular,
                                    ),
                                  ),
                                ),
                                Text(
                                  'من ${toArabicDigits('$count')}',
                                  style: TextStyles.bodyMedium.copyWith(
                                    color: palette.gray,
                                    fontFeatures: _tabular,
                                  ),
                                ),
                              ],
                            ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
