part of 'monthly_timetable_cubit.dart';

/// Every state names the month shown or being loaded.
@immutable
sealed class MonthlyTimetableState {
  final int year;
  final int month;

  const MonthlyTimetableState({required this.year, required this.month});
}

final class MonthlyTimetableLoading extends MonthlyTimetableState {
  const MonthlyTimetableLoading({required super.year, required super.month});
}

final class MonthlyTimetableLoaded extends MonthlyTimetableState {
  final MonthlyTimetable timetable;

  /// Today's row, when today is in this month.
  final int? todayIndex;

  MonthlyTimetableLoaded({required this.timetable, this.todayIndex})
    : super(year: timetable.year, month: timetable.month);
}

final class MonthlyTimetableFailure extends MonthlyTimetableState {
  final String message;

  const MonthlyTimetableFailure(
    this.message, {
    required super.year,
    required super.month,
  });
}
