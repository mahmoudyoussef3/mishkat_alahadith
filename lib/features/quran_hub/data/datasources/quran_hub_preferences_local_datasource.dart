import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// The hub's preferences as small JSON documents in SharedPreferences.
class QuranHubPreferencesLocalDataSource {
  static const String listenKey = 'quran_hub_listen_preferences';
  static const String readingKey = 'quran_hub_reading_preferences';

  final Future<SharedPreferences> Function() _prefs;

  QuranHubPreferencesLocalDataSource({
    Future<SharedPreferences> Function()? prefs,
  }) : _prefs = prefs ?? SharedPreferences.getInstance;

  Future<Map<String, dynamic>?> read(String key) async {
    final raw = (await _prefs()).getString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException {
      return null;
    }
  }

  Future<void> write(String key, Map<String, dynamic> json) async {
    final saved = await (await _prefs()).setString(key, jsonEncode(json));
    if (!saved) throw StateError('Could not save $key');
  }
}
