import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_search_field.dart';

import '../../../domain/entities/date_conversion.dart';
import '../../logic/date_converter/date_converter_cubit.dart';
import '../calendar_labels.dart';
import 'calendar_card_states.dart';

/// A conversion's answer, large, with the day it was converted from and the
/// moon service's cross-check under it.
class ConversionResultCard extends StatelessWidget {
  const ConversionResultCard({
    super.key,
    required this.result,
    required this.direction,
  });

  final ConversionResult result;
  final ConversionDirection direction;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final calendar = result.calendar;
    final hijri = formatHijriArabic(calendar.hijri);
    final gregorian = formatGregorianArabic(calendar.gregorian);
    final toHijri = direction == ConversionDirection.gregorianToHijri;
    final answer = toHijri ? hijri : gregorian;
    final source = toHijri ? gregorian : hijri;
    final daysInMonth = calendar.hijri.daysInMonth;
    final astronomical = result.astronomical;

    return UmmahCard(
      padding: EdgeInsets.all(AppSpacing.s5.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  toHijri ? 'التاريخ الهجري' : 'التاريخ الميلادي',
                  style: TextStyles.caption.copyWith(
                    fontWeight: FontWeight.w600,
                    color: palette.secondaryText,
                  ),
                ),
              ),
              AppIconButton(
                tooltip: 'نسخ التاريخ',
                icon: Icons.copy_outlined,
                variant: AppIconButtonVariant.ghost,
                onPressed:
                    () => UmmahShare.copy(context, '$answer\nالموافق $source'),
              ),
            ],
          ),
          Text(
            answer,
            style: TextStyles.sectionTitle.copyWith(
              fontSize: 24.sp,
              color: palette.primaryText,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          if (toHijri && calendar.hijri.formatted.isNotEmpty)
            CalendarLatinText(
              calendar.hijri.formatted,
              style: TextStyles.caption.copyWith(color: palette.secondaryText),
            ),
          SizedBox(height: AppSpacing.s2.h),
          Text(
            'الموافق $source',
            style: TextStyles.bodyMedium.copyWith(color: palette.secondaryText),
          ),
          if (daysInMonth != null) ...[
            SizedBox(height: AppSpacing.s3.h),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: UmmahChip(
                icon: Icons.date_range_outlined,
                label:
                    '${hijriMonthArabic(calendar.hijri.month)} '
                    '${formatDayCount(daysInMonth)}',
              ),
            ),
          ],
          if (astronomical != null) ...[
            SizedBox(height: AppSpacing.s4.h),
            Container(height: 1, color: palette.border),
            SizedBox(height: AppSpacing.s3.h),
            _AstronomicalCheck(calendar: calendar, astronomical: astronomical),
          ],
        ],
      ),
    );
  }
}

class _AstronomicalCheck extends StatelessWidget {
  const _AstronomicalCheck({
    required this.calendar,
    required this.astronomical,
  });

  final DateConversion calendar;
  final AstronomicalConversion astronomical;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final a = astronomical.hijri;
    final c = calendar.hijri;
    final agrees =
        a.year == c.year &&
        a.month == c.month &&
        a.day == c.day &&
        astronomical.gregorian == calendar.gregorian;
    final monthNote = astronomical.monthNote;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'التحقق الفلكي',
          style: TextStyles.titleSmall.copyWith(color: palette.primaryText),
        ),
        SizedBox(height: AppSpacing.s2.h),
        Wrap(
          spacing: AppSpacing.s2.w,
          runSpacing: AppSpacing.s2.h,
          children: [
            UmmahChip(
              icon:
                  agrees ? Icons.verified_outlined : Icons.info_outline_rounded,
              label:
                  agrees
                      ? 'يتطابق مع الحساب الفلكي'
                      : 'الحساب الفلكي: ${formatHijriArabic(a)}',
              foreground: agrees ? palette.success : palette.secondaryText,
              background: agrees ? palette.successSoft : palette.lightGray,
            ),
            if (astronomical.isSacredMonth)
              const UmmahChip(
                icon: Icons.star_outline_rounded,
                label: 'من الأشهر الحُرُم',
              ),
          ],
        ),
        if (monthNote != null) ...[
          SizedBox(height: AppSpacing.s2.h),
          CalendarLatinText(
            monthNote,
            style: TextStyles.caption.copyWith(
              height: 1.5,
              color: palette.secondaryText,
            ),
          ),
        ],
      ],
    );
  }
}
