import '../../domain/entities/monthly_timetable.dart';
import '../../domain/entities/prayer_slot.dart';
import '../models/monthly_timetable_model.dart';
import 'timetable_parsing.dart';

extension MonthlyTimetableModelMapper on MonthlyTimetableModel {
  MonthlyTimetable toEntity() => MonthlyTimetable(
    year: year,
    month: month,
    timezone: timezone,
    days: [for (final day in days) day.toEntity()],
  );
}

extension TimetableDayModelMapper on TimetableDayModel {
  /// Times that cannot be read are left out of the row.
  TimetableDay toEntity() => TimetableDay(
    date: TimetableParsing.date(date),
    times: {
      for (final slot in PrayerSlot.values)
        if (PrayerClock.tryParse(prayerTimes[slot.name]) case final clock?)
          slot: clock,
    },
  );
}
