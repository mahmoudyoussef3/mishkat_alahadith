part of 'moon_phases_cubit.dart';

/// The moon screen: the moon on a picked day and the coming new moons.
@immutable
final class MoonPhasesState {
  /// The device's day, shown in the picker while nothing is picked.
  final DateTime today;

  /// The day picked; null for right now.
  final DateTime? selectedDate;
  final CalendarSection<MoonSnapshot> moon;
  final CalendarSection<List<NewMoon>> newMoons;

  const MoonPhasesState({
    required this.today,
    this.selectedDate,
    this.moon = const SectionLoading(),
    this.newMoons = const SectionLoading(),
  });

  /// The day the picker shows.
  DateTime get shownDate => selectedDate ?? today;

  MoonPhasesState copyWith({
    DateTime? Function()? selectedDate,
    CalendarSection<MoonSnapshot>? moon,
    CalendarSection<List<NewMoon>>? newMoons,
  }) => MoonPhasesState(
    today: today,
    selectedDate: selectedDate == null ? this.selectedDate : selectedDate(),
    moon: moon ?? this.moon,
    newMoons: newMoons ?? this.newMoons,
  );
}
