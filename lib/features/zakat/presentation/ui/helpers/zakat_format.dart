import 'package:intl/intl.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_time_format.dart';

/// How the zakat screens write amounts, weights, rates and times.
abstract final class ZakatFormat {
  /// Arabic-Indic digits with Arabic separators: 1234.5 → «١٬٢٣٤٫٥٠».
  static final NumberFormat _money = NumberFormat.decimalPatternDigits(
    locale: 'ar_EG',
    decimalDigits: 2,
  );
  static final NumberFormat _plain = NumberFormat.decimalPatternDigits(
    locale: 'ar_EG',
    decimalDigits: 0,
  );

  /// «١٬٢٣٤٫٥٠ ج.م».
  static String money(double amount, String currency) =>
      '${_money.format(amount)} ${ZakatCurrencyNames.unit(currency)}';

  /// «٨٥ غرام».
  static String grams(double grams) => '${_plain.format(grams)} غرام';

  /// «2.5%» → «٢٫٥٪».
  static String rate(String rate) =>
      toArabicDigits(rate.replaceAll('.', '٫').replaceAll('%', '٪'));

  /// When prices were taken, in the device's time: «اليوم ١١:٠٠ م».
  static String asOf(DateTime time, {DateTime? now}) =>
      formatArabicDayAndTime(time.toLocal(), now: now ?? DateTime.now());
}

/// Arabic names of the offered currencies.
abstract final class ZakatCurrencyNames {
  static const Map<String, (String name, String unit)> _names = {
    'EGP': ('جنيه مصري', 'ج.م'),
    'SAR': ('ريال سعودي', 'ر.س'),
    'AED': ('درهم إماراتي', 'د.إ'),
    'KWD': ('دينار كويتي', 'د.ك'),
    'QAR': ('ريال قطري', 'ر.ق'),
    'BHD': ('دينار بحريني', 'د.ب'),
    'OMR': ('ريال عماني', 'ر.ع'),
    'JOD': ('دينار أردني', 'د.أ'),
    'MAD': ('درهم مغربي', 'د.م'),
    'DZD': ('دينار جزائري', 'د.ج'),
    'TND': ('دينار تونسي', 'د.ت'),
    'IQD': ('دينار عراقي', 'د.ع'),
    'USD': ('دولار أمريكي', 'دولار'),
    'EUR': ('يورو', 'يورو'),
    'GBP': ('جنيه إسترليني', 'جنيه إسترليني'),
    'TRY': ('ليرة تركية', 'ليرة'),
    'PKR': ('روبية باكستانية', 'روبية'),
    'INR': ('روبية هندية', 'روبية'),
    'BDT': ('تاكا بنغلاديشية', 'تاكا'),
    'IDR': ('روبية إندونيسية', 'روبية'),
    'MYR': ('رينغيت ماليزي', 'رينغيت'),
  };

  /// «جنيه مصري»; the code for one without a name.
  static String name(String code) => _names[code]?.$1 ?? code;

  /// The short unit written after an amount: «ج.م».
  static String unit(String code) => _names[code]?.$2 ?? code;
}
