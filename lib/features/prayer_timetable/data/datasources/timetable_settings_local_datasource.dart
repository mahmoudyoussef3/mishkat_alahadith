import 'package:shared_preferences/shared_preferences.dart';

import '../models/stored_timetable_settings_model.dart';

/// The timetable settings, under keys of their own: the app's prayer
/// notifications keep their settings elsewhere.
class TimetableSettingsLocalDataSource {
  static const String methodKey = 'prayer_timetable_method';
  static const String madhabKey = 'prayer_timetable_madhab';
  static const String highLatitudeRuleKey =
      'prayer_timetable_high_latitude_rule';

  final Future<SharedPreferences> Function() _prefs;

  TimetableSettingsLocalDataSource({
    Future<SharedPreferences> Function()? prefs,
  }) : _prefs = prefs ?? SharedPreferences.getInstance;

  Future<StoredTimetableSettingsModel> read() async {
    final prefs = await _prefs();
    return StoredTimetableSettingsModel(
      method: prefs.getString(methodKey),
      madhab: prefs.getString(madhabKey),
      highLatitudeRule: prefs.getString(highLatitudeRuleKey),
    );
  }

  /// A null high-latitude rule removes the kept one.
  Future<void> save(StoredTimetableSettingsModel settings) async {
    final prefs = await _prefs();
    final method = settings.method;
    final madhab = settings.madhab;
    final rule = settings.highLatitudeRule;
    if (method != null) await prefs.setString(methodKey, method);
    if (madhab != null) await prefs.setString(madhabKey, madhab);
    if (rule == null) {
      await prefs.remove(highLatitudeRuleKey);
    } else {
      await prefs.setString(highLatitudeRuleKey, rule);
    }
  }
}
