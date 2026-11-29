part of 'ramadan_timetable_cubit.dart';

@immutable
sealed class RamadanTimetableState {
  /// The Gregorian year shown or being loaded.
  final int year;

  const RamadanTimetableState({required this.year});
}

final class RamadanTimetableLoading extends RamadanTimetableState {
  const RamadanTimetableLoading({required super.year});
}

final class RamadanTimetableLoaded extends RamadanTimetableState {
  final RamadanTimetable timetable;

  /// The device's calendar day, for today's row and the countdown.
  final DateTime today;

  RamadanTimetableLoaded({required this.timetable, required this.today})
    : super(year: timetable.year);

  /// Today's day of Ramadan, while it lasts.
  RamadanDay? get todayInRamadan => timetable.dayOn(today);

  int get daysUntilStart => timetable.daysUntilStart(today);

  bool get hasEnded => timetable.hasEndedBy(today);
}

final class RamadanTimetableFailure extends RamadanTimetableState {
  final String message;

  const RamadanTimetableFailure(this.message, {required super.year});
}
