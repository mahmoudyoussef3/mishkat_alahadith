import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/duas/domain/usecases/search_duas_use_case.dart';

import '../duas_fakes.dart';

void main() {
  late FakeDuasRepo repo;
  late SearchDuasUseCase search;

  setUp(() {
    repo = FakeDuasRepo();
    search = SearchDuasUseCase(repo);
  });

  test('sends a Latin query to the service, trimmed', () async {
    final result = await search('  sleep  ');

    expect((result as ApiSuccess).data.duas.single.id, 14);
    expect(repo.searches, ['sleep']);
  });

  test('matches an Arabic query against the Arabic text, harakat aside', () async {
    final result = await search('اللهم');

    expect((result as ApiSuccess).data.duas.map((d) => d.id), [2, 14]);
    expect(repo.searches, isEmpty);
  });

  test('folds the Arabic text once for every later Arabic query', () async {
    await search('اللهم');

    await search('رضيت');

    expect(repo.allCalls, 1);
  });

  test('answers a one-letter query with nothing, asking no one', () async {
    final result = await search('a');

    expect((result as ApiSuccess).data.isEmpty, isTrue);
    expect(repo.searches, isEmpty);
    expect(repo.allCalls, 0);
  });

  test('cuts an overlong query to the longest the service is sent', () async {
    await search('b' * 200);

    expect(repo.searches.single, hasLength(SearchDuasUseCase.maxQueryLength));
  });

  test('passes on the failure to load the duas for an Arabic query', () async {
    repo.failure = const NetworkFailure();

    final result = await search('اللهم');

    expect((result as ApiFailure).failure, isA<NetworkFailure>());
  });

  test('canSearch needs two characters', () {
    expect(search.canSearch(' a '), isFalse);
    expect(search.canSearch('ab'), isTrue);
  });
}
