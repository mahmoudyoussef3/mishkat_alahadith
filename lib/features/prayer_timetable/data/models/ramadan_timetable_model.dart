import 'package:mishkat_almasabih/core/networking/ummah_api/json_read.dart';

/// `GET /api/ramadan/{year}`.
class RamadanTimetableModel {
  final int year;
  final int hijriYear;
  final List<RamadanOccurrenceModel> ramadansInYear;
  final String ramadanStart;
  final String ramadanEnd;
  final List<RamadanDayModel> days;

  const RamadanTimetableModel({
    required this.year,
    required this.hijriYear,
    required this.ramadansInYear,
    required this.ramadanStart,
    required this.ramadanEnd,
    required this.days,
  });

  factory RamadanTimetableModel.fromJson(Map<String, dynamic> json) =>
      RamadanTimetableModel(
        year: json.integer('year'),
        hijriYear: json.integer('hijri_year'),
        ramadansInYear: [
          for (final entry in json.objects('ramadans_in_year'))
            RamadanOccurrenceModel.fromJson(entry),
        ],
        ramadanStart: json.string('ramadan_start'),
        ramadanEnd: json.string('ramadan_end'),
        days: [
          for (final day in json.objects('days')) RamadanDayModel.fromJson(day),
        ],
      );
}

class RamadanOccurrenceModel {
  final int hijriYear;
  final String ramadanStart;

  const RamadanOccurrenceModel({
    required this.hijriYear,
    required this.ramadanStart,
  });

  factory RamadanOccurrenceModel.fromJson(Map<String, dynamic> json) =>
      RamadanOccurrenceModel(
        hijriYear: json.integer('hijri_year'),
        ramadanStart: json.string('ramadan_start'),
      );
}

class RamadanDayModel {
  final int day;
  final String date;
  final String hijriDate;

  /// "First Third (Mercy)", "Second Third (Forgiveness)",
  /// "Last Third (Salvation from Fire)".
  final String third;
  final String suhoorEnds;
  final String fajr;
  final String sunrise;
  final String dhuhr;
  final String asr;
  final String iftar;
  final String maghrib;
  final String isha;

  const RamadanDayModel({
    required this.day,
    required this.date,
    required this.hijriDate,
    required this.third,
    required this.suhoorEnds,
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.iftar,
    required this.maghrib,
    required this.isha,
  });

  factory RamadanDayModel.fromJson(Map<String, dynamic> json) {
    final fajr = json.string('fajr');
    final maghrib = json.string('maghrib');
    return RamadanDayModel(
      day: json.integer('day'),
      date: json.string('date'),
      hijriDate: json.stringOr('hijri_date'),
      third: json.stringOr('third'),
      suhoorEnds: json.stringOr('suhoor_ends', fajr),
      fajr: fajr,
      sunrise: json.string('sunrise'),
      dhuhr: json.string('dhuhr'),
      asr: json.string('asr'),
      iftar: json.stringOr('iftar', maghrib),
      maghrib: maghrib,
      isha: json.string('isha'),
    );
  }
}
