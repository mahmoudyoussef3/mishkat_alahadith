import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_time_format.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';

import '../../../domain/entities/moon.dart';
import '../calendar_labels.dart';
import 'calendar_card_states.dart';
import 'moon_disc.dart';

/// The moon on a night-blue card: the drawn disc, its phase in Arabic, how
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
    final (start, end) = UmmahTint.night.colors(palette);
    final phase = arabicMoonPhase(moon.phase) ?? moon.phaseName;
    final muted = Colors.white.withValues(alpha: 0.74);
    final crescent = arabicCrescentVisibility(moon.crescentVisibility);
    final nextNewMoon = moon.nextNewMoonAt;
    final monthNote = moon.monthNote;

    return Semantics(
      button: onTap != null,
      container: true,
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22.r),
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [start, end],
            ),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(22.r),
            child: Padding(
              padding: EdgeInsets.all(18.r),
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
                              style: TextStyles.caption.copyWith(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w700,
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
                                fontSize: 22.sp,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 10.h),
                            Wrap(
                              spacing: 8.w,
                              runSpacing: 6.h,
                              children: [
                                _MoonStat(
                                  icon: Icons.brightness_6_rounded,
                                  label:
                                      'الإضاءة ${formatPercent(moon.illuminationPct)}',
                                ),
                                _MoonStat(
                                  icon: Icons.hourglass_bottom_rounded,
                                  label:
                                      'العمر ${formatArabicDecimal(moon.ageDays)} يوم',
                                ),
                                if (moon.isSacredMonth)
                                  _MoonStat(
                                    icon: Icons.star_rounded,
                                    label: 'شهر حرام',
                                    highlighted: true,
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 12.w),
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
                    SizedBox(height: 12.h),
                    Text(
                      '${formatHijriArabic(moon.hijri)} · '
                      '${formatGregorianArabic(moon.gregorian, withWeekday: false)}',
                      style: TextStyles.titleSmall.copyWith(
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                  if (crescent != null || moon.crescentNote.isNotEmpty) ...[
                    SizedBox(height: 14.h),
                    const _Hairline(),
                    SizedBox(height: 12.h),
                    if (crescent != null)
                      Row(
                        children: [
                          Icon(
                            Icons.visibility_rounded,
                            size: 16.r,
                            color: palette.goldBright,
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            crescent,
                            style: TextStyles.titleSmall.copyWith(
                              fontWeight: FontWeight.w700,
                              color: palette.goldBright,
                            ),
                          ),
                        ],
                      ),
                    if (moon.crescentNote.isNotEmpty) ...[
                      SizedBox(height: 4.h),
                      CalendarLatinText(
                        moon.crescentNote,
                        maxLines: showDetails ? null : 2,
                        style: TextStyles.caption.copyWith(
                          height: 1.5,
                          color: muted,
                        ),
                      ),
                    ],
                  ],
                  if (nextNewMoon != null) ...[
                    SizedBox(height: 12.h),
                    Row(
                      children: [
                        Icon(
                          Icons.brightness_3_rounded,
                          size: 16.r,
                          color: muted,
                        ),
                        SizedBox(width: 6.w),
                        Expanded(
                          child: Text(
                            'المحاق القادم: '
                            '${formatGregorianArabic(nextNewMoon.toLocal())} — '
                            '${formatArabicClock(nextNewMoon.toLocal())}',
                            style: TextStyles.caption.copyWith(
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (showDetails && monthNote != null) ...[
                    SizedBox(height: 10.h),
                    CalendarLatinText(
                      monthNote,
                      style: TextStyles.caption.copyWith(
                        height: 1.5,
                        color: muted,
                      ),
                    ),
                  ],
                  if (showDetails && moon.disclaimer.isNotEmpty) ...[
                    SizedBox(height: 10.h),
                    Text(
                      'حساب فلكي فقط، وقد تختلف الرؤية الشرعية بيوم '
                      'بحسب الأفق والأحوال الجوية.',
                      style: TextStyles.caption.copyWith(
                        fontSize: 11.sp,
                        height: 1.5,
                        color: muted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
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
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final foreground = highlighted ? palette.onGoldBright : Colors.white;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 4.h),
      decoration: BoxDecoration(
        color:
            highlighted
                ? palette.goldBright
                : Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13.r, color: foreground),
          SizedBox(width: 4.w),
          Text(
            label,
            style: TextStyles.labelSmall.copyWith(
              fontWeight: FontWeight.w700,
              color: foreground,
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
  Widget build(BuildContext context) =>
      Container(height: 1, color: Colors.white.withValues(alpha: 0.12));
}
