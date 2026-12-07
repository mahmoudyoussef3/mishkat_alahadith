final _surahPrefix = RegExp(
  r'^(?:س[\u064B-\u065F]*و[\u064B-\u065F]*ر[\u064B-\u065F]*[ةه][\u064B-\u065F]*\s+)+',
);

/// Returns the name alone for labels that supply their own «سورة».
String bareArabicSurahName(String name) =>
    name.trimLeft().replaceFirst(_surahPrefix, '');
