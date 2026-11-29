import '../../domain/entities/timetable_context.dart';
import '../models/prayer_query.dart';
import '../models/stored_timetable_settings_model.dart';

extension StoredTimetableSettingsModelMapper on StoredTimetableSettingsModel {
  /// The kept settings; anything missing or unsafe to send falls back to
  /// the default.
  TimetableSettings toEntity() => TimetableSettings(
    method:
        PrayerQuery.isSafeToken(method)
            ? method!
            : TimetableSettings.defaultMethod,
    madhab:
        PrayerQuery.isSafeToken(madhab)
            ? madhab!
            : TimetableSettings.defaultMadhab,
    highLatitudeRule:
        PrayerQuery.isSafeToken(highLatitudeRule) ? highLatitudeRule : null,
  );
}

extension TimetableSettingsToModel on TimetableSettings {
  StoredTimetableSettingsModel toModel() => StoredTimetableSettingsModel(
    method: method,
    madhab: madhab,
    highLatitudeRule: highLatitudeRule,
  );
}
