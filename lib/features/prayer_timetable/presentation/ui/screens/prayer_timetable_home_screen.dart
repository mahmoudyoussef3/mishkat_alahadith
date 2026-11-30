import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_cards.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_screen.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_states.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/logic/qibla/qibla_cubit.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/logic/timetable_home/prayer_timetable_home_cubit.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/ui/helpers/prayer_timetable_navigation.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/ui/widgets/location_notice.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/ui/widgets/qibla_card.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/ui/widgets/timetable_error_card.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/ui/widgets/timetable_settings_button.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/ui/widgets/timetable_settings_chip.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/ui/widgets/timetable_tiles.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/ui/widgets/today_hero_card.dart';

/// Server timetables (UmmahAPI) for the saved prayer location: today with
/// a countdown, the qibla, and the month and Ramadan tables. Complements
/// the app's on-device prayer times and live compass.
///
/// Needs a [PrayerTimetableHomeCubit] and a [QiblaCubit] above it.
class PrayerTimetableHomeScreen extends StatelessWidget {
  const PrayerTimetableHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return UmmahScreen(
      title: 'جداول المواقيت',
      // Ramadan table hidden for this release; was:
      // 'اليوم والقبلة والجدول الشهري وإمساكية رمضان'
      subtitle: 'اليوم والقبلة والجدول الشهري',
      actions: [
        TimetableSettingsButton(
          onSaved: () => context.read<PrayerTimetableHomeCubit>().load(),
        ),
      ],
      onRefresh: () async {
        final qibla = context.read<QiblaCubit>();
        if (qibla.state is QiblaFailure) qibla.load();
        await context.read<PrayerTimetableHomeCubit>().load(silent: true);
      },
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
          sliver: const SliverToBoxAdapter(child: _TodaySection()),
        ),
        SliverToBoxAdapter(
          child: UmmahSection(
            title: 'اتجاه القبلة',
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: const QiblaSection(),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: UmmahSection(
            title: 'الجداول',
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: const TimetableTiles(),
            ),
          ),
        ),
      ],
    );
  }
}

/// Today's hero with the settings and location under it. Rebuilds when a
/// timetable loads, not on every tick of the countdown.
class _TodaySection extends StatelessWidget {
  const _TodaySection();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PrayerTimetableHomeCubit, PrayerTimetableHomeState>(
      buildWhen:
          (previous, current) =>
              previous.runtimeType != current.runtimeType ||
              (previous is PrayerTimetableHomeLoaded &&
                  current is PrayerTimetableHomeLoaded &&
                  !previous.showsSameDayAs(current)),
      builder:
          (context, state) => switch (state) {
            PrayerTimetableHomeLoading() => UmmahLoadingList(
              count: 1,
              itemHeight: 300.h,
              padding: EdgeInsets.zero,
            ),
            PrayerTimetableHomeFailure(:final message) => TimetableErrorCard(
              message: message,
              onRetry: context.read<PrayerTimetableHomeCubit>().load,
            ),
            PrayerTimetableHomeLoaded(:final today, context: final timetable) =>
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TodayHeroCard(today: today, location: timetable.location),
                  SizedBox(height: 12.h),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TimetableSettingsChip(
                      settings: timetable.settings,
                      onTap: () async {
                        final cubit = context.read<PrayerTimetableHomeCubit>();
                        if (await openTimetableSettings(context)) cubit.load();
                      },
                    ),
                  ),
                  SizedBox(height: 8.h),
                  LocationNotice(
                    location: timetable.location,
                    onSetLocation: () => openPrayerLocationSettings(context),
                  ),
                ],
              ),
          },
    );
  }
}
