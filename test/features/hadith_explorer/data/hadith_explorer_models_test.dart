import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/data/mappers/hadith_explorer_mappers.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/data/models/hadith_collection_model.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/data/models/hadith_page_model.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/data/models/hadith_search_model.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/data/models/ummah_hadith_model.dart';

import '../hadith_explorer_fakes.dart';

void main() {
  group('collections', () {
    test('reads every collection with its names and size', () {
      final overview =
          HadithCollectionsModel.fromJson(collectionsJson()).toEntity();

      expect(overview.collections, hasLength(2));
      expect(overview.collections.first, bukhari);
    });

    test('reads the total and the source', () {
      final overview =
          HadithCollectionsModel.fromJson(collectionsJson()).toEntity();

      expect(overview.totalHadiths, 36108);
      expect(overview.source, 'fawazahmed0/hadith-api (via jsDelivr CDN)');
    });

    test('sums the collections when the total is missing', () {
      final json = collectionsJson()..remove('total_hadiths');

      final model = HadithCollectionsModel.fromJson(json);

      expect(model.totalHadiths, 7580 + 42);
    });

    test('reads a missing size as unknown', () {
      final model = HadithCollectionModel.fromJson(const {'key': 'qudsi'});

      expect(model.totalHadiths, isNull);
    });

    test('falls back to the English name without an Arabic one', () {
      final model = HadithCollectionModel.fromJson(const {
        'key': 'qudsi',
        'name': '40 Hadith Qudsi',
      });

      expect(model.arabicName, '40 Hadith Qudsi');
    });

    test('refuses a collection without a key', () {
      expect(
        () => HadithCollectionModel.fromJson(const {'name': 'x'}),
        throwsFormatException,
      );
    });
  });

  group('hadith', () {
    test('reads a whole-numbered hadith with its grade', () {
      final hadith = UmmahHadithModel.fromJson(oneJson()).toEntity();

      expect(hadith.id, 'bukhari-1');
      expect(hadith.number, '1');
      expect(hadith.collectionName, 'Sahih al-Bukhari');
      expect(hadith.grade, 'Sahih');
    });

    test('keeps a decimal number as written', () {
      final hadith = UmmahHadithModel.fromJson(decimalJson()).toEntity();

      expect(hadith.number, '2787.2');
    });

    test('reads a missing Arabic text and grade as null', () {
      final hadith = UmmahHadithModel.fromJson(decimalJson()).toEntity();

      expect(hadith.arabic, isNull);
      expect(hadith.grade, isNull);
      expect(hadith.english, 'Another chain of narration similar in meaning');
    });

    test('reads a blank text as null', () {
      final hadith = UmmahHadithModel.fromJson({...oneJson(), 'english': ' '});

      expect(hadith.english, isNull);
    });

    test('writes a number sent as 7.0 as 7', () {
      expect(UmmahHadithModel.numberOf(7.0), '7');
    });

    test('names the hadith by collection and number without an id', () {
      final hadith = UmmahHadithModel.fromJson(oneJson()..remove('id'));

      expect(hadith.id, 'bukhari-1');
    });

    test('refuses a hadith without a number', () {
      expect(
        () => UmmahHadithModel.fromJson(oneJson()..remove('hadithnumber')),
        throwsFormatException,
      );
    });
  });

  group('page', () {
    test('reads the page, its bounds and its hadiths', () {
      final page = HadithPageModel.fromJson(browseJson()).toEntity();

      expect(page.collection, 'nawawi');
      expect(page.page, 1);
      expect(page.total, 42);
      expect(page.totalPages, 21);
      expect(page.hadiths.map((h) => h.number), ['1', '2']);
    });

    test('has more pages before the last', () {
      final page = HadithPageModel.fromJson(browseJson()).toEntity();

      expect(page.hasMore, isTrue);
    });

    test('has none after the last', () {
      final page =
          HadithPageModel.fromJson(
            browseJson(page: 21, totalPages: 21),
          ).toEntity();

      expect(page.hasMore, isFalse);
    });

    test('takes a page without a number for the one asked for', () {
      final page = HadithPageModel.fromJson(
        browseJson(page: 2)..remove('page'),
        requestedPage: 2,
      );

      expect(page.page, 2);
    });

    test('reads a missing total as unknown', () {
      final page = HadithPageModel.fromJson(browseJson()..remove('total'));

      expect(page.total, isNull);
    });

    test('takes a full page without counts to have one after it', () {
      final page =
          HadithPageModel.fromJson(
            browseJson()
              ..remove('total')
              ..remove('total_pages'),
          ).toEntity();

      expect(page.hasMore, isTrue);
    });

    test('an empty page past the end has none after it', () {
      final page =
          HadithPageModel.fromJson({
            ...browseJson(page: 999, totalPages: 253),
            'hadiths': const [],
          }).toEntity();

      expect(page.hasMore, isFalse);
    });
  });

  group('search', () {
    test('reads the query, the count and the hadiths', () {
      final result = HadithSearchModel.fromJson(searchJson()).toEntity();

      expect(result.query, 'intention');
      expect(result.collection, isNull);
      expect(result.totalFound, 2);
      expect(result.hadiths.map((h) => h.id), ['bukhari-1', 'bukhari-26']);
    });

    test('reads an answer with no hadiths as empty', () {
      final result =
          HadithSearchModel.fromJson(const {
            'query': 'zzzzqqq',
            'collection': null,
            'limit': 25,
            'total_found': 0,
            'hadiths': [],
          }).toEntity();

      expect(result.isEmpty, isTrue);
    });
  });
}
