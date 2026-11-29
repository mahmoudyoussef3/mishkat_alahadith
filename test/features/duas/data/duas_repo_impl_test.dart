import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_fetcher.dart';
import 'package:mishkat_almasabih/features/duas/data/repos/duas_repo_impl.dart';
import 'package:mishkat_almasabih/features/duas/domain/entities/dua_detail.dart';

import '../../../core/networking/ummah_api/ummah_api_test_doubles.dart';
import '../duas_fakes.dart';

void main() {
  late FakeDuasRemoteDataSource remote;
  late InMemoryUmmahApiCache cache;
  late DuasRepoImpl repo;

  setUp(() {
    remote = FakeDuasRemoteDataSource();
    cache = InMemoryUmmahApiCache();
    repo = DuasRepoImpl(remote, UmmahApiFetcher(cache));
  });

  group('getAllDuas', () {
    test('reads every dua with the categories', () async {
      final result = await repo.getAllDuas();

      final collection = (result as ApiSuccess).data;
      expect(collection.total, 3);
      expect(collection.categories.map((c) => c.id), ['morning', 'sleep']);
      expect(collection.duas.map((d) => d.id), [1, 2, 14]);
    });

    test('is kept and read from the device the next time', () async {
      await repo.getAllDuas();

      await repo.getAllDuas();

      expect(remote.calls, ['all']);
    });

    test('serves the kept copy offline', () async {
      await repo.getAllDuas();
      cache.entries.updateAll(
        (_, entry) => (data: entry.data, savedAt: DateTime(2000)),
      );
      remote.error = offlineError();

      final result = await repo.getAllDuas();

      expect((result as ApiSuccess).data.duas, hasLength(3));
    });

    test('fails offline with nothing kept', () async {
      remote.error = offlineError();

      final result = await repo.getAllDuas();

      expect((result as ApiFailure).failure, isA<NetworkFailure>());
    });
  });

  test('getCategories reads the categories with their counts', () async {
    final result = await repo.getCategories();

    final categories = (result as ApiSuccess).data;
    expect(categories.first.id, 'morning');
    expect(categories.first.count, 7);
  });

  group('getRandomDua', () {
    test('reads the dua with its category', () async {
      final result = await repo.getRandomDua();

      final detail = (result as ApiSuccess<DuaDetail>).data;
      expect(detail.dua.id, 57);
      expect(detail.category.name, 'During Prayer');
      expect(detail.totalDuas, 127);
    });

    test('is never kept', () async {
      await repo.getRandomDua();
      await repo.getRandomDua();

      expect(remote.calls, ['random', 'random']);
      expect(cache.entries, isEmpty);
    });
  });

  group('searchDuas', () {
    test('asks the service with the trimmed query', () async {
      final result = await repo.searchDuas('  sleep ');

      expect((result as ApiSuccess).data.duas.single.id, 14);
      expect(remote.calls, ['search:sleep']);
    });

    test('asks again even with a kept answer', () async {
      await repo.searchDuas('sleep');

      await repo.searchDuas('sleep');

      expect(remote.calls, ['search:sleep', 'search:sleep']);
    });

    test('falls back to the kept answer offline', () async {
      await repo.searchDuas('sleep');
      remote.error = offlineError();

      final result = await repo.searchDuas('sleep');

      expect((result as ApiSuccess).data.duas.single.id, 14);
    });
  });

  group('getCategoryDuas', () {
    test('reads the duas of the category', () async {
      final result = await repo.getCategoryDuas('morning');

      final category = (result as ApiSuccess).data;
      expect(category.category.id, 'morning');
      expect(category.duas.map((d) => d.id), [1, 2]);
      expect(remote.calls, ['category:morning']);
    });

    test('answers an unknown category with no duas', () async {
      remote.error = statusError(404);

      final result = await repo.getCategoryDuas('nope');

      final category = (result as ApiSuccess).data;
      expect(category.isEmpty, isTrue);
      expect(category.category.id, 'nope');
    });

    test('passes on a server failure', () async {
      remote.error = statusError(500);

      final result = await repo.getCategoryDuas('morning');

      expect((result as ApiFailure).failure, isA<ServerFailure>());
    });
  });

  group('getDua', () {
    test('reads the dua with its category', () async {
      final result = await repo.getDua(1);

      final detail = (result as ApiSuccess<DuaDetail?>).data;
      expect(detail?.dua.id, 1);
      expect(detail?.category.id, 'morning');
      expect(remote.calls, ['dua:1']);
    });

    test('answers an unknown id with none', () async {
      remote.error = statusError(404);

      final result = await repo.getDua(9999);

      expect((result as ApiSuccess<DuaDetail?>).data, isNull);
    });
  });
}
