import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/features/duas/data/mappers/dua_mappers.dart';
import 'package:mishkat_almasabih/features/duas/data/models/dua_category_duas_model.dart';
import 'package:mishkat_almasabih/features/duas/data/models/dua_category_model.dart';
import 'package:mishkat_almasabih/features/duas/data/models/dua_collection_model.dart';
import 'package:mishkat_almasabih/features/duas/data/models/dua_detail_model.dart';
import 'package:mishkat_almasabih/features/duas/data/models/dua_model.dart';
import 'package:mishkat_almasabih/features/duas/data/models/dua_search_results_model.dart';

void main() {
  // Trimmed from GET /api/duas/random.
  final random = <String, dynamic>{
    'id': 57,
    'category': 'prayer',
    'title': 'Dua Before Salam (After Tashahud)',
    'arabic': 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنْ عَذَابِ الْقَبْرِ',
    'transliteration': "Allahumma inni a'udhu bika min 'adhabil-qabri",
    'translation': 'O Allah, I seek refuge in You from the punishment of the grave.',
    'source': 'Sahih Al-Bukhari 2:102, Sahih Muslim 1:590',
    'repeat': 1,
    'reference': 'Sahih al-Bukhari 1377, Sahih Muslim 588',
    'authenticity_note': null,
    'same_as': null,
    'category_info': {
      'id': 'prayer',
      'name': 'During Prayer',
      'description': 'Supplications said during salah',
    },
    'total_duas': 127,
  };

  group('DuaModel', () {
    test('reads every field of a dua', () {
      final dua = DuaModel.fromJson(random).toEntity();

      expect(dua.id, 57);
      expect(dua.categoryId, 'prayer');
      expect(dua.title, 'Dua Before Salam (After Tashahud)');
      expect(dua.arabic, startsWith('اللَّهُمَّ'));
      expect(dua.transliteration, startsWith('Allahumma'));
      expect(dua.translation, startsWith('O Allah'));
      expect(dua.source, 'Sahih Al-Bukhari 2:102, Sahih Muslim 1:590');
      expect(dua.repeat, 1);
      expect(dua.reference, 'Sahih al-Bukhari 1377, Sahih Muslim 588');
      expect(dua.authenticityNote, isNull);
      expect(dua.sameAs, isNull);
    });

    test('reads the authenticity note and the dua it repeats', () {
      final dua =
          DuaModel.fromJson({
            ...random,
            'id': 65,
            'reference': null,
            'authenticity_note': 'Mursal narration. Graded weak by al-Albani.',
            'same_as': 29,
          }).toEntity();

      expect(dua.reference, isNull);
      expect(dua.authenticityNote, 'Mursal narration. Graded weak by al-Albani.');
      expect(dua.sameAs, 29);
    });

    test('reads a blank optional text as none', () {
      final dua = DuaModel.fromJson({...random, 'reference': '  '}).toEntity();

      expect(dua.reference, isNull);
    });

    test('reads a missing or zero repeat as once', () {
      final missing = Map<String, dynamic>.of(random)..remove('repeat');

      expect(DuaModel.fromJson(missing).repeat, 1);
      expect(DuaModel.fromJson({...random, 'repeat': 0}).repeat, 1);
    });

    test('refuses a dua without its Arabic text', () {
      final broken = Map<String, dynamic>.of(random)..remove('arabic');

      expect(() => DuaModel.fromJson(broken), throwsFormatException);
    });
  });

  test('DuaDetailModel reads the dua with its category', () {
    final detail = DuaDetailModel.fromJson(random).toEntity();

    expect(detail.dua.id, 57);
    expect(detail.category.id, 'prayer');
    expect(detail.category.name, 'During Prayer');
    expect(detail.category.count, isNull);
    expect(detail.totalDuas, 127);
  });

  test('DuaDetailModel falls back to the dua category without category_info', () {
    final bare = Map<String, dynamic>.of(random)..remove('category_info');

    final detail = DuaDetailModel.fromJson(bare).toEntity();

    expect(detail.category.id, 'prayer');
    expect(detail.category.name, 'prayer');
  });

  test('DuaCategoryModel reads a listed category with its count', () {
    final category =
        DuaCategoryModel.fromJson({
          'id': 'after_prayer',
          'name': 'After Prayer',
          'description': 'Dhikr and supplications after salah',
          'count': 8,
        }).toEntity();

    expect(category.id, 'after_prayer');
    expect(category.name, 'After Prayer');
    expect(category.description, 'Dhikr and supplications after salah');
    expect(category.count, 8);
  });

  test('DuaCollectionModel reads the categories and the duas', () {
    final collection =
        DuaCollectionModel.fromJson({
          'total': 127,
          'categories': [
            {
              'id': 'morning',
              'name': 'Morning Adhkar',
              'description': 'Supplications for the morning',
              'count': 7,
            },
          ],
          'duas': [
            {...random, 'id': 1, 'category': 'morning'},
            'not a dua',
          ],
        }).toEntity();

    expect(collection.total, 127);
    expect(collection.categories.single.count, 7);
    expect(collection.duas.single.id, 1);
  });

  test('DuaCategoryDuasModel gives the category its total', () {
    final category =
        DuaCategoryDuasModel.fromJson({
          'category': {
            'id': 'morning',
            'name': 'Morning Adhkar',
            'description': 'Supplications for the morning',
          },
          'total': 7,
          'duas': [
            {...random, 'id': 1, 'category': 'morning'},
          ],
        }).toEntity();

    expect(category.category.count, 7);
    expect(category.total, 7);
    expect(category.duas.single.id, 1);
  });

  test('DuaSearchResultsModel reads the query and the results', () {
    final results =
        DuaSearchResultsModel.fromJson({
          'query': 'sleep',
          'results_count': 1,
          'results': [
            {...random, 'id': 14, 'category': 'sleep'},
          ],
        }).toEntity();

    expect(results.query, 'sleep');
    expect(results.duas.single.id, 14);
  });
}
