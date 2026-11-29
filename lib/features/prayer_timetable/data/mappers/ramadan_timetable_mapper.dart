import '../../domain/entities/ramadan_timetable.dart';
import '../models/ramadan_timetable_model.dart';
import 'timetable_parsing.dart';

extension RamadanTimetableModelMapper on RamadanTimetableModel {
  RamadanTimetable toEntity() => RamadanTimetable(
    year: year,
    hijriYear: hijriYear,
    ramadansInYear: [
      for (final occurrence in ramadansInYear)
        RamadanOccurrence(
          hijriYear: occurrence.hijriYear,
          start: TimetableParsing.date(occurrence.ramadanStart),
        ),
    ],
    start: TimetableParsing.date(ramadanStart),
    end: TimetableParsing.date(ramadanEnd),
    days: [for (final day in days) day.toEntity()],
  );
}

extension RamadanDayModelMapper on RamadanDayModel {
  RamadanDay toEntity() => RamadanDay(
    day: day,
    date: TimetableParsing.date(date),
    hijriDate: hijriDate,
    third: ramadanThirdOf(third, day: day),
    suhoorEnds: TimetableParsing.clock(suhoorEnds),
    fajr: TimetableParsing.clock(fajr),
    sunrise: TimetableParsing.clock(sunrise),
    dhuhr: TimetableParsing.clock(dhuhr),
    asr: TimetableParsing.clock(asr),
    iftar: TimetableParsing.clock(iftar),
    maghrib: TimetableParsing.clock(maghrib),
    isha: TimetableParsing.clock(isha),
  );
}

/// The third the server's [label] names ("First Third (Mercy)", "Second
/// Third (Forgiveness)", "Last Third (Salvation from Fire)"); for a label
/// it does not recognise, the third [day] falls in (1–10, 11–20, 21–30).
RamadanThird ramadanThirdOf(String label, {required int day}) {
  final text = label.toLowerCase();
  if (text.startsWith('first') || text.contains('mercy')) {
    return RamadanThird.mercy;
  }
  if (text.startsWith('second') || text.contains('forgiveness')) {
    return RamadanThird.forgiveness;
  }
  if (text.startsWith('last') ||
      text.startsWith('third') ||
      text.contains('salvation')) {
    return RamadanThird.salvation;
  }
  return switch (day) {
    <= 10 => RamadanThird.mercy,
    <= 20 => RamadanThird.forgiveness,
    _ => RamadanThird.salvation,
  };
}
