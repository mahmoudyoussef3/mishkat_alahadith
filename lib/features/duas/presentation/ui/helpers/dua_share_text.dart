import 'package:mishkat_almasabih/core/helpers/arabic_plurals.dart';
import 'package:mishkat_almasabih/features/duas/domain/entities/dua.dart';

/// [dua] as text to copy or share: Arabic first, then its reading,
/// meaning and source.
String duaShareText(Dua dua) {
  final reference = dua.reference;
  return [
    dua.arabic,
    if (dua.isRepeated) '(${arabicCount(dua.repeat, ArabicNoun.time)})',
    if (dua.transliteration.isNotEmpty) dua.transliteration,
    if (dua.translation.isNotEmpty) dua.translation,
    if (dua.source.isNotEmpty) dua.source,
    if (reference != null && reference != dua.source) reference,
  ].join('\n\n');
}
