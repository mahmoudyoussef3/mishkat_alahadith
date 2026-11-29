import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/data/mappers/islamic_calendar_mappers.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/data/models/calendar_date_models.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/data/models/moon_models.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/entities/moon.dart';

void main() {
  group('moon phase names', () {
    const phases = {
      'New Moon': MoonPhase.newMoon,
      'Waxing Crescent': MoonPhase.waxingCrescent,
      'First Quarter': MoonPhase.firstQuarter,
      'Waxing Gibbous': MoonPhase.waxingGibbous,
      'Full Moon': MoonPhase.fullMoon,
      'Waning Gibbous': MoonPhase.waningGibbous,
      'Last Quarter': MoonPhase.lastQuarter,
      'Waning Crescent': MoonPhase.waningCrescent,
    };

    for (final MapEntry(key: name, value: phase) in phases.entries) {
      test('reads "$name"', () {
        expect(moonPhaseFromApi(name), phase);
      });
    }

    test('ignores case and spacing', () {
      expect(moonPhaseFromApi('waxing_crescent'), MoonPhase.waxingCrescent);
    });

    test('reads "Third Quarter" as the last quarter', () {
      expect(moonPhaseFromApi('Third Quarter'), MoonPhase.lastQuarter);
    });

    test('an unknown name is unknown', () {
      expect(moonPhaseFromApi('Blue Moon'), MoonPhase.unknown);
    });
  });

  group('crescent visibility', () {
    test('reads each grade the service sends', () {
      expect(
        [
          'not_visible',
          'possibly_visible',
          'likely_visible',
          'clearly_visible',
          'full_moon',
          'waning',
        ].map(crescentVisibilityFromApi),
        [
          CrescentVisibility.notVisible,
          CrescentVisibility.possiblyVisible,
          CrescentVisibility.likelyVisible,
          CrescentVisibility.clearlyVisible,
          CrescentVisibility.fullMoon,
          CrescentVisibility.waning,
        ],
      );
    });

    test('an unknown grade is unknown', () {
      expect(crescentVisibilityFromApi('hazy'), CrescentVisibility.unknown);
    });
  });

  group('Hijri month names', () {
    test('reads the spellings of both services', () {
      expect(hijriMonthNumberFromApi("Sha'ban"), 8);
      expect(hijriMonthNumberFromApi('Shaban'), 8);
      expect(hijriMonthNumberFromApi('Dhul Qadah'), 11);
      expect(hijriMonthNumberFromApi("Dhu al-Qi'dah"), 11);
      expect(hijriMonthNumberFromApi('Rabi al-Thani'), 4);
      expect(hijriMonthNumberFromApi("Rabi' al-thani"), 4);
      expect(hijriMonthNumberFromApi('Jumada al-Awwal'), 5);
    });

    test('an unknown name has no number', () {
      expect(hijriMonthNumberFromApi('Thermidor'), isNull);
    });

    test('a new moon with an unknown month name opens the next month', () {
      const model = NewMoonModel(
        lunation: 1,
        date: '2027-02-06',
        timeUtc: '15:56',
        hijri: HijriDateModel(year: 1448, month: 8, day: 29),
        hijriMonthStarting: '???',
      );

      expect(model.toEntity()?.startingMonth, 9);
    });

    test('a new moon without a readable date is dropped', () {
      const model = NewMoonModel(
        lunation: 1,
        date: 'soon',
        hijri: HijriDateModel(year: 1448, month: 8, day: 29),
      );

      expect(model.toEntity(), isNull);
    });

    test('an unreadable conjunction time reads as midnight', () {
      const model = NewMoonModel(
        lunation: 1,
        date: '2027-02-06',
        timeUtc: '25:99',
        hijri: HijriDateModel(year: 1448, month: 8, day: 29),
      );

      expect(model.toEntity()?.conjunctionUtc, DateTime.utc(2027, 2, 6));
    });
  });
}
