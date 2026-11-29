import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/usecases/get_hadith_by_number_use_case.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/usecases/get_hadith_collection_page_use_case.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/usecases/get_hadith_collections_use_case.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/usecases/get_random_hadith_use_case.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/usecases/search_hadiths_use_case.dart';

import '../hadith_explorer_fakes.dart';

void main() {
  late FakeHadithRepo repo;

  setUp(() => repo = FakeHadithRepo());

  group('collections', () {
    test('reads them from the repository', () async {
      final result = await GetHadithCollectionsUseCase(repo)();

      expect(dataOf(result).totalHadiths, 36108);
    });
  });

  group('random', () {
    test('picks from the collection asked for', () async {
      await GetRandomHadithUseCase(repo)(collection: 'muslim');

      expect(repo.calls, ['random:muslim']);
    });

    test('picks from all collections without one', () async {
      await GetRandomHadithUseCase(repo)();

      expect(repo.calls, ['random:null']);
    });

    test('fails for an unknown collection without asking', () async {
      final result = await GetRandomHadithUseCase(repo)(collection: 'foo');

      expect(failureOf(result), isA<UnexpectedFailure>());
      expect(repo.calls, isEmpty);
    });
  });

  group('search', () {
    late SearchHadithsUseCase search;

    setUp(() => search = SearchHadithsUseCase(repo));

    test('trims the query and collapses its spaces', () async {
      await search('  fasting   in  ramadan ');

      expect(repo.calls, ['search:fasting in ramadan:null:25']);
    });

    test('finds nothing for a blank query without asking', () async {
      final result = await search('   ');

      expect(dataOf(result).isEmpty, isTrue);
      expect(repo.calls, isEmpty);
    });

    test('holds the limit to 100', () async {
      await search('prayer', limit: 500);

      expect(repo.calls, ['search:prayer:null:100']);
    });

    test('holds the limit to at least 1', () async {
      await search('prayer', limit: 0);

      expect(repo.calls, ['search:prayer:null:1']);
    });

    test('cuts a query longer than 100 characters', () async {
      await search('a' * 150);

      expect(repo.calls.single, 'search:${'a' * 100}:null:25');
    });

    test('cuts a long query without splitting a character', () async {
      await search('${'a' * 99}😀😀');

      expect(repo.calls.single, 'search:${'a' * 99}😀:null:25');
    });

    test('searches the collection asked for', () async {
      await search('prayer', collection: 'nawawi');

      expect(repo.calls, ['search:prayer:nawawi:25']);
    });

    test('fails for an unknown collection without asking', () async {
      final result = await search('prayer', collection: 'foo');

      expect(result, isA<ApiFailure>());
      expect(repo.calls, isEmpty);
    });
  });

  group('collection page', () {
    late GetHadithCollectionPageUseCase getPage;

    setUp(() => getPage = GetHadithCollectionPageUseCase(repo));

    test('reads 30 hadiths to a page by default', () async {
      await getPage('nawawi', page: 2);

      expect(repo.calls, ['page:nawawi:2:30']);
    });

    test('reads page 1 for a page below it', () async {
      await getPage('nawawi', page: 0);

      expect(repo.calls, ['page:nawawi:1:30']);
    });

    test('fails for an unknown collection without asking', () async {
      final result = await getPage('foo', page: 1);

      expect(failureOf(result), isA<UnexpectedFailure>());
      expect(repo.calls, isEmpty);
    });
  });

  group('hadith by number', () {
    late GetHadithByNumberUseCase getHadith;

    setUp(() => getHadith = GetHadithByNumberUseCase(repo));

    test('asks for the number as the service writes it', () async {
      await getHadith(collection: 'tirmidhi', number: '02787.20');

      expect(repo.calls, ['hadith:tirmidhi:2787.2']);
    });

    test(
      'finds none for a text that is not a number, without asking',
      () async {
        final result = await getHadith(collection: 'bukhari', number: 'abc');

        expect(dataOf(result), isNull);
        expect(repo.calls, isEmpty);
      },
    );

    test('finds none for 0, without asking', () async {
      final result = await getHadith(collection: 'bukhari', number: '0');

      expect(dataOf(result), isNull);
      expect(repo.calls, isEmpty);
    });

    test('fails for an unknown collection without asking', () async {
      final result = await getHadith(collection: 'foo', number: '1');

      expect(failureOf(result), isA<UnexpectedFailure>());
      expect(repo.calls, isEmpty);
    });
  });
}
