/// A tap on a home screen widget, as the activity passes it on: the screen
/// it opens and what that screen needs. `WidgetScreens.kt` names the
/// screens; the two must stay in step.
sealed class WidgetTap {
  const WidgetTap();

  /// The tap in [arguments] (`{screen, payload}`); null for anything that
  /// is not one this version knows, which then opens nothing.
  static WidgetTap? tryParse(Object? arguments) {
    if (arguments is! Map) return null;
    final payload = switch (arguments['payload']) {
      final String payload when payload.isNotEmpty => payload,
      _ => null,
    };
    return switch (arguments['screen']) {
      'prayer_times' => const PrayerTimesTap(),
      'hadith_of_the_day' => const DailyHadithTap(),
      'daily_ayah' => DailyAyahTap(payload),
      'quran_wird' => const WirdInsightsTap(),
      'quran_continue_reading' => const ContinueReadingTap(),
      'quran_listen' => const QuranListenTap(),
      'quran_player' => QuranPlayerTap(fromHub: payload != 'mushaf'),
      _ => null,
    };
  }
}

final class PrayerTimesTap extends WidgetTap {
  const PrayerTimesTap();
}

final class DailyHadithTap extends WidgetTap {
  const DailyHadithTap();
}

/// The day's ayah; [payload] is a `DailyAyahPayload` in its text form.
final class DailyAyahTap extends WidgetTap {
  final String? payload;

  const DailyAyahTap(this.payload);
}

/// The wird's progress and streaks.
final class WirdInsightsTap extends WidgetTap {
  const WirdInsightsTap();
}

/// The mushaf where the reader last stopped.
final class ContinueReadingTap extends WidgetTap {
  const ContinueReadingTap();
}

/// The Quran hub, to pick a recitation.
final class QuranListenTap extends WidgetTap {
  const QuranListenTap();
}

/// The recitation playing: the hub's player, or the mushaf it plays in.
final class QuranPlayerTap extends WidgetTap {
  final bool fromHub;

  const QuranPlayerTap({required this.fromHub});
}
