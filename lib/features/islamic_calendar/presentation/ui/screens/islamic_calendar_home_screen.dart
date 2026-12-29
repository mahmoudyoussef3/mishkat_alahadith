import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/mishkat_tokens.dart';
import 'package:mishkat_almasabih/core/widgets/state_message.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_screen.dart';

import '../../../domain/entities/islamic_event.dart';
import '../../../domain/entities/moon.dart';
import '../../logic/calendar_home/islamic_calendar_home_cubit.dart';
import '../../logic/calendar_section.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import '../widgets/calendar_card_states.dart';
import '../widgets/calendar_tools_grid.dart';
import '../widgets/moon_summary_card.dart';
import '../widgets/next_event_card.dart';
import '../widgets/today_hero_card.dart';

/// The Islamic calendar: today's Hijri date, the moon, the next event and
/// the calendar's tools.
class IslamicCalendarHomeScreen extends StatelessWidget {
  const IslamicCalendarHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return UmmahScreen(
      title: 'التقويم الهجري',
      subtitle: 'التاريخ والمناسبات وأطوار القمر',
      onRefresh: context.read<IslamicCalendarHomeCubit>().load,
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.gutter.w,
              AppSpacing.s4.h,
              AppSpacing.gutter.w,
              0,
            ),
            child: const TodayHeroCard(),
          ),
        ),
        SliverToBoxAdapter(
          child: UmmahSection(
            title: 'القمر الآن',
            actionLabel: 'أطوار القمر',
            onAction:
                () =>
                    Navigator.of(context).pushNamed(Routes.islamicCalendarMoon),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter.w),
              child: const _MoonSection(),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: UmmahSection(
            title: 'المناسبة القادمة',
            actionLabel: 'كل المناسبات',
            onAction:
                () => Navigator.of(
                  context,
                ).pushNamed(Routes.islamicCalendarEvents),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter.w),
              child: const _NextEventSection(),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: UmmahSection(
            title: 'أدوات التقويم',
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.gutter.w),
              child: const CalendarToolsGrid(),
            ),
          ),
        ),
      ],
    );
  }
}

class _MoonSection extends StatelessWidget {
  const _MoonSection();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      IslamicCalendarHomeCubit,
      IslamicCalendarHomeState,
      CalendarSection<MoonSnapshot>
    >(
      selector: (state) => state.moon,
      builder:
          (context, moon) => switch (moon) {
            SectionLoading() => CalendarCardShimmer(height: 220.h),
            SectionFailure(:final message) => CalendarCardError(
              message: message,
              onRetry: context.read<IslamicCalendarHomeCubit>().loadMoon,
            ),
            SectionLoaded(:final data) => MoonSummaryCard(
              moon: data,
              title: 'الليلة',
              onTap:
                  () => Navigator.of(
                    context,
                  ).pushNamed(Routes.islamicCalendarMoon),
            ),
          },
    );
  }
}

class _NextEventSection extends StatelessWidget {
  const _NextEventSection();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      IslamicCalendarHomeCubit,
      IslamicCalendarHomeState,
      CalendarSection<IslamicEventsOverview>
    >(
      selector: (state) => state.events,
      builder:
          (context, events) => switch (events) {
            SectionLoading() => CalendarCardShimmer(height: 104.h),
            SectionFailure(:final message) => CalendarCardError(
              message: message,
              onRetry: context.read<IslamicCalendarHomeCubit>().loadEvents,
            ),
            SectionLoaded(:final data) => switch (data.upcoming) {
              final UpcomingIslamicEvent upcoming => NextEventCard(
                upcoming: upcoming,
                onTap:
                    () => Navigator.of(
                      context,
                    ).pushNamed(Routes.islamicCalendarEvents),
              ),
              null => const UmmahCard(
                padding: EdgeInsets.zero,
                child: StateMessage(
                  icon: Icons.event_busy_outlined,
                  title: 'لا توجد مناسبة قادمة معروفة',
                ),
              ),
            },
          },
    );
  }
}
