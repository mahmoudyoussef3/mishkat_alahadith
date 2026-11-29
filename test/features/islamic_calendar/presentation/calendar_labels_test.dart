import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/entities/hijri_date.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/entities/moon.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/presentation/ui/calendar_labels.dart';

void main() {
  group('moon phase in Arabic', () {
    const names = {
      MoonPhase.newMoon: 'المحاق',
      MoonPhase.waxingCrescent: 'هلال متزايد',
      MoonPhase.firstQuarter: 'التربيع الأول',
      MoonPhase.waxingGibbous: 'أحدب متزايد',
      MoonPhase.fullMoon: 'البدر',
      MoonPhase.waningGibbous: 'أحدب متناقص',
      MoonPhase.lastQuarter: 'التربيع الأخير',
      MoonPhase.waningCrescent: 'هلال متناقص',
    };

    for (final MapEntry(key: phase, value: arabic) in names.entries) {
      test('names ${phase.name} «$arabic»', () {
        expect(arabicMoonPhase(phase), arabic);
      });
    }

    test('has no name for an unknown phase', () {
      expect(arabicMoonPhase(MoonPhase.unknown), isNull);
    });
  });

  group('event names in Arabic', () {
    const names = {
      'Islamic New Year': 'رأس السنة الهجرية',
      'Day of Ashura': 'يوم عاشوراء',
      'Mawlid an-Nabi': 'المولد النبوي',
      "Isra and Mi'raj": 'الإسراء والمعراج',
      "Mid-Sha'ban": 'ليلة النصف من شعبان',
      'Start of Ramadan': 'بداية شهر رمضان',
      'Laylat al-Qadr window begins': 'بدء تحرّي ليلة القدر',
      'Laylat al-Qadr': 'ليلة القدر',
      'Eid al-Fitr': 'عيد الفطر',
      'Hajj begins': 'بداية الحج (يوم التروية)',
      'Day of Arafah': 'يوم عرفة',
      'Eid al-Adha': 'عيد الأضحى',
    };

    for (final MapEntry(key: english, value: arabic) in names.entries) {
      test('translates "$english"', () {
        expect(arabicEventName(english), arabic);
      });
    }

    test('reads a name whatever its case and punctuation', () {
      expect(arabicEventName('EID AL ADHA'), 'عيد الأضحى');
    });

    test('leaves an unknown event to its English name', () {
      expect(arabicEventName('Battle of Badr'), isNull);
    });
  });

  group('days remaining', () {
    test('today', () => expect(formatDaysRemaining(0), 'اليوم'));

    test('tomorrow', () => expect(formatDaysRemaining(1), 'غداً'));

    test('two days', () => expect(formatDaysRemaining(2), 'بعد يومين'));

    test('a few days', () => expect(formatDaysRemaining(5), 'بعد ٥ أيام'));

    test('many days', () => expect(formatDaysRemaining(38), 'بعد ٣٨ يوماً'));

    test('the badge splits the number from its word', () {
      final parts = countdownParts(38);

      expect(parts.value, '٣٨');
      expect(parts.unit, 'يوماً');
    });

    test('the badge says today in a word', () {
      expect(countdownParts(0), (value: 'اليوم', unit: ''));
    });
  });

  group('dates', () {
    test('writes a Hijri date with Arabic digits and the era', () {
      const date = HijriDate(
        year: 1448,
        month: 6,
        day: 18,
        monthNameArabic: 'جمادى الآخرة',
      );

      expect(formatHijriArabic(date), '١٨ جمادى الآخرة ١٤٤٨ هـ');
    });

    test('names the month itself when the answer had no Arabic name', () {
      const date = HijriDate(year: 1448, month: 9, day: 1);

      expect(formatHijriArabic(date, withEra: false), '١ رمضان ١٤٤٨');
    });

    test('writes a Gregorian date with its weekday', () {
      expect(
        formatGregorianArabic(DateTime.utc(2026, 11, 28)),
        'السبت، ٢٨ نوفمبر ٢٠٢٦',
      );
    });

    test('writes a UTC clock time', () {
      expect(
        formatUtcClock(DateTime.utc(2026, 12, 9, 0, 51)),
        '٠٠:٥١ بتوقيت غرينتش',
      );
    });

    test('writes month lengths', () {
      expect(formatDayCount(29), '٢٩ يوماً');
      expect(formatDayCount(355), '٣٥٥ يوماً');
    });
  });

  group('numbers', () {
    test('a percentage with an Arabic decimal point', () {
      expect(formatPercent(84.7), '٨٤٫٧٪');
    });

    test('a whole percentage without decimals', () {
      expect(formatPercent(100), '١٠٠٪');
    });

    test('rounds to one place', () {
      expect(formatArabicDecimal(18.67), '١٨٫٧');
    });
  });
}
