import 'package:intl/intl.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/prayer/prayer_defaults.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/prayer_slot.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/qibla_direction.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/ramadan_timetable.dart';

/// The Arabic words and number formats of the timetable screens.
abstract final class TimetableLabels {
  static const String unnamedLocation = 'موقعك المحفوظ';

  static String slot(PrayerSlot slot) => switch (slot) {
    PrayerSlot.imsak => 'إمساك',
    PrayerSlot.fajr => PrayerNames.fajr,
    PrayerSlot.sunrise => PrayerNames.sunrise,
    PrayerSlot.dhuhr => PrayerNames.dhuhr,
    PrayerSlot.asr => PrayerNames.asr,
    PrayerSlot.maghrib => PrayerNames.maghrib,
    PrayerSlot.isha => PrayerNames.isha,
  };

  static String compassPoint(CompassPoint point) => switch (point) {
    CompassPoint.north => 'الشمال',
    CompassPoint.northEast => 'الشمال الشرقي',
    CompassPoint.east => 'الشرق',
    CompassPoint.southEast => 'الجنوب الشرقي',
    CompassPoint.south => 'الجنوب',
    CompassPoint.southWest => 'الجنوب الغربي',
    CompassPoint.west => 'الغرب',
    CompassPoint.northWest => 'الشمال الغربي',
  };

  static String third(RamadanThird third) => switch (third) {
    RamadanThird.mercy => 'العشر الأوائل: الرحمة',
    RamadanThird.forgiveness => 'العشر الأواسط: المغفرة',
    RamadanThird.salvation => 'العشر الأواخر: العتق من النار',
  };

  static String madhab(String key) => switch (key) {
    'Shafi' => 'الشافعي',
    'Hanafi' => 'الحنفي',
    'Maliki' => 'المالكي',
    'Hanbali' => 'الحنبلي',
    'Jafari' => 'الجعفري',
    _ => key,
  };

  /// Null is the server's default rule.
  static String highLatitudeRule(String? rule) => switch (rule) {
    null => 'الافتراضي',
    'recommended' => 'الموصى به',
    'MiddleOfNight' => 'منتصف الليل',
    'SeventhOfNight' => 'سُبع الليل',
    'TwilightAngle' => 'زاوية الشفق',
    _ => rule,
  };

  /// The Arabic name of a calculation method, or [fallback] (the API's
  /// English name) for one not known here.
  static String method(String key, {String? fallback}) =>
      _methods[key] ?? fallback ?? key;

  static const Map<String, String> _methods = {
    'MuslimWorldLeague': 'رابطة العالم الإسلامي',
    'Egyptian': 'الهيئة المصرية العامة للمساحة',
    'Karachi': 'جامعة العلوم الإسلامية بكراتشي',
    'UmmAlQura': 'جامعة أم القرى بمكة المكرمة',
    'Dubai': 'دبي',
    'MoonsightingCommittee': 'لجنة رؤية الهلال العالمية',
    'NorthAmerica': 'الجمعية الإسلامية لأمريكا الشمالية',
    'ISNA': 'الجمعية الإسلامية لأمريكا الشمالية (إسنا)',
    'Kuwait': 'الكويت',
    'Qatar': 'قطر',
    'Singapore': 'سنغافورة',
    'Turkey': 'رئاسة الشؤون الدينية التركية',
    'Diyanet': 'ديانت (تركيا)',
    'Tehran': 'معهد الجيوفيزياء بجامعة طهران',
    'JAKIM': 'إدارة التنمية الإسلامية الماليزية',
    'UOIF': 'اتحاد المنظمات الإسلامية في فرنسا',
    'Gulf': 'منطقة الخليج',
    'Algeria': 'وزارة الشؤون الدينية الجزائرية',
    'Tunisia': 'وزارة الشؤون الدينية التونسية',
    'Morocco': 'وزارة الأوقاف المغربية',
    'Jordan': 'وزارة الأوقاف الأردنية',
    'Palestine': 'وزارة الأوقاف الفلسطينية',
    'Jafari': 'المذهب الجعفري (قم)',
  };

  /// "٤:٥٩ ص"; without [withPeriod] "٤:٥٩", for tables whose columns tell
  /// morning from evening.
  static String clock(PrayerClock clock, {bool withPeriod = true}) {
    final hour = clock.hour % 12 == 0 ? 12 : clock.hour % 12;
    final minute = clock.minute.toString().padLeft(2, '0');
    final period = clock.hour < 12 ? 'ص' : 'م';
    return toArabicDigits(withPeriod ? '$hour:$minute $period' : '$hour:$minute');
  }

  /// "٠٢:١٥:٠٩".
  static String countdown(Duration remaining) {
    final seconds = remaining.inSeconds.clamp(0, 99 * 3600);
    String two(int value) => value.toString().padLeft(2, '0');
    return toArabicDigits(
      '${two(seconds ~/ 3600)}:${two(seconds % 3600 ~/ 60)}:${two(seconds % 60)}',
    );
  }

  /// "نوفمبر ٢٠٢٦".
  static String month(int year, int month) =>
      '${DateFormat.MMMM('ar').format(DateTime(year, month))} '
      '${toArabicDigits('$year')}';

  /// "١٣٦٫١°".
  static String degrees(double value) =>
      '${toArabicDigits(value.toStringAsFixed(1)).replaceAll('.', '٫')}°';

  /// "١٬٢٨٧ كم".
  static String kilometres(double value) {
    final digits = value.round().toString();
    final grouped = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) grouped.write('٬');
      grouped.write(digits[i]);
    }
    return '${toArabicDigits(grouped.toString())} كم';
  }

  /// "١ رمضان ١٤٤٨": the day of Ramadan is its Hijri day.
  static String ramadanDay(int day, int hijriYear) =>
      toArabicDigits('$day رمضان $hijriYear');

  /// Whether [text] holds Latin letters, to be laid out left to right.
  static bool isLatin(String text) => _latin.hasMatch(text);

  static final RegExp _latin = RegExp('[A-Za-z]');
}
