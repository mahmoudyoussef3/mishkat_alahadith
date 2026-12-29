import 'dart:convert';
import 'dart:io';

import 'package:home_widget/home_widget.dart';
import 'package:mishkat_almasabih/core/services/dashboard_home_widget.dart';

/// Saves the daily ayahs shown by the Android Dashboard.
class DailyAyahWidgetDataSource {
  /// A JSON list with one entry per day, read by the Android Dashboard.
  static const String entriesKey = 'daily_ayah_entries';

  Future<void> save(List<Map<String, Object>> entries) async {
    if (!Platform.isAndroid) return;
    await HomeWidget.saveWidgetData<String>(entriesKey, jsonEncode(entries));
    await DashboardHomeWidget.refresh();
  }
}
