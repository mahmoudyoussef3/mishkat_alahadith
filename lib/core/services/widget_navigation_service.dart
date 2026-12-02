import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:mishkat_almasabih/core/di/dependency_injection.dart';
import 'package:mishkat_almasabih/core/notification/daily_ayah_payload.dart';
import 'package:mishkat_almasabih/core/notification/firebase_service/notification_handler.dart';
import 'package:mishkat_almasabih/core/routing/routes.dart';
import 'package:mishkat_almasabih/core/services/widget_tap.dart';
import 'package:mishkat_almasabih/features/hadith_daily/domain/usecases/get_saved_daily_hadith_use_case.dart';

/// Opens the screen a home screen widget's tap asks for.
class WidgetNavigationService {
  static const platform = MethodChannel('com.mishkat_almasabih.app/widget');

  static void initialize() {
    platform.setMethodCallHandler((call) async {
      if (call.method == 'openWidgetScreen') {
        await _open(WidgetTap.tryParse(call.arguments));
      }
    });
    unawaited(_openLaunchTap());
  }

  /// A widget tap that starts the app comes before Dart is running, too
  /// early to be sent here, so the activity keeps it to be collected.
  static Future<void> _openLaunchTap() async {
    try {
      final tap = await platform.invokeMethod<Object?>('takeLaunchWidgetTap');
      await _open(WidgetTap.tryParse(tap));
    } on MissingPluginException {
      // iOS: there are no widgets of the app's own to have been tapped.
    } on PlatformException catch (e) {
      debugPrint('Could not read the widget tap that launched the app: $e');
    }
  }

  static Future<void> _open(WidgetTap? tap) async {
    switch (tap) {
      case null:
        return;
      case PrayerTimesTap():
        await _push(Routes.prayerTimesScreen);
      case DailyHadithTap():
        await _navigateToHadithOfTheDay();
      case DailyAyahTap(:final payload):
        await _openDailyAyah(payload);
      case WirdInsightsTap():
        await _push(Routes.quranWird);
      case ContinueReadingTap():
        await OpenQuranWird().open();
      case QuranListenTap():
        await _push(Routes.quranHub);
      case QuranPlayerTap(fromHub: true):
        await _push(Routes.quranHubPlayer);
      // The mushaf's recitation plays where the reader stopped.
      case QuranPlayerTap(fromHub: false):
        await OpenQuranWird().open();
    }
  }

  static Future<void> _push(String route) async {
    final navigator = await readyNavigator();
    // Not awaited: a push completes only when its screen is closed.
    unawaited(navigator?.pushNamed(route));
  }

  /// [payload] is that of the ayah the widget shows. One that cannot be
  /// read opens the Quran's index rather than nothing.
  static Future<void> _openDailyAyah(String? payload) async {
    final ayah = DailyAyahPayload.tryParse(payload);
    if (ayah != null) return OpenDailyAyah(ayah).open();
    await _push(Routes.quranScreen);
  }

  static Future<void> _navigateToHadithOfTheDay() async {
    final navigator = await readyNavigator();
    if (navigator == null) return;

    try {
      final hadith = await getIt<GetSavedDailyHadithUseCase>()();

      if (hadith != null) {
        unawaited(navigator.pushNamed(Routes.hadithOfTheDay, arguments: hadith));
      } else {
        unawaited(
          navigator.pushNamedAndRemoveUntil(Routes.homeScreen, (route) => false),
        );
      }
    } catch (e) {
      unawaited(
        navigator.pushNamedAndRemoveUntil(Routes.homeScreen, (route) => false),
      );
    }
  }
}
