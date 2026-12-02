import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/services/widget_tap.dart';

void main() {
  WidgetTap? tap(String screen, [String? payload]) =>
      WidgetTap.tryParse({'screen': screen, 'payload': payload});

  test('each screen a widget opens is known', () {
    expect(tap('prayer_times'), isA<PrayerTimesTap>());
    expect(tap('hadith_of_the_day'), isA<DailyHadithTap>());
    expect(tap('quran_wird'), isA<WirdInsightsTap>());
    expect(tap('quran_continue_reading'), isA<ContinueReadingTap>());
    expect(tap('quran_listen'), isA<QuranListenTap>());
  });

  test("the daily ayah keeps the ayah's payload", () {
    expect(
      tap('daily_ayah', 'daily_ayah:1735:252:13'),
      isA<DailyAyahTap>().having(
        (tap) => tap.payload,
        'payload',
        'daily_ayah:1735:252:13',
      ),
    );
  });

  test('an empty payload is none', () {
    expect(
      tap('daily_ayah', ''),
      isA<DailyAyahTap>().having((tap) => tap.payload, 'payload', isNull),
    );
  });

  test("the player opens the mushaf for the mushaf's recitation", () {
    expect(
      tap('quran_player', 'mushaf'),
      isA<QuranPlayerTap>().having((tap) => tap.fromHub, 'fromHub', isFalse),
    );
    expect(
      tap('quran_player', 'hub'),
      isA<QuranPlayerTap>().having((tap) => tap.fromHub, 'fromHub', isTrue),
    );
  });

  test('a screen this version does not know opens nothing', () {
    expect(tap('qibla'), isNull);
  });

  test('no tap at all opens nothing', () {
    expect(WidgetTap.tryParse(null), isNull);
    expect(WidgetTap.tryParse('prayer_times'), isNull);
  });
}
