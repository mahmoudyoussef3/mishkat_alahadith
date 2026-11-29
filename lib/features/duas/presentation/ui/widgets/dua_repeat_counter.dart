import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_plurals.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';

/// Counts the times a dua is said towards [repeat], with a tick of the
/// device at each tap and a stronger one when done.
///
/// The count is the reader's passing tally, kept only while the dua is on
/// screen; give it a key per dua so it starts again on another.
class DuaRepeatCounter extends StatefulWidget {
  const DuaRepeatCounter({super.key, required this.repeat});

  final int repeat;

  @override
  State<DuaRepeatCounter> createState() => _DuaRepeatCounterState();
}

class _DuaRepeatCounterState extends State<DuaRepeatCounter> {
  int _count = 0;

  bool get _done => _count >= widget.repeat;

  void _tap() {
    if (_done) return;
    setState(() => _count++);
    if (_done) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.selectionClick();
    }
  }

  void _reset() => setState(() => _count = 0);

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final repeat = widget.repeat;
    final done = _done;
    final accent = done ? palette.success : palette.primaryPurple;
    return Semantics(
      button: !done,
      label:
          done
              ? 'أتممت الدعاء ${arabicCount(repeat, ArabicNoun.time)}'
              : 'عدّاد التكرار، ${toArabicDigits('$_count')} من '
                  '${toArabicDigits('$repeat')}',
      excludeSemantics: true,
      child: Material(
        color: done ? palette.successSoft : palette.cardBackground,
        borderRadius: BorderRadius.circular(20.r),
        child: InkWell(
          onTap: done ? null : _tap,
          borderRadius: BorderRadius.circular(20.r),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(color: done ? palette.success : palette.border),
            ),
            child: Row(
              children: [
                SizedBox.square(
                  dimension: 56.r,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox.square(
                        dimension: 56.r,
                        child: CircularProgressIndicator(
                          value: _count / repeat,
                          strokeWidth: 4.r,
                          color: accent,
                          backgroundColor: palette.border,
                        ),
                      ),
                      done
                          ? Icon(Icons.check_rounded, color: accent, size: 26.r)
                          : Text(
                            toArabicDigits('$_count'),
                            style: TextStyles.titleMedium.copyWith(
                              color: accent,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                    ],
                  ),
                ),
                SizedBox(width: 14.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        done ? 'أتممت الدعاء، تقبّل الله' : 'اضغط للعدّ',
                        style: TextStyles.titleSmall.copyWith(
                          color: palette.primaryText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        repeat == 1
                            ? 'يُقال مرة واحدة'
                            : 'يُقال ${arabicCount(repeat, ArabicNoun.time)}',
                        style: TextStyles.caption.copyWith(
                          color: palette.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
                if (_count > 0)
                  AppIconButton(
                    tooltip: 'إعادة العدّ',
                    icon: Icons.restart_alt_rounded,
                    variant: AppIconButtonVariant.ghost,
                    size: 38.r,
                    onPressed: _reset,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
