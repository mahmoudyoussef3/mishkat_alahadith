import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/hero_surface.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';

/// The amount due, large, on the header surface, with a status badge.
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

  /// Kept for callers; the banner is drawn on the solid header surface.
  final UmmahTint tint;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final badge = this.badge;
    return Semantics(
      liveRegion: true,
      label: '$caption: $amount${badge == null ? '' : '، $badge'}',
      excludeSemantics: true,
      child: SizedBox(
        width: double.infinity,
        child: HeroSurface(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      caption,
                      style: TextStyles.bodyMedium.copyWith(
                        color: palette.onHeaderMuted,
                      ),
                    ),
                  ),
                  if (badge != null)
                    UmmahChip(
                      label: badge,
                      icon:
                          badgeIsPositive
                              ? Icons.check_circle_outline_rounded
                              : Icons.info_outline_rounded,
                      background:
                          badgeIsPositive
                              ? palette.successSoft
                              : palette.primarySoft,
                      foreground:
                          badgeIsPositive
                              ? palette.success
                              : palette.purpleText,
                    ),
                ],
              ),
              SizedBox(height: AppSpacing.s2.h),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  amount,
                  style: TextStyles.headlineLarge.copyWith(
                    color: palette.onHeader,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
