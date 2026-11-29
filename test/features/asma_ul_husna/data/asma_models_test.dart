import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/data/mappers/asma_mappers.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/data/models/asma_daily_names_model.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/data/models/asma_name_detail_model.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/data/models/asma_name_model.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/data/models/asma_random_name_model.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/data/models/asma_search_results_model.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/data/models/asma_ul_husna_model.dart';

void main() {
  // Trimmed from GET /api/asma-ul-husna/63 and /random.
  const qayyoom = <String, dynamic>{
    'number': 63,
    'arabic': 'القَيُّومُ',
    'transliteration': 'Al-Qayyoom',
    'english': 'The Self-Sustaining',
    'meaning': 'The One who remains and does not end.',
  };

  test('AsmaNameModel reads every field of a name', () {
    final name = AsmaNameModel.fromJson(qayyoom).toEntity();

    expect(name.number, 63);
    expect(name.arabic, 'القَيُّومُ');
    expect(name.transliteration, 'Al-Qayyoom');
    expect(name.english, 'The Self-Sustaining');
    expect(name.meaning, 'The One who remains and does not end.');
  });

  test('AsmaNameModel refuses a name without its number', () {
    final broken = Map<String, dynamic>.of(qayyoom)..remove('number');

    expect(() => AsmaNameModel.fromJson(broken), throwsFormatException);
  });

  test('AsmaUlHusnaModel reads the names, titles and hadith', () {
    final asma =
        AsmaUlHusnaModel.fromJson({
          'names': [qayyoom],
          'total_count': 99,
          'arabic_title': 'أسماء الله الحسنى',
          'english_title': 'The 99 Beautiful Names of Allah',
          'description': 'The 99 names (attributes) of Allah',
          'source': 'Derived from the Quran and authentic Hadith',
          'hadith':
              'Prophet Muhammad (PBUH) said: "Allah has ninety-nine names." '
              '(Bukhari and Muslim)',
        }).toEntity();

    expect(asma.names.single.number, 63);
    expect(asma.arabicTitle, 'أسماء الله الحسنى');
    expect(asma.englishTitle, 'The 99 Beautiful Names of Allah');
    expect(asma.description, 'The 99 names (attributes) of Allah');
    expect(asma.hadith, contains('ninety-nine names'));
  });

  group('AsmaNameDetailModel', () {
    test('reads the name and the total from its position', () {
      final detail =
          AsmaNameDetailModel.fromJson({
            'name': qayyoom,
            'context': {
              'position': '63 of 99',
              'arabic_title': 'أسماء الله الحسنى',
            },
          }).toEntity();

      expect(detail.name.number, 63);
      expect(detail.total, 99);
    });

    test('takes 99 names when the position is missing', () {
      final detail = AsmaNameDetailModel.fromJson({'name': qayyoom}).toEntity();

      expect(detail.total, 99);
    });
  });

  group('AsmaRandomNameModel', () {
    test('reads the name and its dhikr suggestion', () {
      final random =
          AsmaRandomNameModel.fromJson({
            'name': qayyoom,
            'context': {
              'randomly_selected': true,
              'position': '63 of 99',
              'dhikr_suggestion':
                  'Recite "سُبْحَانَ القَيُّومُ" - Glory be to The Self-Sustaining',
            },
          }).toEntity();

      expect(random.name.number, 63);
      expect(random.dhikrSuggestion, startsWith('Recite'));
    });

    test('reads a missing dhikr suggestion as none', () {
      final random = AsmaRandomNameModel.fromJson({'name': qayyoom}).toEntity();

      expect(random.dhikrSuggestion, isNull);
    });
  });

  test('AsmaSearchResultsModel reads the query and the names found', () {
    final results =
        AsmaSearchResultsModel.fromJson({
          'query': 'mercy',
          'results': [qayyoom],
          'count': 1,
          'message': 'Found 1 name(s) matching "mercy"',
        }).toEntity();

    expect(results.query, 'mercy');
    expect(results.names.single.number, 63);
  });

  group('AsmaDailyNamesModel', () {
    test('reads the day, its names and the suggestion', () {
      final daily =
          AsmaDailyNamesModel.fromJson({
            'day_number': 7,
            'day_name': 'Sunday',
            'names': [qayyoom],
            'count': 1,
            'suggestion': 'Recite these 15 names today',
            'weekly_completion': 'Complete all 99 names',
          }, day: 7).toEntity();

      expect(daily.day, 7);
      expect(daily.names.single.number, 63);
      expect(daily.suggestion, 'Recite these 15 names today');
    });

    test('takes the day asked for when the answer has none', () {
      final daily =
          AsmaDailyNamesModel.fromJson({
            'names': [qayyoom],
          }, day: 3).toEntity();

      expect(daily.day, 3);
    });
  });
}
