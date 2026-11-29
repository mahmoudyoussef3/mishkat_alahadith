import 'package:mishkat_almasabih/core/networking/ummah_api/json_read.dart';

/// `GET /api/prayer-times/month`.
class MonthlyTimetableModel {
  final int year;
  final int month;
  final String timezone;
  final List<TimetableDayModel> days;

  const MonthlyTimetableModel({
    required this.year,
    required this.month,
    required this.timezone,
    required this.days,
  });

  factory MonthlyTimetableModel.fromJson(Map<String, dynamic> json) =>
      MonthlyTimetableModel(
        year: json.integer('year'),
        month: json.integer('month'),
        timezone: json.stringOr('timezone'),
        days: [
          for (final day in json.objects('days')) TimetableDayModel.fromJson(day),
        ],
      );
}

class TimetableDayModel {
  final String date;
  final Map<String, String> prayerTimes;

  const TimetableDayModel({required this.date, required this.prayerTimes});

  factory TimetableDayModel.fromJson(Map<String, dynamic> json) =>
      TimetableDayModel(
        date: json.string('date'),
        prayerTimes: json.stringMap('prayer_times'),
      );
}
