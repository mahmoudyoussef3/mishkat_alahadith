import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/colors.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';

/// The amount due, large, on a gradient panel, with a status badge.
class ZakatDueBanner extends StatelessWidget {
  const ZakatDueBanner({
    super.key,
    required this.amount,
    required this.caption,
    this.badge,
    this.badgeIsPositive = true,
    this.tint = UmmahTint.gold,
  });

  /// Already formatted, e.g. «٢٦٬٦٠٥٫٧٥ ج.م».
  final String amount;
  final String caption;
  final String? badge;
  final bool badgeIsPositive;
  final UmmahTint tint;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final (start, end) = tint.colors(palette);
    final badge = this.badge;
    return Semantics(
      liveRegion: true,
      label: '$caption: $amount${badge == null ? '' : '، $badge'}',
      excludeSemantics: true,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(18.r),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22.r),
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [start, end],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    caption,
                    style: TextStyles.bodyMedium.copyWith(
                      color: ColorsManager.white.withValues(alpha: 0.8),
                    ),
                  ),
                ),
                if (badge != null)
                  UmmahChip(
                    label: badge,
                    icon:
                        badgeIsPositive
                            ? Icons.check_circle_rounded
                            : Icons.info_rounded,
                    background:
                        badgeIsPositive
                            ? palette.successSoft
                            : palette.goldSoft,
                    foreground:
                        badgeIsPositive ? palette.success : palette.goldInk,
                  ),
              ],
            ),
            SizedBox(height: 8.h),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                amount,
                style: TextStyles.headlineLarge.copyWith(
                  color: ColorsManager.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
