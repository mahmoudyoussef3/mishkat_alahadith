import 'dart:io';

import 'package:home_widget/home_widget.dart';
import 'package:mishkat_almasabih/core/services/dashboard_home_widget.dart';

/// What only the Android "مشكاة اليوم" widget shows, read by
/// `DashboardSnapshotReader.kt`. iOS has no such widget, so there is nothing
/// to write there.
class DashboardWidgetDataSource {
  static const String wirdKey = 'dashboard_wird';
  static const String nowPlayingKey = 'dashboard_now_playing';

  /// What each key was last set to. The listening time is written every few
  /// seconds while a recitation plays, but the widget shows whole minutes:
  /// the same value is neither written nor drawn twice.
  final Map<String, String?> _shown = {};

  Future<void> saveWird(String json) => _save(wirdKey, json);

  /// Null clears it: nothing plays.
  Future<void> saveNowPlaying(String? json) => _save(nowPlayingKey, json);

  Future<void> _save(String key, String? value) async {
    if (!Platform.isAndroid) return;
    if (_shown.containsKey(key) && _shown[key] == value) return;
    await HomeWidget.saveWidgetData<String>(key, value);
    await DashboardHomeWidget.refresh();
    _shown[key] = value;
  }
}
