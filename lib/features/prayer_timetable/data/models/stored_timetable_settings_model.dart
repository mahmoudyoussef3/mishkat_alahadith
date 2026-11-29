/// The timetable settings as kept in SharedPreferences; any may be absent.
class StoredTimetableSettingsModel {
  final String? method;
  final String? madhab;
  final String? highLatitudeRule;

  const StoredTimetableSettingsModel({
    this.method,
    this.madhab,
    this.highLatitudeRule,
  });
}
