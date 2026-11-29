import 'package:mishkat_almasabih/core/networking/ummah_api/json_read.dart';

import 'calendar_date_models.dart';

/// `/api/moon`.
class MoonSnapshotModel {
  final GregorianDayModel gregorian;
  final HijriDateModel hijri;
  final double ageDays;
  final String phase;
  final double illuminationPct;
  final String crescentVisibility;
  final String crescentNote;
  final String? lastNewMoonUtc;
  final String? nextNewMoonUtc;
  final String disclaimer;

  const MoonSnapshotModel({
    required this.gregorian,
    required this.hijri,
    required this.ageDays,
    required this.phase,
    required this.illuminationPct,
    this.crescentVisibility = '',
    this.crescentNote = '',
    this.lastNewMoonUtc,
    this.nextNewMoonUtc,
    this.disclaimer = '',
  });

  factory MoonSnapshotModel.fromJson(Map<String, dynamic> json) {
    final moon = json.object('moon');
    return MoonSnapshotModel(
      gregorian: GregorianDayModel.fromJson(json.object('gregorian')),
      hijri: HijriDateModel.fromJson(json.object('hijri')),
      ageDays: moon.decimal('age_days'),
      phase: moon.string('phase'),
      // Sent as a string ("84.7").
      illuminationPct: moon.decimal('illumination_pct'),
      crescentVisibility: moon.stringOr('crescent_visibility'),
      crescentNote: moon.stringOr('crescent_note'),
      lastNewMoonUtc:
          moon.stringOrNull('last_new_moon_utc') ??
          moon.stringOrNull('last_new_moon'),
      nextNewMoonUtc:
          moon.stringOrNull('next_new_moon_utc') ??
          moon.stringOrNull('next_new_moon'),
      disclaimer: json.stringOr('disclaimer'),
    );
  }
}

/// A new moon of `/api/moon/phases`.
class NewMoonModel {
  final int lunation;

  /// `YYYY-MM-DD`, UTC.
  final String date;

  /// `HH:MM`, UTC; empty when not given.
  final String timeUtc;
  final HijriDateModel hijri;
  final String? expectedCrescentDate;
  final String hijriMonthStarting;

  const NewMoonModel({
    required this.lunation,
    required this.date,
    required this.hijri,
    this.timeUtc = '',
    this.expectedCrescentDate,
    this.hijriMonthStarting = '',
  });

  factory NewMoonModel.fromJson(Map<String, dynamic> json) {
    final newMoon = json.object('new_moon');
    final crescent = json.objectOrNull('expected_crescent');
    return NewMoonModel(
      lunation: json.integer('lunation'),
      date: newMoon.string('date'),
      timeUtc: newMoon.stringOr('time_utc'),
      hijri: HijriDateModel.fromJson(newMoon.object('hijri')),
      expectedCrescentDate: crescent?.stringOrNull('date'),
      hijriMonthStarting: crescent?.stringOr('hijri_month_starting') ?? '',
    );
  }
}

/// `/api/moon/phases`.
class NewMoonsModel {
  final List<NewMoonModel> newMoons;

  const NewMoonsModel(this.newMoons);

  factory NewMoonsModel.fromJson(Map<String, dynamic> json) => NewMoonsModel([
    for (final newMoon in json.objects('new_moons'))
      NewMoonModel.fromJson(newMoon),
  ]);
}
