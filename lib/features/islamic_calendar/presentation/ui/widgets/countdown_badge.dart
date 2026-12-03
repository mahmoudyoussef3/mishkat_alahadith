import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';

import '../calendar_labels.dart';

/// The days left until an event in a primary-soft tile; an event icon
/// when they are unknown.
class CountdownBadge extends StatelessWidget {
  const CountdownBadge({super.key, required this.daysRemaining, this.size});

  final int? daysRemaining;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final side = size ?? 64.r;
    final days = daysRemaining;
    final parts = days == null ? null : countdownParts(days);

    return Container(
      width: side,
      height: side,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: palette.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.md.r),
      ),
      child:
          parts == null
              ? Icon(
                Icons.event_outlined,
                size: side * 0.4,
                color: palette.purpleText,
              )
              : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    parts.value,
                    style: TextStyles.sectionTitle.copyWith(
                      fontSize: parts.unit.isEmpty ? 15.sp : 22.sp,
                      height: 1.1,
                      color: palette.purpleText,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  if (parts.unit.isNotEmpty)
                    Text(
                      parts.unit,
                      style: TextStyles.caption.copyWith(
                        fontWeight: FontWeight.w600,
                        color: palette.purpleText,
                      ),
                    ),
                ],
              ),
    );
  }
}
