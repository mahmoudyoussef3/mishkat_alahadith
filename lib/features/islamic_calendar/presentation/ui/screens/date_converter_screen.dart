import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/date_extensions.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/app_icon_button.dart';
import 'package:mishkat_almasabih/core/widgets/segmented_tabs.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_screen.dart';

import '../../../domain/entities/calendar_range.dart';
import '../../logic/date_converter/date_converter_cubit.dart';
import '../calendar_labels.dart';
import '../widgets/calendar_card_states.dart';
import '../widgets/conversion_result_card.dart';
import '../widgets/date_parts_picker.dart';

/// Converts a Gregorian day to the Hijri calendar and back, with the moon
/// service's cross-check.
class DateConverterScreen extends StatelessWidget {
  const DateConverterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return UmmahScreen(
      title: 'محوّل التاريخ',
      subtitle: 'وفق تقويم أم القرى',
      headerBottom: const _DirectionBar(),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0),
          sliver: SliverList.list(
            children: [
              const _InputCard(),
              SizedBox(height: 16.h),
              const _Outcome(),
              SizedBox(height: 16.h),
              const _RangeNote(),
            ],
          ),
        ),
      ],
    );
  }
}

class _DirectionBar extends StatelessWidget {
  const _DirectionBar();

  static const _labels = ['ميلادي ← هجري', 'هجري ← ميلادي'];

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DateConverterCubit>();
    return Padding(
      padding: EdgeInsets.only(top: 12.h),
      child: Row(
        children: [
          Expanded(
            child: BlocSelector<
              DateConverterCubit,
              DateConverterState,
              ConversionDirection
            >(
              selector: (state) => state.direction,
              builder:
                  (context, direction) => SegmentedTabs(
                    labels: _labels,
                    selectedIndex: direction.index,
                    onChanged:
                        (index) => cubit.setDirection(
                          ConversionDirection.values[index],
                        ),
                  ),
            ),
          ),
          SizedBox(width: 10.w),
          AppIconButton(
            tooltip: 'عكس اتجاه التحويل',
            icon: Icons.swap_horiz_rounded,
            variant: AppIconButtonVariant.tonal,
            onPressed: cubit.swap,
          ),
        ],
      ),
    );
  }
}

class _InputCard extends StatelessWidget {
  const _InputCard();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      DateConverterCubit,
      DateConverterState,
      ConversionDirection
    >(
      selector: (state) => state.direction,
      builder:
          (context, direction) => switch (direction) {
            ConversionDirection.gregorianToHijri => const _GregorianInput(),
            ConversionDirection.hijriToGregorian => const _HijriInput(),
          },
    );
  }
}

class _GregorianInput extends StatelessWidget {
  const _GregorianInput();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DateConverterCubit>();
    return _InputFrame(
      title: 'التاريخ الميلادي',
      icon: Icons.wb_sunny_outlined,
      onToday: cubit.selectToday,
      child: BlocSelector<DateConverterCubit, DateConverterState, DateTime>(
        selector: (state) => state.gregorianInput,
        builder:
            (context, date) => DatePartsPicker(
              day: date.day,
              month: date.month,
              year: date.year,
              daysInMonth: date.daysInMonth,
              monthNames: gregorianMonthNamesArabic,
              firstYear: IslamicCalendarRange.firstGregorianDay.year,
              lastYear: IslamicCalendarRange.lastGregorianDay.year,
              onChanged: ({day, month, year}) {
                final y = year ?? date.year;
                final m = month ?? date.month;
                final length = DateTime.utc(y, m).daysInMonth;
                final d = (day ?? date.day).clamp(1, length);
                cubit.selectGregorian(DateTime.utc(y, m, d));
              },
            ),
      ),
    );
  }
}

class _HijriInput extends StatelessWidget {
  const _HijriInput();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DateConverterCubit>();
    return _InputFrame(
      title: 'التاريخ الهجري',
      icon: Icons.nightlight_round,
      child:
          BlocSelector<DateConverterCubit, DateConverterState, HijriDayInput>(
            selector: (state) => state.hijriInput,
            builder:
                (context, input) => DatePartsPicker(
                  day: input.day,
                  month: input.month,
                  year: input.year,
                  daysInMonth: 30,
                  monthNames: hijriMonthNamesArabic,
                  firstYear: IslamicCalendarRange.firstHijriYear,
                  lastYear: IslamicCalendarRange.lastHijriYear,
                  onChanged:
                      ({day, month, year}) =>
                          cubit.selectHijri(year: year, month: month, day: day),
                ),
          ),
    );
  }
}

class _InputFrame extends StatelessWidget {
  const _InputFrame({
    required this.title,
    required this.icon,
    required this.child,
    this.onToday,
  });

  final String title;
  final IconData icon;
  final Widget child;
  final VoidCallback? onToday;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final onToday = this.onToday;
    return UmmahCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: 18.r, color: palette.purpleText),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  title,
                  style: TextStyles.titleMedium.copyWith(
                    fontWeight: FontWeight.w800,
                    color: palette.primaryText,
                  ),
                ),
              ),
              if (onToday != null)
                TextButton(
                  onPressed: onToday,
                  child: Text(
                    'اليوم',
                    style: TextStyles.actionLabel.copyWith(
                      color: palette.purpleText,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 10.h),
          child,
        ],
      ),
    );
  }
}

class _Outcome extends StatelessWidget {
  const _Outcome();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DateConverterCubit, DateConverterState>(
      buildWhen:
          (previous, current) =>
              previous.outcome != current.outcome ||
              previous.direction != current.direction,
      builder:
          (context, state) => switch (state.outcome) {
            ConversionIdle() => const SizedBox.shrink(),
            ConversionLoading() => CalendarCardShimmer(height: 200.h),
            ConversionLoaded(:final result) => ConversionResultCard(
              result: result,
              direction: state.direction,
            ),
            ConversionFailure(:final message, :final isInvalidDay) =>
              isInvalidDay
                  ? _InvalidDay(message: message)
                  : CalendarCardError(
                    message: message,
                    onRetry: context.read<DateConverterCubit>().retry,
                  ),
          },
    );
  }
}

class _InvalidDay extends StatelessWidget {
  const _InvalidDay({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: palette.goldSoft,
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Row(
          children: [
            Icon(Icons.event_busy_rounded, size: 24.r, color: palette.goldInk),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                message,
                style: TextStyles.titleSmall.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.5,
                  color: palette.goldInk,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RangeNote extends StatelessWidget {
  const _RangeNote();

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Text(
      'يغطي التقويم من ١٤ مارس ١٩٣٧ إلى ١٦ نوفمبر ٢٠٧٧ '
      '(١٣٥٦ – ١٥٠٠ هـ). قد تختلف بداية الشهر يوماً بحسب رؤية الهلال محلياً.',
      style: TextStyles.caption.copyWith(
        height: 1.6,
        color: palette.secondaryText,
      ),
    );
  }
}
