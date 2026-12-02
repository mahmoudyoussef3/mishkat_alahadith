import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// The photo addresses last read, with when they were, as one JSON document
/// in SharedPreferences.
class ReciterPhotoLocalDataSource {
  static const String key = 'quran_hub_reciter_photo_urls';

  final Future<SharedPreferences> Function() _prefs;

  ReciterPhotoLocalDataSource({Future<SharedPreferences> Function()? prefs})
    : _prefs = prefs ?? SharedPreferences.getInstance;

  Future<CachedReciterPhotos?> read() async {
    final raw = (await _prefs()).getString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final json = jsonDecode(raw);
      if (json is! Map<String, dynamic>) return null;
      final savedAt = json['saved_at'];
      final urls = json['urls'];
      if (savedAt is! int || urls is! Map) return null;
      return CachedReciterPhotos(
        savedAt: DateTime.fromMillisecondsSinceEpoch(savedAt),
        urls: {
          for (final e in urls.entries)
            if (e.key is String && e.value is String)
              e.key as String: e.value as String,
        },
      );
    } on FormatException {
      return null;
    }
  }

  Future<void> write(Map<String, String> urls, {required DateTime now}) async {
    final saved = await (await _prefs()).setString(
      key,
      jsonEncode({'saved_at': now.millisecondsSinceEpoch, 'urls': urls}),
    );
    if (!saved) throw StateError('Could not save $key');
  }
}

class CachedReciterPhotos {
  final DateTime savedAt;

  /// Wikipedia article title → photo address.
  final Map<String, String> urls;

  const CachedReciterPhotos({required this.savedAt, required this.urls});
}
