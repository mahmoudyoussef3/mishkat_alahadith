import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/entities/names_page.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/usecases/search_islamic_names_use_case.dart';
import 'package:mishkat_almasabih/features/islamic_names/presentation/logic/names_search/names_search_cubit.dart';

import '../names_test_fixtures.dart';

void main() {
  late FakeIslamicNamesRepo repo;
  late NamesSearchCubit cubit;

  setUp(() {
    repo =
        FakeIslamicNamesRepo()
          ..onSearch =
              (query) async => ApiResult.success(
                NamesSearchResult(totalMatches: 1, names: [testName(1)]),
              );
    cubit = NamesSearchCubit(
      SearchIslamicNamesUseCase(repo),
      debounce: Duration.zero,
    );
  });

  tearDown(() => cubit.close());

  test('shows what the search found', () async {
    await cubit.search('light');

    final state = cubit.state as NamesSearchSuccess;
    expect(state.query, 'light');
    expect(state.result.names.single.id, 1);
  });

  test('says when nothing matched', () async {
    repo.onSearch =
        (_) async => const ApiResult.success(NamesSearchResult.empty);

    await cubit.search('zzz');

    expect(cubit.state, isA<NamesSearchEmpty>());
  });

  test('does not search a single letter', () async {
    await cubit.search('a');

    expect(cubit.state, isA<NamesSearchTooShort>());
    expect(repo.searchCalls, isEmpty);
  });

  test('shows why the search failed', () async {
    repo.onSearch = (_) async => const ApiResult.failure(NetworkFailure());

    await cubit.search('light');

    expect(
      (cubit.state as NamesSearchFailure).message,
      FailureMessages.noConnection,
    );
  });

  test('drops the results of an older query', () async {
    final held = Held<ApiResult<NamesSearchResult>>();
    repo.onSearch = (_) => held.future;
    final older = cubit.search('ligh');
    repo.onSearch =
        (_) async => ApiResult.success(
          NamesSearchResult(totalMatches: 1, names: [testName(2)]),
        );

    await cubit.search('light');
    held.complete(
      ApiResult.success(
        NamesSearchResult(totalMatches: 1, names: [testName(1)]),
      ),
    );
    await older;

    expect((cubit.state as NamesSearchSuccess).result.names.single.id, 2);
  });

  test('searches once typing pauses', () async {
    cubit.onQueryChanged('light');

    await cubit.stream.firstWhere((state) => state is NamesSearchSuccess);

    expect(repo.searchCalls.single.query, 'light');
  });

  test('goes back to idle when the query is cleared', () async {
    await cubit.search('light');

    cubit.onQueryChanged('');

    expect(cubit.state, isA<NamesSearchIdle>());
  });
}
