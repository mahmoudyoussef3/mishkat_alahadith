import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_fetcher.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/data/repos/asma_ul_husna_repo_impl.dart';

import '../../../core/networking/ummah_api/ummah_api_test_doubles.dart';
import '../asma_fakes.dart';

void main() {
  late FakeAsmaRemoteDataSource remote;
  late InMemoryUmmahApiCache cache;
  late AsmaUlHusnaRepoImpl repo;

  setUp(() {
    remote = FakeAsmaRemoteDataSource();
    cache = InMemoryUmmahApiCache();
    repo = AsmaUlHusnaRepoImpl(remote, UmmahApiFetcher(cache));
  });

  group('getAllNames', () {
    test('reads the names with the hadith', () async {
      final result = await repo.getAllNames();

      final asma = (result as ApiSuccess).data;
      expect(asma.names.map((n) => n.number), [1, 2]);
      expect(asma.hadith, contains('ninety-nine'));
    });

    test('is kept and read from the device the next time', () async {
      await repo.getAllNames();

      await repo.getAllNames();

      expect(remote.calls, ['all']);
    });

    test('serves the kept copy offline, however old', () async {
      await repo.getAllNames();
      cache.entries.updateAll(
        (_, entry) => (data: entry.data, savedAt: DateTime(2000)),
      );
      remote.error = offlineError();

      final result = await repo.getAllNames();

      expect((result as ApiSuccess).data.names, hasLength(2));
    });

    test('fails offline with nothing kept', () async {
      remote.error = offlineError();

      final result = await repo.getAllNames();

      expect((result as ApiFailure).failure, isA<NetworkFailure>());
    });
  });

  group('getName', () {
    test('reads the name and its place', () async {
      final result = await repo.getName(1);

      final detail = (result as ApiSuccess).data;
      expect(detail.name.transliteration, 'Ar-Rahman');
      expect(detail.total, 99);
      expect(remote.calls, ['name:1']);
    });

    test('keeps each name under its own number', () async {
      await repo.getName(1);
      await repo.getName(2);

      await repo.getName(1);

      expect(remote.calls, ['name:1', 'name:2']);
    });

    test('passes on a refused number', () async {
      remote.error = statusError(400);

      final result = await repo.getName(1);

      expect(
        (result as ApiFailure).failure,
        isA<ServerFailure>().having((f) => f.statusCode, 'statusCode', 400),
      );
    });
  });

  group('getRandomName', () {
    test('reads the name and its dhikr suggestion', () async {
      final result = await repo.getRandomName();

      final random = (result as ApiSuccess).data;
      expect(random.name.number, 2);
      expect(random.dhikrSuggestion, startsWith('Recite'));
    });

    test('is never kept', () async {
      await repo.getRandomName();
      await repo.getRandomName();

      expect(remote.calls, ['random', 'random']);
      expect(cache.entries, isEmpty);
    });
  });

  group('searchNames', () {
    test('asks the service with the trimmed query', () async {
      final result = await repo.searchNames(' mercy ');

      expect((result as ApiSuccess).data.names, hasLength(2));
      expect(remote.calls, ['search:mercy']);
    });

    test('asks again even with a kept answer', () async {
      await repo.searchNames('mercy');

      await repo.searchNames('mercy');

      expect(remote.calls, ['search:mercy', 'search:mercy']);
    });

    test('falls back to the kept answer offline', () async {
      await repo.searchNames('mercy');
      remote.error = offlineError();

      final result = await repo.searchNames('mercy');

      expect((result as ApiSuccess).data.names, hasLength(2));
    });
  });

  group('getDailyNames', () {
    test('reads the names of the day', () async {
      final result = await repo.getDailyNames(1);

      final daily = (result as ApiSuccess).data;
      expect(daily.day, 1);
      expect(daily.names, hasLength(2));
      expect(remote.calls, ['daily:1']);
    });

    test('is kept per day', () async {
      await repo.getDailyNames(1);

      await repo.getDailyNames(1);

      expect(remote.calls, ['daily:1']);
    });
  });
}
