import 'dart:io';

import 'package:home_widget/home_widget.dart';

/// The Android "مشكاة اليوم" home screen widget. It shows the prayer times,
/// the daily ayah, the daily hadith, and Quran progress or recitation.
/// Each shared data source asks the Dashboard to redraw after a write.
abstract final class DashboardHomeWidget {
  /// Fully qualified, so it still resolves if a flavour suffixes the
  /// application id.
  static const String qualifiedAndroidName =
      'com.mishkat_almasabih.app.dashboard.DashboardWidgetProvider';

  static Future<void> refresh() async {
    if (!Platform.isAndroid) return;
    await HomeWidget.updateWidget(qualifiedAndroidName: qualifiedAndroidName);
  }
}
