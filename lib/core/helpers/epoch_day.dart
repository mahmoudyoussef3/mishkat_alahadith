/// Days from 1 January 1970 to the calendar day of [day].
///
/// Only the date counts, never the time or the time zone offset, so every
/// moment of a day, in any zone, gives the same number.
int epochDayOf(DateTime day) =>
    DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/
    Duration.millisecondsPerDay;

/// Local midnight of the calendar day [epochDay] counts: the inverse of
/// [epochDayOf].
DateTime dayOfEpochDay(int epochDay) {
  final utc = DateTime.fromMillisecondsSinceEpoch(
    epochDay * Duration.millisecondsPerDay,
    isUtc: true,
  );
  return DateTime(utc.year, utc.month, utc.day);
}
