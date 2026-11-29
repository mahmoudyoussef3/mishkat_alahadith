import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/entities/ummah_hadith.dart';

import 'hadith_collection_labels.dart';

/// [number] in Arabic-Indic digits with the Arabic decimal mark:
/// `2787.2` → «٢٧٨٧٫٢».
String arabicHadithNumber(String number) =>
    toArabicDigits(number).replaceAll('.', '٫');

/// The hadith as copied or shared: the Arabic, the English, and where it
/// is from. A text the source lacks is left out.
String hadithShareText(UmmahHadith hadith) {
  final reference =
      '${HadithCollectionLabels.shortName(hadith.collection, fallback: hadith.collectionName)}'
      ' (${hadith.collectionName}) — رقم ${arabicHadithNumber(hadith.number)}';
  return [
    if (hadith.arabic case final arabic?) arabic,
    if (hadith.english case final english?) english,
    reference,
  ].join('\n\n');
}
