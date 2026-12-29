import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/wird_day_model.dart';

/// The wird's goals and days on the device. Each day is one small entry of
/// its own, so recording a minute of listening writes a few bytes rather
/// than the whole history.
class WirdProgressLocalDataSource {
  static const String _listeningGoalKey = 'wird_goal_listening_minutes';
  static const String _readingGoalKey = 'wird_goal_reading_pages';
  static const String _dayPrefix = 'wird_day_';
  static final RegExp _dateKey = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  /// Days older than this are not needed for streaks and are dropped.
  static const Duration retention = Duration(days: 400);

  final DateTime Function() _now;
  final _changes = StreamController<void>.broadcast();

  /// The tail of the writes so far; each write waits for the one before.
  Future<void> _writes = Future<void>.value();

  WirdProgressLocalDataSource({DateTime Function()? now})
    : _now = now ?? DateTime.now;

  Stream<void> get changes => _changes.stream;

  Future<({int? listeningMinutes, int? readingPages})> getGoals() async {
    final prefs = await SharedPreferences.getInstance();
    return (
      listeningMinutes: prefs.getInt(_listeningGoalKey),
      readingPages: prefs.getInt(_readingGoalKey),
    );
  }

  Future<void> saveGoals({
    required int listeningMinutes,
    required int readingPages,
  }) => _serially(() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_listeningGoalKey, listeningMinutes);
    await prefs.setInt(_readingGoalKey, readingPages);
  });

  /// Every day on record by its date key («2026-12-01»). Entries that are
  /// damaged are skipped, and days past [retention], or kept under a key that
  /// is not a date, are removed.
  Future<Map<String, WirdDayModel>> getDays() async {
    final prefs = await SharedPreferences.getInstance();
    final oldest = _keyFor(_now().subtract(retention));
    final days = <String, WirdDayModel>{};
    for (final key in prefs.getKeys()) {
      if (!key.startsWith(_dayPrefix)) continue;
      final dateKey = key.substring(_dayPrefix.length);
      // An entry that is not a day, or is too old to matter, is dropped.
      if (!_dateKey.hasMatch(dateKey) || dateKey.compareTo(oldest) < 0) {
        await prefs.remove(key);
        continue;
      }
      final raw = prefs.getString(key);
      if (raw == null) continue;
      try {
        final model = WirdDayModel.tryFromJson(jsonDecode(raw));
        if (model != null) days[dateKey] = model;
      } on FormatException {
        // A damaged day is left out; the next write to it replaces it.
      }
    }
    return days;
  }

  /// Replaces the day at [dateKey] with `change(current)`, [current] being
  /// null when none is on record or it is damaged.
  Future<void> updateDay(
    String dateKey,
    WirdDayModel Function(WirdDayModel? current) change,
  ) => _serially(() async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_dayPrefix$dateKey';
    WirdDayModel? current;
    final raw = prefs.getString(key);
    if (raw != null) {
      try {
        current = WirdDayModel.tryFromJson(jsonDecode(raw));
      } on FormatException {
        current = null;
      }
    }
    await prefs.setString(key, jsonEncode(change(current).toJson()));
  });

  /// Runs [write] after the ones before it, whether they succeeded or not,
  /// and tells listeners once it has succeeded.
  Future<void> _serially(Future<void> Function() write) {
    final run = _writes.catchError((Object _) {}).then((_) => write());
    _writes = run;
    return run.then((_) {
      if (!_changes.isClosed) _changes.add(null);
    });
  }

  static String _keyFor(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
