import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/entities/hadith_page.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/usecases/get_hadith_collection_page_use_case.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/presentation/logic/hadith_collection/hadith_collection_cubit.dart';

import '../hadith_explorer_fakes.dart';

void main() {
  late FakeHadithRepo repo;
  late HadithCollectionCubit cubit;

  setUp(() {
    repo = FakeHadithRepo();
    cubit = HadithCollectionCubit(GetHadithCollectionPageUseCase(repo));
  });

  tearDown(() => cubit.close());

  HadithCollectionLoaded loaded() => cubit.state as HadithCollectionLoaded;

  test('reads the first page, 30 hadiths to a page', () async {
    await cubit.load('nawawi');

    expect(repo.calls, ['page:nawawi:1:30']);
    expect(loaded().hadiths.map((h) => h.number), ['1', '2']);
    expect(loaded().total, 6);
  });

  test('adds the next page after the first', () async {
    await cubit.load('nawawi');

    await cubit.loadMore();

    expect(loaded().page, 2);
    expect(loaded().hadiths.map((h) => h.number), ['1', '2', '3', '4']);
  });

  test('reads no page past the last', () async {
    await cubit.load('nawawi');
    await cubit.loadMore();
    await cubit.loadMore();

    await cubit.loadMore();

    expect(repo.calls, hasLength(3));
    expect(loaded().hasMore, isFalse);
  });

  test('reads the next page once while it loads', () async {
    await cubit.load('nawawi');
    repo.gate = Completer<void>();

    final first = cubit.loadMore();
    final second = cubit.loadMore();
    repo.gate!.complete();
    await Future.wait([first, second]);

    expect(repo.calls, ['page:nawawi:1:30', 'page:nawawi:2:30']);
  });

  test('keeps the hadiths shown when the next page fails', () async {
    await cubit.load('nawawi');
    repo.page = (_) => const ApiResult.failure(NetworkFailure());

    await cubit.loadMore();

    expect(loaded().hadiths, hasLength(2));
    expect(loaded().loadMoreError, FailureMessages.noConnection);
    expect(loaded().isLoadingMore, isFalse);
  });

  test('reads the failed page again on retry', () async {
    await cubit.load('nawawi');
    repo.page = (_) => const ApiResult.failure(NetworkFailure());
    await cubit.loadMore();
    repo.page = (page) => ApiResult.success(pageOf(page));

    await cubit.retryLoadMore();

    expect(loaded().page, 2);
    expect(loaded().loadMoreError, isNull);
  });

  test('does not ask again on scroll after a failed page', () async {
    await cubit.load('nawawi');
    repo.page = (_) => const ApiResult.failure(NetworkFailure());
    await cubit.loadMore();

    await cubit.loadMore();

    expect(repo.calls, ['page:nawawi:1:30', 'page:nawawi:2:30']);
  });

  test('drops a next page asked for while a refresh runs', () async {
    await cubit.load('nawawi');
    await cubit.loadMore();
    repo.gate = Completer<void>();

    final refresh = cubit.refresh();
    final more = cubit.loadMore();
    repo.gate!.complete();
    await Future.wait([refresh, more]);

    expect(loaded().page, 1);
    expect(loaded().hadiths.map((h) => h.number), ['1', '2']);
  });

  test('does not repeat a hadith two pages share', () async {
    await cubit.load('nawawi');
    repo.page =
        (page) => ApiResult.success(
          HadithPage(
            collection: 'nawawi',
            collectionName: 'Nawawi',
            page: page,
            limit: 2,
            total: 6,
            totalPages: 3,
            hadiths: [hadith('nawawi', '2'), hadith('nawawi', '3')],
          ),
        );

    await cubit.loadMore();

    expect(loaded().hadiths.map((h) => h.number), ['1', '2', '3']);
  });

  test('stops at an empty page', () async {
    await cubit.load('nawawi');
    repo.page =
        (page) => ApiResult.success(
          HadithPage(
            collection: 'nawawi',
            collectionName: 'Nawawi',
            page: page,
            limit: 2,
            total: 6,
            totalPages: 3,
            hadiths: const [],
          ),
        );

    await cubit.loadMore();

    expect(loaded().hasMore, isFalse);
  });

  test('shows an empty collection as empty', () async {
    repo.page = (page) => ApiResult.success(pageOf(page, size: 0));

    await cubit.load('nawawi');

    expect(cubit.state, isA<HadithCollectionEmpty>());
  });

  test('shows a failed first page in Arabic', () async {
    repo.page = (_) => const ApiResult.failure(ServerFailure());

    await cubit.load('nawawi');

    final state = cubit.state as HadithCollectionFailure;
    expect(state.message, FailureMessages.server);
  });

  test('drops a next page read before a refresh', () async {
    await cubit.load('nawawi');
    repo.gate = Completer<void>();

    final more = cubit.loadMore();
    final refresh = cubit.refresh();
    repo.gate!.complete();
    await Future.wait([more, refresh]);

    expect(loaded().page, 1);
    expect(loaded().hadiths, hasLength(2));
  });
}
