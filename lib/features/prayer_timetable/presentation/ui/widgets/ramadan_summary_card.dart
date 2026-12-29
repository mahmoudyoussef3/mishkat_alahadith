import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_plurals.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_time_format.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/hero_surface.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/logic/ramadan_timetable/ramadan_timetable_cubit.dart';

/// The Ramadan shown: its Hijri year, first and last day, length, and how
/// today stands to it.
class RamadanSummaryCard extends StatelessWidget {
  const RamadanSummaryCard({super.key, required this.state});

  final RamadanTimetableLoaded state;

  static const ArabicNoun _day = ArabicNoun(
    singular: 'يوم',
    dual: 'يومان',
    plural: 'أيام',
    accusative: 'يوماً',
  );

  /// Genitive dual, after "بعد".
  static const ArabicNoun _dayAfter = ArabicNoun(
    singular: 'يوم',
    dual: 'يومين',
    plural: 'أيام',
    accusative: 'يوماً',
  );

  String? get _status {
    final today = state.todayInRamadan;
    if (today != null) {
      return 'اليوم ${toArabicDigits('${today.day}')} من رمضان';
    }
    final until = state.daysUntilStart;
    if (until == 1) return 'يبدأ غداً بإذن الله';
    if (until > 1) return 'يبدأ بعد ${arabicCount(until, _dayAfter)}';
    if (state.hasEnded) return 'انقضى رمضان هذه السنة';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final timetable = state.timetable;
    final muted = palette.onHeaderMuted;
    final status = _status;

    return HeroSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.nightlight_outlined,
                color: palette.onHeaderMuted,
                size: AppSizes.icon.r,
              ),
              SizedBox(width: AppSpacing.s2.w),
              Expanded(
                child: Text(
                  'رمضان ${toArabicDigits('${timetable.hijriYear}')} هـ',
                  style: TextStyles.arabicTitle.copyWith(
                    color: palette.onHeader,
                  ),
                ),
              ),
            ],
          ),
          if (status != null) ...[
            SizedBox(height: AppSpacing.s1.h),
            Text(
              status,
              style: TextStyles.titleSmall.copyWith(
                color: palette.onHeader,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          SizedBox(height: AppSpacing.s4.h),
          Divider(height: 1, color: palette.onHeader.withValues(alpha: 0.24)),
          SizedBox(height: AppSpacing.s3.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Stat(
                label: 'البداية',
                value:
                    '${arabicWeekday(timetable.start)}\n'
                    '${formatArabicGregorianDate(timetable.start)}',
                muted: muted,
              ),
              _Stat(
                label: 'النهاية',
                value:
                    '${arabicWeekday(timetable.end)}\n'
                    '${formatArabicGregorianDate(timetable.end)}',
                muted: muted,
              ),
              _Stat(
                label: 'عدد الأيام',
                value: arabicCount(timetable.dayCount, _day),
                muted: muted,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.muted});

  final String label;
  final String value;
  final Color muted;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyles.caption.copyWith(color: muted)),
          SizedBox(height: 2.h),
          Text(
            value,
            style: TextStyles.bodySmall.copyWith(
              color: palette.onHeader,
              fontWeight: FontWeight.w600,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
