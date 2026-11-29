import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_states.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_screen.dart';

import '../../../domain/entities/hijri_months.dart';
import '../../logic/hijri_months/hijri_months_cubit.dart';
import '../calendar_labels.dart';
import '../widgets/hijri_month_card.dart';
import '../widgets/hijri_year_stepper.dart';

/// The twelve months of a Hijri year with their real lengths, opening on
/// the current year.
class HijriMonthsScreen extends StatelessWidget {
  const HijriMonthsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HijriMonthsCubit>();
    return UmmahScreen(
      title: 'الأشهر الهجرية',
      subtitle: 'أطوال الشهور في تقويم أم القرى',
      headerBottom: const HijriYearStepper(),
      onRefresh: cubit.retry,
      slivers: [
        BlocBuilder<HijriMonthsCubit, HijriMonthsState>(
          builder:
              (context, state) => switch (state) {
                HijriMonthsLoading() => UmmahLoadingSliver(
                  count: 6,
                  itemHeight: 96.h,
                ),
                HijriMonthsFailure(:final message) => UmmahErrorSliver(
                  message: message,
                  onRetry: cubit.retry,
                ),
                HijriMonthsLoaded(:final overview)
                    when overview.months.isEmpty =>
                  const UmmahEmptySliver(
                    title: 'لا توجد بيانات لهذه السنة',
                    icon: Icons.calendar_month_rounded,
                  ),
                HijriMonthsLoaded(:final overview) => _MonthsList(
                  overview: overview,
                  currentMonth: state.currentMonth,
                ),
              },
        ),
      ],
    );
  }
}

class _MonthsList extends StatelessWidget {
  const _MonthsList({required this.overview, required this.currentMonth});

  final HijriYearOverview overview;
  final int? currentMonth;

  @override
  Widget build(BuildContext context) {
    final months = overview.months;
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0),
      sliver: SliverList.builder(
        itemCount: months.length + 1,
        itemBuilder:
            (context, index) =>
                index == 0
                    ? _YearSummary(overview: overview)
                    : HijriMonthCard(
                      month: months[index - 1],
                      isCurrent: months[index - 1].number == currentMonth,
                    ),
      ),
    );
  }
}

class _YearSummary extends StatelessWidget {
  const _YearSummary({required this.overview});

  final HijriYearOverview overview;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final full = overview.months.where((month) => month.days >= 30).length;
    final short = overview.months.length - full;
    final sacred = overview.months.where((month) => month.isSacred).length;

    return Container(
      margin: EdgeInsets.only(bottom: 14.h),
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: palette.goldSoft,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        children: [
          Icon(Icons.event_note_rounded, size: 28.r, color: palette.goldInk),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'سنة ${toArabicDigits('${overview.hijriYear}')} هـ: '
                  '${formatDayCount(overview.totalDays)}',
                  style: TextStyles.titleMedium.copyWith(
                    fontWeight: FontWeight.w800,
                    color: palette.goldInk,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'التامة (٣٠ يوماً): ${toArabicDigits('$full')} · '
                  'الناقصة (٢٩ يوماً): ${toArabicDigits('$short')} · '
                  'الحُرُم: ${toArabicDigits('$sacred')}',
                  style: TextStyles.caption.copyWith(color: palette.goldInk),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
