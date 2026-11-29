import 'package:flutter/material.dart';
import 'package:mishkat_almasabih/core/theming/app_palette.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/entities/islamic_name.dart';

/// Arabic labels and theme tints for what the API sends in English.
abstract final class NameLabels {
  static String gender(NameGender gender) => switch (gender) {
    NameGender.male => 'ذكر',
    NameGender.female => 'أنثى',
    NameGender.unisex => 'للجنسين',
  };

  /// Background and foreground of a gender badge.
  static (Color, Color) genderColors(NameGender gender, AppPalette palette) =>
      switch (gender) {
        NameGender.male => (palette.primarySoft, palette.purpleText),
        NameGender.female => (palette.goldSoft, palette.goldInk),
        NameGender.unisex => (palette.successSoft, palette.success),
      };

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
