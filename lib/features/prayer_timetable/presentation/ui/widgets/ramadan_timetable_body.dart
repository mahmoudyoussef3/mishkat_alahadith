import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_time_format.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/filter_pill.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_states.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/ramadan_timetable.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/logic/ramadan_timetable/ramadan_timetable_cubit.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/ui/widgets/ramadan_day_card.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/ui/widgets/ramadan_summary_card.dart';

/// The Ramadan timetable as slivers: the summary, then the days by third.
class RamadanTimetableBody extends StatelessWidget {
  const RamadanTimetableBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RamadanTimetableCubit, RamadanTimetableState>(
      builder:
          (context, state) => switch (state) {
            RamadanTimetableLoading() => const UmmahLoadingSliver(
              count: 4,
              itemHeight: 140,
            ),
            RamadanTimetableFailure(:final message) => UmmahErrorSliver(
              message: message,
              onRetry: context.read<RamadanTimetableCubit>().reload,
            ),
            RamadanTimetableLoaded(:final timetable)
                when timetable.days.isEmpty =>
              const UmmahEmptySliver(
                title: 'لا تتوفر أيام رمضان لهذه السنة',
                icon: Icons.event_busy_rounded,
              ),
            final RamadanTimetableLoaded loaded => _RamadanDays(state: loaded),
          },
    );
  }
}

class _RamadanDays extends StatelessWidget {
  const _RamadanDays({required this.state});

  final RamadanTimetableLoaded state;

  @override
  Widget build(BuildContext context) {
    final timetable = state.timetable;
    final today = state.todayInRamadan;
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (timetable.ramadansInYear.length > 1) ...[
                  _RamadanPicker(timetable: timetable),
                  SizedBox(height: 12.h),
                ],
                RamadanSummaryCard(state: state),
              ],
            ),
          ),
          for (final MapEntry(key: third, value: days)
              in timetable.daysByThird.entries) ...[
            SliverToBoxAdapter(child: RamadanThirdHeader(third: third)),
            SliverList.builder(
              itemCount: days.length,
              itemBuilder:
                  (context, index) => RamadanDayCard(
                    day: days[index],
                    hijriYear: timetable.hijriYear,
                    isToday: identical(days[index], today),
                  ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The two Ramadans of a year that holds two (as 2030 does).
class _RamadanPicker extends StatelessWidget {
  const _RamadanPicker({required this.timetable});

  final RamadanTimetable timetable;

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'في هذه السنة رمضانان، اختر أحدهما:',
          style: TextStyles.caption.copyWith(color: palette.secondaryText),
        ),
        SizedBox(height: 8.h),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: [
            for (final occurrence in timetable.ramadansInYear)
              FilterPill(
                label:
                    'رمضان ${toArabicDigits('${occurrence.hijriYear}')} هـ · '
                    '${formatArabicGregorianDate(occurrence.start)}',
                selected: occurrence.hijriYear == timetable.hijriYear,
                onTap:
                    () => context
                        .read<RamadanTimetableCubit>()
                        .showHijriYear(occurrence.hijriYear),
              ),
          ],
        ),
      ],
    );
  }
}
