import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/entities/islamic_name.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/entities/names_page.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/usecases/get_islamic_names_use_case.dart';
import 'package:mishkat_almasabih/features/islamic_names/presentation/logic/names_list/names_list_cubit.dart';

import '../names_test_fixtures.dart';

void main() {
  late FakeIslamicNamesRepo repo;
  late NamesListCubit cubit;

  setUp(() {
    repo = FakeIslamicNamesRepo();
    cubit = NamesListCubit(GetIslamicNamesUseCase(repo));
  });

  tearDown(() => cubit.close());

  void answerPages(Map<int, List<IslamicName>> pages, {int? totalPages}) {
    repo.onGetNames =
        ({gender, origin, page = 1}) async => ApiResult.success(
          testPage(
            pages[page] ?? const [],
            page: page,
            totalPages: totalPages ?? pages.length,
            total: pages.values.fold<int>(0, (sum, p) => sum + p.length),
          ),
        );
  }

  test('shows the first page', () async {
    answerPages({
      1: [testName(1), testName(2)],
    });

    await cubit.load();

    final state = cubit.state as NamesListLoaded;
    expect(state.names.map((name) => name.id), [1, 2]);
    expect(state.hasMore, isFalse);
  });

  test('says when the filter holds no names', () async {
    answerPages({1: const []});

    await cubit.load();

    expect(cubit.state, isA<NamesListEmpty>());
  });

  test('shows why the first page failed', () async {
    repo.onGetNames =
        ({gender, origin, page = 1}) async =>
            const ApiResult.failure(NetworkFailure());

    await cubit.load();

    expect(
      (cubit.state as NamesListFailure).message,
      FailureMessages.noConnection,
    );
  });

  test('reloads from the first page under a new gender', () async {
    answerPages({
      1: [testName(1)],
    });
    await cubit.load();

    await cubit.setGender(NameGender.female);

    expect(repo.namesCalls.last.gender, NameGender.female);
    expect(repo.namesCalls.last.page, 1);
    expect(cubit.state.filter.gender, NameGender.female);
  });

  test('keeps the gender when the origin changes', () async {
    answerPages({
      1: [testName(1)],
    });
    await cubit.setGender(NameGender.male);

    await cubit.setOrigin('Hebrew');

    expect(repo.namesCalls.last, (
      gender: NameGender.male,
      origin: 'Hebrew',
      page: 1,
      limit: 40,
    ));
  });

  test('appends the next page', () async {
    answerPages({
      1: [testName(1), testName(2)],
      2: [testName(3)],
    });
    await cubit.load();

    await cubit.loadMore();

    final state = cubit.state as NamesListLoaded;
    expect(state.names.map((name) => name.id), [1, 2, 3]);
    expect(state.page, 2);
    expect(state.hasMore, isFalse);
  });

  test('does not ask for a page past the last', () async {
    answerPages({
      1: [testName(1)],
    });
    await cubit.load();

    await cubit.loadMore();

    expect(repo.namesCalls, hasLength(1));
  });

  test('keeps the names shown when the next page fails', () async {
    answerPages({
      1: [testName(1)],
    }, totalPages: 2);
    await cubit.load();
    repo.onGetNames =
        ({gender, origin, page = 1}) async =>
            const ApiResult.failure(NetworkFailure());

    await cubit.loadMore();

    final state = cubit.state as NamesListLoaded;
    expect(state.names.map((name) => name.id), [1]);
    expect(state.loadMoreError, FailureMessages.noConnection);
    expect(state.loadingMore, isFalse);
  });

  test('drops a next page asked for under the previous filter', () async {
    answerPages({
      1: [testName(1)],
    }, totalPages: 2);
    await cubit.load();
    final held = Held<ApiResult<NamesPage>>();
    repo.onGetNames = ({gender, origin, page = 1}) => held.future;
    final pending = cubit.loadMore();
    answerPages({
      1: [testName(9)],
    });

    await cubit.setGender(NameGender.female);
    held.complete(ApiResult.success(testPage([testName(2)], page: 2)));
    await pending;

    expect((cubit.state as NamesListLoaded).names.map((name) => name.id), [9]);
  });

  test('offers an origin first seen in a page', () async {
    answerPages({
      1: [testName(1, origin: 'Turkish/Arabic')],
    });

    await cubit.load();

    expect(cubit.state.origins, contains('Turkish'));
  });
}
