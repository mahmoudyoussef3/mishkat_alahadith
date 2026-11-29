import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';

import '../hadith_share_text.dart';

/// A hadith's number in a rounded square, as `UmmahNumberBadge` draws
/// numbers, widening for long and decimal ones (`٢٧٨٧٫٢`), which that
/// badge cannot show.
class HadithNumberBadge extends StatelessWidget {
  const HadithNumberBadge({super.key, required this.number, this.size});

  /// As the service writes it (`7`, `2787.2`).
  final String number;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final side = size ?? 44.r;
    final label = arabicHadithNumber(number);
    return Semantics(
      label: 'الحديث رقم $label',
      excludeSemantics: true,
      child: Container(
        constraints: BoxConstraints(minWidth: side),
        height: side,
        padding: EdgeInsets.symmetric(horizontal: 6.w),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: palette.primarySoft,
          borderRadius: BorderRadius.circular(side * 0.32),
        ),
        child: Text(
          label,
          maxLines: 1,
          style: TextStyles.titleSmall.copyWith(
            color: palette.purpleText,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
