part of 'hijri_months_cubit.dart';

/// The months screen for one Hijri year.
@immutable
sealed class HijriMonthsState {
  /// The year shown or loading; null until today's year is known.
  final int? year;

  /// Today in the Hijri calendar, to mark the current month; null when it
  /// could not be had.
  final HijriDate? today;

  const HijriMonthsState({this.year, this.today});

  bool get canGoBack =>
      year != null && year! > IslamicCalendarRange.firstHijriYear;

  bool get canGoForward =>
      year != null && year! < IslamicCalendarRange.lastHijriYear;
}

final class HijriMonthsLoading extends HijriMonthsState {
  const HijriMonthsLoading({super.year, super.today});
}

final class HijriMonthsLoaded extends HijriMonthsState {
  final HijriYearOverview overview;

  HijriMonthsLoaded(this.overview, {super.today})
    : super(year: overview.hijriYear);

  /// The number of the current month when [overview] is this year's.
  int? get currentMonth =>
      today?.year == overview.hijriYear ? today?.month : null;
}

final class HijriMonthsFailure extends HijriMonthsState {
  /// In Arabic, for the reader.
  final String message;

  const HijriMonthsFailure(this.message, {super.year, super.today});
}
