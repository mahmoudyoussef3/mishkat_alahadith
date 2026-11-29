import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/di/dependency_injection.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/logic/qibla/qibla_cubit.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/logic/timetable_home/prayer_timetable_home_cubit.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/logic/timetable_settings/timetable_settings_cubit.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/ui/widgets/timetable_settings_sheet.dart';

/// The named routes of the timetable screens; `Routes` in core names the
/// same paths.
abstract final class PrayerTimetableRoutes {
  static const String home = '/ummah/prayer';
  static const String month = '/ummah/prayer/month';
  static const String ramadan = '/ummah/prayer/ramadan';
}

/// Opens the settings sheet; true when new settings were saved.
Future<bool> openTimetableSettings(BuildContext context) async {
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder:
        (_) => BlocProvider(
          create: (_) => getIt<TimetableSettingsCubit>()..load(),
          child: const TimetableSettingsSheet(),
        ),
  );
  return saved == true;
}

/// Opens [route] from the timetable home, and on coming back reloads the
/// home if the location or settings changed meanwhile.
Future<void> openFromTimetableHome(BuildContext context, String route) async {
  final home = context.read<PrayerTimetableHomeCubit>();
  final qibla = context.read<QiblaCubit>();
  await Navigator.pushNamed(context, route);
  home.reloadIfContextChanged();
  qibla.reloadIfLocationChanged();
}

/// The app's prayer-times screen, where the prayer location is set.
Future<void> openPrayerLocationSettings(BuildContext context) =>
    openFromTimetableHome(context, Routes.prayerTimesScreen);
