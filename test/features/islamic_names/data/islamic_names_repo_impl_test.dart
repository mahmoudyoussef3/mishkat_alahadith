import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/islamic_names/data/datasources/islamic_names_remote_datasource.dart';
import 'package:mishkat_almasabih/features/islamic_names/data/repos/islamic_names_repo_impl.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/entities/islamic_name.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/entities/names_page.dart';

import '../../../core/networking/ummah_api/ummah_api_test_doubles.dart';
import '../names_test_fixtures.dart';

/// Answers each endpoint with [answer], or throws [error]; counts requests.
class FakeNamesRemote implements IslamicNamesRemoteDataSource {
  Map<String, dynamic> answer = const {};
  Object? error;
  int requests = 0;
  final List<Map<String, Object?>> calls = [];

  Future<Map<String, dynamic>> _reply(Map<String, Object?> call) async {
    requests++;
    calls.add(call);
    final error = this.error;
    if (error != null) throw error;
    return answer;
  }

  @override
  Future<Map<String, dynamic>> getNames({
    String? gender,
    String? origin,
    int page = 1,
    int limit = 40,
  }) => _reply({
    'endpoint': 'names',
    'gender': gender,
    'origin': origin,
    'page': page,
    'limit': limit,
  });

  @override
  Future<Map<String, dynamic>> searchNames(String query, {int limit = 25}) =>
      _reply({'endpoint': 'search', 'q': query, 'limit': limit});

  @override
  Future<Map<String, dynamic>> getRandomName({String? gender}) =>
      _reply({'endpoint': 'random', 'gender': gender});

  @override
  Future<Map<String, dynamic>> getName(int id) =>
      _reply({'endpoint': 'id', 'id': id});
}

void main() {
  late FakeNamesRemote remote;
  late IslamicNamesRepoImpl repo;

  setUp(() {
    remote = FakeNamesRemote();
    repo = IslamicNamesRepoImpl(remote, inMemoryFetcher());
  });

  group('getNames', () {
    test('reads a page and sends the filters as the API names them', () async {
      remote.answer = namesPageJson();

      final result = await repo.getNames(
        gender: NameGender.female,
        origin: 'Persian',
        page: 2,
        limit: 40,
      );

      expect((result as ApiSuccess<NamesPage>).data.names, hasLength(2));
      expect(remote.calls.single, {
        'endpoint': 'names',
        'gender': 'female',
        'origin': 'Persian',
        'page': 2,
        'limit': 40,
      });
    });

    test('serves a page it kept without asking again', () async {
      remote.answer = namesPageJson();
      await repo.getNames(page: 1);

      await repo.getNames(page: 1);

      expect(remote.requests, 1);
    });

    test('keeps each filter apart', () async {
      remote.answer = namesPageJson();
      await repo.getNames(gender: NameGender.male);

      await repo.getNames(gender: NameGender.female);

      expect(remote.requests, 2);
    });

    test('fails offline when nothing was kept', () async {
      remote.error = offlineError();

      final result = await repo.getNames();

      expect((result as ApiFailure<NamesPage>).failure, isA<NetworkFailure>());
    });
  });

  group('searchNames', () {
    test('reads the results', () async {
      remote.answer = namesSearchJson();

      final result = await repo.searchNames('light');

      expect(
        (result as ApiSuccess<NamesSearchResult>).data.names.first.name,
        'Nour',
      );
    });

    test('asks again for a search it kept', () async {
      remote.answer = namesSearchJson();
      await repo.searchNames('light');

      await repo.searchNames('light');

      expect(remote.requests, 2);
    });

    test('serves the kept results offline', () async {
      remote.answer = namesSearchJson();
      await repo.searchNames('light');
      remote.error = offlineError();

      final result = await repo.searchNames('light');

      expect(result, isA<ApiSuccess<NamesSearchResult>>());
    });
  });

  group('getRandomName', () {
    test('sends no gender for unisex', () async {
      remote.answer = muhammadJson();

      await repo.getRandomName(gender: NameGender.unisex);

      expect(remote.calls.single['gender'], isNull);
    });

    test('never serves a kept name offline', () async {
      remote.answer = muhammadJson();
      await repo.getRandomName();
      remote.error = offlineError();

      final result = await repo.getRandomName();

      expect(result, isA<ApiFailure<IslamicName>>());
    });
  });

  group('getName', () {
    test('reads the name', () async {
      remote.answer = muhammadJson();

      final result = await repo.getName(1);

      expect((result as ApiSuccess<IslamicName>).data.arabic, 'مُحَمَّد');
      expect(remote.calls.single, {'endpoint': 'id', 'id': 1});
    });

    test('serves a kept name offline', () async {
      final cache = InMemoryUmmahApiCache(now: () => DateTime(2026));
      repo = IslamicNamesRepoImpl(remote, inMemoryFetcher(cache: cache));
      await cache.write('names/id/1', muhammadJson());
      remote.error = offlineError();

      final result = await repo.getName(1);

      expect((result as ApiSuccess<IslamicName>).data.id, 1);
    });

    test('passes a refusal on as a server failure', () async {
      remote.error = statusError(400);

      final result = await repo.getName(1);

      expect(
        (result as ApiFailure<IslamicName>).failure,
        isA<ServerFailure>().having((f) => f.statusCode, 'statusCode', 400),
      );
    });
  });
}
