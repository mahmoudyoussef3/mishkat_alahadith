import 'package:mishkat_almasabih/core/prayer/prayer_location_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/saved_prayer_location_model.dart';

/// The prayer location the user saved on the prayer-times screen, read
/// (never written) from where that screen keeps it.
class TimetableLocationLocalDataSource {
  final Future<SharedPreferences> Function() _prefs;

  TimetableLocationLocalDataSource({Future<SharedPreferences> Function()? prefs})
    : _prefs = prefs ?? SharedPreferences.getInstance;

  /// Null when none is saved or what is saved cannot be read.
  Future<SavedPrayerLocationModel?> read() async {
    final json = PrayerLocationStore.read(await _prefs());
    return json == null ? null : SavedPrayerLocationModel.tryFromJson(json);
  }
}
