import 'package:mishkat_almasabih/core/helpers/arabic_plurals.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_time_format.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/entities/asma_name.dart';

/// "اسم" after a number: "١٥ اسماً".
const ArabicNoun asmaNameNoun = ArabicNoun(
  singular: 'اسم',
  dual: 'اسمان',
  plural: 'أسماء',
  accusative: 'اسماً',
);

/// The hadith on the 99 names in its Arabic wording (al-Bukhari 2736,
/// Muslim 2677), shown above the service's English rendering of it.
const String asmaHadithArabic =
    'إنّ لله تسعةً وتسعين اسماً، مائةً إلا واحداً، من أحصاها دخل الجنة';

/// The Arabic name of weekday [day], 1 (Monday) to 7 (Sunday).
String asmaWeekdayName(int day) =>
    // 1 January 2024 fell on a Monday, so day d of that week is weekday d.
    arabicWeekday(DateTime(2024, 1, day.clamp(1, 7)));

/// [name] as text to copy or share.
String asmaShareText(AsmaName name) => [
  name.arabic,
  [
    name.transliteration,
    name.english,
  ].where((part) => part.isNotEmpty).join(' — '),
  if (name.meaning.isNotEmpty) name.meaning,
].where((part) => part.isNotEmpty).join('\n\n');
