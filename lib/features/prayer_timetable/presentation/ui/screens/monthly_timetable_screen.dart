import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mishkat_almasabih/core/widgets/ummah/ummah_screen.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/logic/monthly_timetable/monthly_timetable_cubit.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/ui/widgets/month_navigator.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/ui/widgets/monthly_table.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/ui/widgets/timetable_settings_button.dart';

/// A month's server timetable, a row a day, today's row scrolled into view.
///
/// Needs a [MonthlyTimetableCubit] above it.
class MonthlyTimetableScreen extends StatefulWidget {
  const MonthlyTimetableScreen({super.key});

  @override
  State<MonthlyTimetableScreen> createState() => _MonthlyTimetableScreenState();
}

class _MonthlyTimetableScreenState extends State<MonthlyTimetableScreen> {
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Puts today's row a couple of rows below the pinned header, or goes
  /// back to the top for a month without today.
  void _reveal(MonthlyTimetableLoaded state) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final index = state.todayIndex;
      if (index == null) {
        _scroll.jumpTo(0);
        return;
      }
      final position = _scroll.position;
      final target = (index - 2) * MonthlyTableMetrics.rowExtent;
      _scroll.animateTo(
        math.min(math.max(target, 0.0), position.maxScrollExtent),
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<MonthlyTimetableCubit, MonthlyTimetableState>(
      listenWhen: (_, current) => current is MonthlyTimetableLoaded,
      listener: (_, state) => _reveal(state as MonthlyTimetableLoaded),
      child: UmmahScreen(
        title: 'الجدول الشهري',
        subtitle: 'مواقيت الصلاة لكل يوم من الشهر',
        controller: _scroll,
        actions: [
          TimetableSettingsButton(
            onSaved: () => context.read<MonthlyTimetableCubit>().load(),
          ),
        ],
        headerBottom: const MonthNavigator(),
        onRefresh: () => context.read<MonthlyTimetableCubit>().load(),
        slivers: const [MonthlyTableSliver()],
      ),
    );
  }
}
