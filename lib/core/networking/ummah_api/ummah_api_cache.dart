import 'dart:convert';
import 'dart:developer';

import 'package:hive_flutter/hive_flutter.dart';

/// UmmahAPI answers kept on the device, so what was read once still opens
/// offline, and fixed data (the surahs, a tafsir passage) is not fetched
/// again on every visit.
///
/// Kept in a Hive lazy box rather than SharedPreferences: a surah with its
/// translation runs to hundreds of kilobytes, and SharedPreferences is read
/// whole into memory at launch. The box holds at most [maxEntries] answers
/// and [maxChars] characters, the least recently saved going first.
class UmmahApiCache {
  static const String boxName = 'ummah_api_cache';
  static const String indexBoxName = 'ummah_api_cache_index';
  static const int maxEntries = 800;
  static const int maxChars = 30000000;

  final Future<LazyBox<String>> Function() _openBox;
  final Future<Box<String>> Function() _openIndex;
  final DateTime Function() _now;

  Future<LazyBox<String>>? _box;
  Future<Box<String>>? _index;

  UmmahApiCache({
    Future<LazyBox<String>> Function()? openBox,
    Future<Box<String>> Function()? openIndex,
    DateTime Function()? now,
  }) : _openBox = openBox ?? (() => Hive.openLazyBox<String>(boxName)),
       _openIndex = openIndex ?? (() => Hive.openBox<String>(indexBoxName)),
       _now = now ?? DateTime.now;

  Future<LazyBox<String>> get _entries => _box ??= _openBox();
  Future<Box<String>> get _sizes => _index ??= _openIndex();

  /// The answer kept under [key] and when it was saved; null when there is
  /// none or it cannot be read.
  Future<({Map<String, dynamic> data, DateTime savedAt})?> read(
    String key,
  ) async {
    try {
      final raw = await (await _entries).get(key);
      if (raw == null) return null;
      return switch (jsonDecode(raw)) {
        {'savedAt': final int savedAt, 'data': final Map<String, dynamic> data}
            => (data: data, savedAt: DateTime.fromMillisecondsSinceEpoch(savedAt)),
        _ => null,
      };
    } catch (error, stackTrace) {
      log('UmmahAPI cache read failed', error: error, stackTrace: stackTrace);
      return null;
    }
  }

  /// Keeps [data] under [key], evicting the oldest answers past the bounds.
  /// A failure to save is logged and swallowed: the answer was still read.
  Future<void> write(String key, Map<String, dynamic> data) async {
    try {
      final raw = jsonEncode({
        'savedAt': _now().millisecondsSinceEpoch,
        'data': data,
      });
      final entries = await _entries;
      final sizes = await _sizes;
      await entries.put(key, raw);
      // Re-inserted so the index keeps saving order, newest last.
      await sizes.delete(key);
      await sizes.put(key, '${raw.length}');
      await _evict(entries, sizes, keep: key);
    } catch (error, stackTrace) {
      log('UmmahAPI cache write failed', error: error, stackTrace: stackTrace);
    }
  }

  Future<void> _evict(
    LazyBox<String> entries,
    Box<String> sizes, {
    required String keep,
  }) async {
    var total = 0;
    for (final value in sizes.values) {
      total += int.tryParse(value) ?? 0;
    }
    final keys = sizes.keys.cast<String>().toList();
    var count = keys.length;
    for (final key in keys) {
      if (count <= maxEntries && total <= maxChars) break;
      if (key == keep) continue;
      total -= int.tryParse(sizes.get(key) ?? '') ?? 0;
      count--;
      await sizes.delete(key);
      await entries.delete(key);
    }
  }
}
