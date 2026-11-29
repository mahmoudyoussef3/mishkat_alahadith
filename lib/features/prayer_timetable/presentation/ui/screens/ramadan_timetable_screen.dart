import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_screen.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/logic/ramadan_timetable/ramadan_timetable_cubit.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/ui/widgets/ramadan_timetable_body.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/ui/widgets/ramadan_year_stepper.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/ui/widgets/timetable_settings_button.dart';

/// Suhoor and iftar for every day of a Ramadan, grouped by its thirds.
///
/// Needs a [RamadanTimetableCubit] above it.
class RamadanTimetableScreen extends StatelessWidget {
  const RamadanTimetableScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return UmmahScreen(
      title: 'إمساكية رمضان',
      subtitle: 'السحور والإفطار لكل يوم من رمضان',
      actions: [
        TimetableSettingsButton(
          onSaved: () => context.read<RamadanTimetableCubit>().reload(),
        ),
      ],
      headerBottom: const RamadanYearStepper(),
      onRefresh: () => context.read<RamadanTimetableCubit>().reload(),
      slivers: const [RamadanTimetableBody()],
    );
  }
}
