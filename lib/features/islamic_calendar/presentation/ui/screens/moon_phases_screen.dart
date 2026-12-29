import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/helpers/date_extensions.dart';
import 'package:mishkat_almasabih/core/theming/app_palette_override.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mishkat_almasabih/core/widgets/state_message.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_screen.dart';

import '../../../domain/entities/calendar_range.dart';
import '../../../domain/entities/moon.dart';
import '../../logic/calendar_section.dart';
import '../../logic/moon_phases/moon_phases_cubit.dart';
import '../calendar_labels.dart';
import '../widgets/calendar_card_states.dart';
import '../widgets/date_parts_picker.dart';
import '../widgets/moon_summary_card.dart';
import '../widgets/new_moon_tile.dart';

/// The moon on any day, and the next twelve new moons with the months they
/// open.
class MoonPhasesScreen extends StatelessWidget {
  const MoonPhasesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<MoonPhasesCubit>();
    return UmmahScreen(
      title: 'أطوار القمر',
      subtitle: 'القمر في أي يوم والأهلّة القادمة',
      onRefresh: cubit.load,
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.gutter.w,
            AppSpacing.s4.h,
            AppSpacing.gutter.w,
            0,
          ),
          sliver: SliverList.list(
            children: [
              const _DateCard(),
              SizedBox(height: AppSpacing.s4.h),
              const _MoonSection(),
            ],
          ),
        ),
        const SliverToBoxAdapter(child: _NewMoonsHeader()),
        const _NewMoonsSliver(),
      ],
    );
  }
}

class _DateCard extends StatelessWidget {
  const _DateCard();

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    final cubit = context.read<MoonPhasesCubit>();
    return UmmahCard(
      child: BlocSelector<
        MoonPhasesCubit,
        MoonPhasesState,
        ({DateTime shown, bool isNow})
      >(
        selector:
            (state) => (
              shown: state.shownDate,
              isNow: state.selectedDate == null,
            ),
        builder: (context, view) {
          final date = view.shown;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.calendar_month_outlined,
                    size: 20.r,
                    color: palette.secondaryText,
                  ),
                  SizedBox(width: AppSpacing.s2.w),
                  Expanded(
                    child: Text(
                      'القمر في يوم تختاره',
                      style: TextStyles.titleMedium.copyWith(
                        color: palette.primaryText,
                      ),
                    ),
                  ),
                  if (!view.isNow)
                    TextButton(
                      onPressed: () => cubit.selectDate(null),
                      child: Text(
                        'الآن',
                        style: TextStyles.actionLabel.copyWith(
                          color: palette.purpleText,
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: AppSpacing.s3.h),
              DatePartsPicker(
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
                  cubit.selectDate(DateTime.utc(y, m, d));
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MoonSection extends StatelessWidget {
  const _MoonSection();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MoonPhasesCubit, MoonPhasesState>(
      buildWhen:
          (previous, current) =>
              previous.moon != current.moon ||
              previous.selectedDate != current.selectedDate,
      builder: (context, state) {
        final selected = state.selectedDate;
        return switch (state.moon) {
          SectionLoading() => CalendarCardShimmer(height: 280.h),
          SectionFailure(:final message) => CalendarCardError(
            message: message,
            onRetry: context.read<MoonPhasesCubit>().loadMoon,
          ),
          SectionLoaded(:final data) => MoonSummaryCard(
            moon: data,
            showDetails: true,
            title:
                selected == null
                    ? 'القمر الآن'
                    : 'القمر ظهر ${formatGregorianArabic(selected)} (غرينتش)',
          ),
        };
      },
    );
  }
}

class _NewMoonsHeader extends StatelessWidget {
  const _NewMoonsHeader();

  @override
  Widget build(BuildContext context) {
    final palette = AppPaletteOverride.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.gutter.w,
        AppSpacing.s6.h,
        AppSpacing.gutter.w,
        AppSpacing.s3.h,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              'الأهلّة القادمة',
              style: TextStyles.sectionTitle.copyWith(
                color: palette.primaryText,
              ),
            ),
          ),
          Text(
            'مواعيد الاقتران فلكية، والرؤية عادة بعده بيوم أو يومين.',
            style: TextStyles.caption.copyWith(color: palette.secondaryText),
          ),
        ],
      ),
    );
  }
}

class _NewMoonsSliver extends StatelessWidget {
  const _NewMoonsSliver();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      MoonPhasesCubit,
      MoonPhasesState,
      CalendarSection<List<NewMoon>>
    >(
      selector: (state) => state.newMoons,
      builder:
          (context, newMoons) => SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter.w),
            sliver: switch (newMoons) {
              SectionLoading() => SliverToBoxAdapter(
                child: Column(
                  children: [
                    for (var i = 0; i < 3; i++) ...[
                      CalendarCardShimmer(height: 110.h),
                      SizedBox(height: AppSpacing.s3.h),
                    ],
                  ],
                ),
              ),
              SectionFailure(:final message) => SliverToBoxAdapter(
                child: CalendarCardError(
                  message: message,
                  onRetry: context.read<MoonPhasesCubit>().loadNewMoons,
                ),
              ),
              SectionLoaded(:final data) when data.isEmpty =>
                const SliverToBoxAdapter(
                  child: UmmahCard(
                    padding: EdgeInsets.zero,
                    child: StateMessage(
                      icon: Icons.brightness_3_outlined,
                      title: 'لا توجد أهلّة قادمة لعرضها',
                    ),
                  ),
                ),
              SectionLoaded(:final data) => SliverList.builder(
                itemCount: data.length,
                itemBuilder:
                    (context, index) => NewMoonTile(newMoon: data[index]),
              ),
            },
          ),
    );
  }
}
