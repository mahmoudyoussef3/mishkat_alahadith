import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';

/// A day, a named month and a year, each picked from its own list; the
/// converter's input for both calendars.
class DatePartsPicker extends StatelessWidget {
  const DatePartsPicker({
    super.key,
    required this.day,
    required this.month,
    required this.year,
    required this.daysInMonth,
    required this.monthNames,
    required this.firstYear,
    required this.lastYear,
    required this.onChanged,
  });

  final int day;
  final int month;
  final int year;

  /// How many days the day list offers.
  final int daysInMonth;

  /// Twelve names, the first month first.
  final List<String> monthNames;
  final int firstYear;
  final int lastYear;
  final void Function({int? day, int? month, int? year}) onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: _PartField(
            label: 'اليوم',
            value: day.clamp(1, daysInMonth),
            items: [
              for (var d = 1; d <= daysInMonth; d++) (d, toArabicDigits('$d')),
            ],
            onChanged: (value) => onChanged(day: value),
          ),
        ),
        SizedBox(width: AppSpacing.s2.w),
        Expanded(
          flex: 4,
          child: _PartField(
            label: 'الشهر',
            value: month,
            items: [
              for (var m = 1; m <= monthNames.length; m++)
                (m, monthNames[m - 1]),
            ],
            onChanged: (value) => onChanged(month: value),
          ),
        ),
        SizedBox(width: AppSpacing.s2.w),
        Expanded(
          flex: 3,
          child: _PartField(
            label: 'السنة',
            value: year.clamp(firstYear, lastYear),
            items: [
              for (var y = firstYear; y <= lastYear; y++)
                (y, toArabicDigits('$y')),
            ],
            onChanged: (value) => onChanged(year: value),
          ),
        ),
      ],
    );
  }
}

class _PartField extends StatelessWidget {
  const _PartField({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final int value;
  final List<(int, String)> items;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyles.caption.copyWith(
            fontWeight: FontWeight.w600,
            color: palette.secondaryText,
          ),
        ),
        SizedBox(height: AppSpacing.s1.h),
        Container(
          height: AppSizes.field.h,
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.s3.w),
          decoration: BoxDecoration(
            color: palette.cardBackground,
            borderRadius: BorderRadius.circular(AppRadius.md.r),
            border: Border.all(color: palette.border),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: value,
              isExpanded: true,
              menuMaxHeight: 320.h,
              borderRadius: BorderRadius.circular(AppRadius.md.r),
              dropdownColor: palette.elevatedSurface,
              icon: Icon(
                Icons.expand_more_rounded,
                color: palette.secondaryText,
              ),
              style: TextStyles.titleSmall.copyWith(
                color: palette.primaryText,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              items: [
                for (final (key, text) in items)
                  DropdownMenuItem(
                    value: key,
                    child: Text(
                      text,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (selected) {
                if (selected != null && selected != value) onChanged(selected);
              },
            ),
          ),
        ),
      ],
    );
  }
}
