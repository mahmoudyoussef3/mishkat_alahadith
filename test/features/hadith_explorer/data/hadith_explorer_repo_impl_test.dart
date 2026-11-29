import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_fetcher.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/data/repos/hadith_explorer_repo_impl.dart';

import '../../../core/networking/ummah_api/ummah_api_test_doubles.dart';
import '../hadith_explorer_fakes.dart';

void main() {
  late DateTime now;
  late InMemoryUmmahApiCache cache;
  late FakeHadithRemote remote;
  late HadithExplorerRepoImpl repo;

  setUp(() {
    now = DateTime(2026, 11, 28);
    cache = InMemoryUmmahApiCache(now: () => now);
    remote = FakeHadithRemote();
    repo = HadithExplorerRepoImpl(
      remote,
      UmmahApiFetcher(cache, now: () => now),
    );
  });

  group('collections', () {
    test('reads them', () async {
      final result = await repo.getCollections();

      expect(dataOf(result).collections.first, bukhari);
    });

    test('uses the kept list for a week', () async {
      await repo.getCollections();
      now = now.add(const Duration(days: 6));

      await repo.getCollections();

      expect(remote.calls, ['collections']);
    });

    test('asks again after a week', () async {
      await repo.getCollections();
      now = now.add(const Duration(days: 8));

      await repo.getCollections();

      expect(remote.calls, ['collections', 'collections']);
    });

    test('fails offline with nothing kept', () async {
      remote.collectionsAnswer = offlineError();

      final result = await repo.getCollections();

      expect(failureOf(result), isA<NetworkFailure>());
    });
  });

  group('random', () {
    test('asks for the collection chosen', () async {
      final result = await repo.getRandomHadith(collection: 'bukhari');

      expect(dataOf(result).id, 'bukhari-4310');
      expect(remote.calls, ['random:bukhari']);
    });

    test('is never kept', () async {
      await repo.getRandomHadith();

      expect(cache.entries, isEmpty);
    });

    test('fails offline even after a pick', () async {
      await repo.getRandomHadith();
      remote.randomAnswer = offlineError();

      final result = await repo.getRandomHadith();

      expect(failureOf(result), isA<NetworkFailure>());
    });
  });

  group('search', () {
    Future<void> search() =>
        repo.searchHadiths(query: 'intention', collection: null, limit: 25);

    test('reads the matches', () async {
      final result = await repo.searchHadiths(
        query: 'intention',
        collection: 'bukhari',
        limit: 25,
      );

      expect(dataOf(result).totalFound, 2);
      expect(remote.calls, ['search:intention:bukhari:25']);
    });

    test('asks again for a query searched before', () async {
      await search();

      await search();

      expect(remote.calls, hasLength(2));
    });

    test('serves the last answer for the query offline', () async {
      await search();
      remote.searchAnswer = offlineError();

      final result = await repo.searchHadiths(
        query: 'intention',
        collection: null,
        limit: 25,
      );

      expect(dataOf(result).hadiths, hasLength(2));
    });

    test('keeps a query typed in another script under an ASCII key', () async {
      await repo.searchHadiths(query: 'صلاة', collection: null, limit: 25);

      final key = cache.entries.keys.single;
      expect(key.codeUnits.every((unit) => unit < 128), isTrue);
    });

    test('does not keep a query too long to name', () async {
      await repo.searchHadiths(query: 'ص' * 40, collection: null, limit: 25);

      expect(cache.entries, isEmpty);
    });
  });

  group('collection page', () {
    test('reads the page asked for', () async {
      final result = await repo.getCollectionPage(
        collection: 'nawawi',
        page: 1,
        limit: 30,
      );

      expect(dataOf(result).hadiths, hasLength(2));
      expect(remote.calls, ['page:nawawi:1:30']);
    });

    test('uses a kept page within a month', () async {
      await repo.getCollectionPage(collection: 'nawawi', page: 1, limit: 30);
      now = now.add(const Duration(days: 29));

      await repo.getCollectionPage(collection: 'nawawi', page: 1, limit: 30);

      expect(remote.calls, hasLength(1));
    });

    test('keeps each page apart', () async {
      await repo.getCollectionPage(collection: 'nawawi', page: 1, limit: 30);

      await repo.getCollectionPage(collection: 'nawawi', page: 2, limit: 30);

      expect(remote.calls, ['page:nawawi:1:30', 'page:nawawi:2:30']);
    });

    test('serves a kept page offline however old', () async {
      await repo.getCollectionPage(collection: 'nawawi', page: 1, limit: 30);
      now = now.add(const Duration(days: 400));
      remote.pageAnswer = offlineError();

      final result = await repo.getCollectionPage(
        collection: 'nawawi',
        page: 1,
        limit: 30,
      );

      expect(dataOf(result).page, 1);
    });
  });

  group('one hadith', () {
    test('reads it', () async {
      final result = await repo.getHadith(collection: 'bukhari', number: '1');

      expect(dataOf(result)?.id, 'bukhari-1');
    });

    test('reads a number the collection does not have as none', () async {
      remote.oneAnswer = statusError(404);

      final result = await repo.getHadith(
        collection: 'bukhari',
        number: '99999',
      );

      expect(dataOf(result), isNull);
    });

    test('passes other refusals on', () async {
      remote.oneAnswer = statusError(500);

      final result = await repo.getHadith(collection: 'bukhari', number: '1');

      expect(failureOf(result), isA<ServerFailure>());
    });

    test('serves a kept hadith offline', () async {
      await repo.getHadith(collection: 'bukhari', number: '1');
      now = now.add(const Duration(days: 60));
      remote.oneAnswer = offlineError();

      final result = await repo.getHadith(collection: 'bukhari', number: '1');

      expect(dataOf(result)?.number, '1');
    });

    test('uses a kept hadith within a month', () async {
      await repo.getHadith(collection: 'bukhari', number: '1');

      await repo.getHadith(collection: 'bukhari', number: '1');

      expect(remote.calls, ['hadith:bukhari:1']);
    });
  });
}
