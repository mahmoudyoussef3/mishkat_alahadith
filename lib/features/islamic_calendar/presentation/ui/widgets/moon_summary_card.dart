import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_time_format.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/hero_surface.dart';

import '../../../domain/entities/moon.dart';
import '../calendar_labels.dart';
import 'calendar_card_states.dart';
import 'moon_disc.dart';

/// The moon on the header surface: the drawn disc, its phase in Arabic, how
/// much is lit, its age, the crescent's visibility and the next new moon.
class MoonSummaryCard extends StatelessWidget {
  const MoonSummaryCard({
    super.key,
    required this.moon,
    required this.title,
    this.onTap,
    this.showDetails = false,
  });

  final MoonSnapshot moon;

  /// "القمر الآن", or the day picked.
  final String title;
  final VoidCallback? onTap;

  /// Also shows the Hijri day, the month's note and the disclaimer.
  final bool showDetails;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final phase = arabicMoonPhase(moon.phase) ?? moon.phaseName;
    final muted = palette.onHeaderMuted;
    final crescent = arabicCrescentVisibility(moon.crescentVisibility);
    final nextNewMoon = moon.nextNewMoonAt;
    final monthNote = moon.monthNote;

    return Semantics(
      button: onTap != null,
      container: true,
      child: HeroSurface(
        onTap: onTap,
        padding: EdgeInsets.all(AppSpacing.s4.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyles.bodyMedium.copyWith(
                          fontSize: 13.sp,
                          color: muted,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        phase,
                        textDirection:
                            arabicMoonPhase(moon.phase) == null
                                ? TextDirection.ltr
                                : null,
                        style: TextStyles.sectionTitle.copyWith(
                          color: palette.onHeader,
                        ),
                      ),
                      SizedBox(height: AppSpacing.s3.h),
                      Wrap(
                        spacing: AppSpacing.s2.w,
                        runSpacing: AppSpacing.s2.h,
                        children: [
                          _MoonStat(
                            icon: Icons.brightness_6_outlined,
                            label:
                                'الإضاءة ${formatPercent(moon.illuminationPct)}',
                          ),
                          _MoonStat(
                            icon: Icons.hourglass_empty_rounded,
                            label:
                                'العمر ${formatArabicDecimal(moon.ageDays)} يوم',
                          ),
                          if (moon.isSacredMonth)
                            _MoonStat(
                              icon: Icons.star_outline_rounded,
                              label: 'شهر حرام',
                              highlighted: true,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(width: AppSpacing.s3.w),
                MoonDisc(
                  illuminatedFraction: moon.illuminatedFraction,
                  waxing: moon.isWaxing,
                  size: 104.r,
                  semanticLabel:
                      '$phase، مضاء ${formatPercent(moon.illuminationPct)}',
                ),
              ],
            ),
            if (showDetails) ...[
              SizedBox(height: AppSpacing.s3.h),
              Text(
                '${formatHijriArabic(moon.hijri)} · '
                '${formatGregorianArabic(moon.gregorian, withWeekday: false)}',
                style: TextStyles.titleSmall.copyWith(color: palette.onHeader),
              ),
            ],
            if (crescent != null || moon.crescentNote.isNotEmpty) ...[
              SizedBox(height: AppSpacing.s3.h),
              const _Hairline(),
              SizedBox(height: AppSpacing.s3.h),
              if (crescent != null)
                Row(
                  children: [
                    Icon(
                      Icons.visibility_outlined,
                      size: 16.r,
                      color: palette.onHeader,
                    ),
                    SizedBox(width: AppSpacing.s2.w),
                    Expanded(
                      child: Text(
                        crescent,
                        style: TextStyles.titleSmall.copyWith(
                          color: palette.onHeader,
                        ),
                      ),
                    ),
                  ],
                ),
              if (moon.crescentNote.isNotEmpty) ...[
                SizedBox(height: AppSpacing.s1.h),
                CalendarLatinText(
                  moon.crescentNote,
                  maxLines: showDetails ? null : 2,
                  style: TextStyles.caption.copyWith(height: 1.5, color: muted),
                ),
              ],
            ],
            if (nextNewMoon != null) ...[
              SizedBox(height: AppSpacing.s3.h),
              Row(
                children: [
                  Icon(Icons.brightness_3_outlined, size: 16.r, color: muted),
                  SizedBox(width: AppSpacing.s2.w),
                  Expanded(
                    child: Text(
                      'المحاق القادم: '
                      '${formatGregorianArabic(nextNewMoon.toLocal())} — '
                      '${formatArabicClock(nextNewMoon.toLocal())}',
                      style: TextStyles.caption.copyWith(
                        fontWeight: FontWeight.w600,
                        color: palette.onHeader,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (showDetails && monthNote != null) ...[
              SizedBox(height: AppSpacing.s2.h),
              CalendarLatinText(
                monthNote,
                style: TextStyles.caption.copyWith(height: 1.5, color: muted),
              ),
            ],
            if (showDetails && moon.disclaimer.isNotEmpty) ...[
              SizedBox(height: AppSpacing.s2.h),
              Text(
                'حساب فلكي فقط، وقد تختلف الرؤية الشرعية بيوم '
                'بحسب الأفق والأحوال الجوية.',
                style: TextStyles.caption.copyWith(height: 1.5, color: muted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MoonStat extends StatelessWidget {
  const _MoonStat({
    required this.icon,
    required this.label,
    this.highlighted = false,
  });

  final IconData icon;
  final String label;

  /// Inverted (header ink on a light pill), for the sacred months.
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final foreground = highlighted ? palette.heroBackground : palette.onHeader;
    return Container(
      constraints: BoxConstraints(minHeight: AppSizes.badge.r),
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      decoration: ShapeDecoration(
        color:
            highlighted
                ? palette.onHeader
                : palette.onHeader.withValues(alpha: 0.12),
        shape: const StadiumBorder(),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14.r, color: foreground),
          SizedBox(width: AppSpacing.s1.w),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyles.chipLabel.copyWith(color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}

class _Hairline extends StatelessWidget {
  const _Hairline();

  @override
  Widget build(BuildContext context) => Container(
    height: 1,
    color: AppPaletteOverride.of(context).onHeaderMuted.withValues(alpha: 0.24),
  );
}
