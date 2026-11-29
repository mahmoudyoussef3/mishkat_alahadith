import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_text_fold.dart';

import '../entities/hub_catalog.dart';

/// [surahs] whose Arabic or English name, meaning or number matches
/// [filter], ignoring harakat, letter variants and digit script.
List<HubSurah> filterSurahs(List<HubSurah> surahs, String filter) {
  final query = filter.trim();
  if (query.isEmpty) return surahs;
  final number = int.tryParse(toWesternDigits(query));
  final folded = ArabicTextFold.foldSpelling(query.toLowerCase());
  return [
    for (final surah in surahs)
      if (surah.number == number ||
          ArabicTextFold.foldSpelling(surah.nameArabic).contains(folded) ||
          surah.nameEnglish.toLowerCase().contains(folded) ||
          surah.nameTranslation.toLowerCase().contains(folded))
        surah,
  ];
}
