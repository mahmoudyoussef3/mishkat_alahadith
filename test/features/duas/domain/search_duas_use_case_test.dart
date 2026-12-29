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

  test('matches the Arabic text, harakat aside', () async {
    final result = await search('اللهم');

    expect((result as ApiSuccess).data.duas.map((d) => d.id), [2, 14]);
  });

  test('matches a hamza typed as a plain alef', () async {
    final result = await search('  اموت  ');

    final data = (result as ApiSuccess).data;
    expect(data.query, 'اموت');
    expect(data.duas.single.id, 14);
  });

  test('finds nothing for a query not in the Arabic text', () async {
    final result = await search('sleep');

    expect((result as ApiSuccess).data.isEmpty, isTrue);
  });

  test('folds the Arabic text once for every later query', () async {
    await search('اللهم');

    await search('رضيت');

    expect(repo.allCalls, 1);
  });

  test('answers a one-letter query with nothing, asking no one', () async {
    final result = await search('ا');

    expect((result as ApiSuccess).data.isEmpty, isTrue);
    expect(repo.allCalls, 0);
  });

  test('cuts an overlong query to the longest searched', () async {
    final result = await search('ب' * 200);

    expect(
      (result as ApiSuccess).data.query,
      hasLength(SearchDuasUseCase.maxQueryLength),
    );
  });

  test('passes on the failure to load the duas', () async {
    repo.failure = const NetworkFailure();

    final result = await search('اللهم');

    expect((result as ApiFailure).failure, isA<NetworkFailure>());
  });

  test('canSearch needs two characters', () {
    expect(search.canSearch(' ا '), isFalse);
    expect(search.canSearch('اب'), isTrue);
  });
}
