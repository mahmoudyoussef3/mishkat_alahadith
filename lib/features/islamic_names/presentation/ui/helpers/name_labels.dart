import 'package:flutter/material.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_plurals.dart';
import 'package:mishkat_almasabih/core/theming/app_palette.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/entities/islamic_name.dart';

/// "اسم" after a number: "٧ أسماء", "١٢٠ اسماً".
const ArabicNoun nameNoun = ArabicNoun(
  singular: 'اسم',
  dual: 'اسمان',
  plural: 'أسماء',
  accusative: 'اسماً',
);

/// "نتيجة" after a number: "٣ نتائج", "٢٠ نتيجةً".
const ArabicNoun resultNoun = ArabicNoun(
  singular: 'نتيجة',
  dual: 'نتيجتان',
  plural: 'نتائج',
  accusative: 'نتيجةً',
);

/// Arabic labels and badge colours for what the API sends in English.
abstract final class NameLabels {
  static String gender(NameGender gender) => switch (gender) {
    NameGender.male => 'ذكر',
    NameGender.female => 'أنثى',
    NameGender.unisex => 'للجنسين',
  };

  /// Background and foreground of a gender badge. The same for every
  /// gender: the word and the icon tell them apart, not a colour.
  static (Color, Color) genderColors(NameGender gender, AppPalette palette) => (
    palette.primarySoft,
    palette.purpleText,
  );

  static const Map<String, String> _origins = {
    'arabic': 'عربي',
    'hebrew': 'عبري',
    'persian': 'فارسي',
    'aramaic': 'آرامي',
    'urdu': 'أردي',
    'turkish': 'تركي',
  };

  /// «Arabic» → «عربي»; an origin without a label is shown as sent.
  static String originPart(String origin) =>
      _origins[origin.trim().toLowerCase()] ?? origin.trim();

  /// «Hebrew/Arabic» → «عبري / عربي».
  static String origin(IslamicName name) =>
      name.originParts.map(originPart).join(' / ');

  /// The text copied or shared for [name].
  static String shareText(IslamicName name) {
    final root = name.root;
    final note = name.note;
    return [
      '${name.arabic} (${name.name})',
      'المعنى: ${name.meaning}',
      'الأصل: ${origin(name)}',
      if (root != null) 'الجذر: $root',
      if (note != null) note,
    ].join('\n');
  }
}
