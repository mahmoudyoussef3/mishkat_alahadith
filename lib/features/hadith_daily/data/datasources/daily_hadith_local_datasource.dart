import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';
import 'package:mishkat_almasabih/core/data/models/new_daily_hadith_model.dart';
import 'package:mishkat_almasabih/core/services/dashboard_home_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/daily_hadith_day_model.dart';

class DailyHadithLocalDataSource {
  static const String _key = "dailyHadith";
  static const String _plannedDaysKey = 'dailyHadithPlannedDays';
  static const String _widgetTextKey = 'hadith_text';
  static const String _widgetAttributionKey = 'hadith_attribution';
  static const String _widgetGradeKey = 'hadith_grade';
  static const String _androidWidgetName = 'HadithWidgetProvider';
  static const String _iOSWidgetName = 'HadithWidget';

  Future<void> saveHadith(NewDailyHadithModel model) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(model.toJson());

    await prefs.setString(_key, jsonString);
    debugPrint("💾 Hadith saved");

    await _updateHomeWidget(model);
  }

  Future<void> _updateHomeWidget(NewDailyHadithModel model) async {
    final hadithText = model.hadeeth;
    if (hadithText == null || hadithText.isEmpty) return;
    try {
      await HomeWidget.saveWidgetData<String>(_widgetTextKey, hadithText);
      // Null clears the key so the widget never shows the previous hadith's
      // attribution or grade.
      await HomeWidget.saveWidgetData<String>(
        _widgetAttributionKey,
        model.attribution,
      );
      await HomeWidget.saveWidgetData<String>(_widgetGradeKey, model.grade);
      await HomeWidget.updateWidget(
        name: _androidWidgetName,
        iOSName: _iOSWidgetName,
      );
      await DashboardHomeWidget.refresh();
      debugPrint('⬆️ Hadith home widget updated');
    } catch (e) {
      debugPrint('❌ Error updating hadith home widget: $e');
    }
  }

  Future<NewDailyHadithModel?> getHadith() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_key);
    if (jsonString == null) return null;

    final Map<String, dynamic> jsonMap = jsonDecode(jsonString);
    return NewDailyHadithModel.fromJson(jsonMap);
  }

  /// The days already given a hadith; empty before the first sync.
  /// Throws when what is saved cannot be read.
  Future<List<DailyHadithDayModel>> getPlannedDays() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_plannedDaysKey);
    if (jsonString == null) return const [];
    return [
      for (final entry in jsonDecode(jsonString) as List)
        DailyHadithDayModel.fromJson(entry as Map<String, dynamic>),
    ];
  }

  Future<void> savePlannedDays(List<DailyHadithDayModel> days) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _plannedDaysKey,
      jsonEncode([for (final day in days) day.toJson()]),
    );
  }
}
