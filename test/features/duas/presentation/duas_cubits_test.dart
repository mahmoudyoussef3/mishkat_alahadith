import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/features/duas/domain/usecases/get_category_duas_use_case.dart';
import 'package:mishkat_almasabih/features/duas/domain/usecases/get_dua_categories_use_case.dart';
import 'package:mishkat_almasabih/features/duas/domain/usecases/get_dua_use_case.dart';
import 'package:mishkat_almasabih/features/duas/domain/usecases/get_duas_collection_use_case.dart';
import 'package:mishkat_almasabih/features/duas/domain/usecases/get_random_dua_use_case.dart';
import 'package:mishkat_almasabih/features/duas/domain/usecases/search_duas_use_case.dart';
import 'package:mishkat_almasabih/features/duas/presentation/logic/dua_categories/dua_categories_cubit.dart';
import 'package:mishkat_almasabih/features/duas/presentation/logic/dua_detail/dua_detail_cubit.dart';
import 'package:mishkat_almasabih/features/duas/presentation/logic/dua_list/dua_list_cubit.dart';
import 'package:mishkat_almasabih/features/duas/presentation/logic/dua_search/dua_search_cubit.dart';
import 'package:mishkat_almasabih/features/duas/presentation/logic/random_dua/random_dua_cubit.dart';

import '../duas_fakes.dart';

void main() {
  late FakeDuasRepo repo;

  setUp(() => repo = FakeDuasRepo());

  group('DuaCategoriesCubit', () {
    late DuaCategoriesCubit cubit;

    setUp(() => cubit = DuaCategoriesCubit(GetDuaCategoriesUseCase(repo)));
    tearDown(() => cubit.close());

    test('shows the categories with their total', () async {
      await cubit.load();

      final state = cubit.state as DuaCategoriesLoaded;
      expect(state.categories.map((c) => c.id), ['morning', 'sleep']);
      expect(state.totalDuas, 4);
    });

    test('says when there are no categories', () async {
      repo.categories = const [];

      await cubit.load();

      expect(cubit.state, isA<DuaCategoriesEmpty>());
    });

    test('says why the categories could not load', () async {
      repo.failure = const NetworkFailure();

      await cubit.load();

      expect(
        (cubit.state as DuaCategoriesFailure).message,
        FailureMessages.noConnection,
      );
    });
  });

  group('RandomDuaCubit', () {
    late RandomDuaCubit cubit;

    setUp(() => cubit = RandomDuaCubit(GetRandomDuaUseCase(repo)));
    tearDown(() => cubit.close());

    test('shows a dua of the moment', () async {
      await cubit.load();

      expect((cubit.state as RandomDuaLoaded).detail.dua.id, 57);
    });

    test('keeps the dua shown while another loads', () async {
      await cubit.load();
      repo.randomId = 58;
      final states = <RandomDuaState>[];
      final sub = cubit.stream.listen(states.add);

      await cubit.load();
      await pumpEventQueue();
      await sub.cancel();

      expect((states.first as RandomDuaLoading).previous?.dua.id, 57);
      expect((states.last as RandomDuaLoaded).detail.dua.id, 58);
    });

    test('says why no dua could be picked', () async {
      repo.failure = const ServerFailure();

      await cubit.load();

      expect(cubit.state, isA<RandomDuaFailure>());
    });
  });

  group('DuaListCubit', () {
    late DuaListCubit cubit;

    setUp(
      () =>
          cubit = DuaListCubit(
            GetCategoryDuasUseCase(repo),
            GetDuasCollectionUseCase(repo),
          ),
    );
    tearDown(() => cubit.close());

    test('shows the duas of one category as one group', () async {
      await cubit.load('morning');

      final state = cubit.state as DuaListLoaded;
      expect(state.groups.single.category.id, 'morning');
      expect(state.total, 3);
      expect(repo.categoryRequests, ['morning']);
    });

    test('shows every dua grouped by category when none is given', () async {
      await cubit.load(null);

      final state = cubit.state as DuaListLoaded;
      expect(state.groups.map((g) => g.category.id), ['morning', 'sleep']);
      expect(state.total, 4);
      expect(repo.allCalls, 1);
    });

    test('says when the category holds no duas', () async {
      await cubit.load('nope');

      expect(cubit.state, isA<DuaListEmpty>());
    });

    test('tries the same category again', () async {
      repo.failure = const NetworkFailure();
      await cubit.load('sleep');
      repo.failure = null;

      await cubit.retry();

      expect(repo.categoryRequests, ['sleep', 'sleep']);
      expect(cubit.state, isA<DuaListLoaded>());
    });
  });

  group('DuaDetailCubit', () {
    late DuaDetailCubit cubit;

    setUp(
      () =>
          cubit = DuaDetailCubit(
            GetDuaUseCase(repo),
            GetCategoryDuasUseCase(repo),
          ),
    );
    tearDown(() => cubit.close());

    test('shows the dua at its place in its category', () async {
      await cubit.load(2);

      final state = cubit.state as DuaDetailLoaded;
      expect(state.dua.id, 2);
      expect(state.siblings.map((d) => d.id), [1, 2, 3]);
      expect(state.index, 1);
      expect(repo.categoryRequests, ['morning']);
    });

    test('steps to the next and previous dua of the category', () async {
      await cubit.load(2);

      cubit.showNext();
      expect((cubit.state as DuaDetailLoaded).dua.id, 3);

      cubit.showPrevious();
      cubit.showPrevious();
      expect((cubit.state as DuaDetailLoaded).dua.id, 1);
    });

    test('does not step past the ends of the category', () async {
      await cubit.load(3);

      cubit.showNext();

      final state = cubit.state as DuaDetailLoaded;
      expect(state.dua.id, 3);
      expect(state.hasNext, isFalse);
      expect(state.hasPrevious, isTrue);
    });

    test('still shows the dua when its category cannot load', () async {
      repo.categoryFailure = const NetworkFailure();

      await cubit.load(2);

      final state = cubit.state as DuaDetailLoaded;
      expect(state.dua.id, 2);
      expect(state.canStep, isFalse);
    });

    test('says when there is no dua with the id', () async {
      await cubit.load(9999);

      expect(cubit.state, isA<DuaDetailNotFound>());
    });

    test('says why the dua could not load', () async {
      repo.failure = const NetworkFailure();

      await cubit.load(1);

      expect(
        (cubit.state as DuaDetailFailure).message,
        FailureMessages.noConnection,
      );
    });

    test('shows only the latest dua asked for', () async {
      repo.gate = Completer<void>();
      final first = cubit.load(1);
      final second = cubit.load(2);
      repo.gate!.complete();

      await Future.wait([first, second]);

      expect((cubit.state as DuaDetailLoaded).dua.id, 2);
    });
  });

  group('DuaSearchCubit', () {
    late DuaSearchCubit cubit;

    setUp(
      () =>
          cubit = DuaSearchCubit(
            SearchDuasUseCase(repo),
            debounce: Duration.zero,
          ),
    );
    tearDown(() => cubit.close());

    test('typing searches once, for the last query, after the pause', () async {
      cubit
        ..onQueryChanged('sl')
        ..onQueryChanged('sle')
        ..onQueryChanged('sleep');
      await pumpEventQueue();

      expect(repo.searches, ['sleep']);
      expect((cubit.state as DuaSearchSuccess).results.duas.single.id, 14);
    });

    test('searches the Arabic text for an Arabic query', () async {
      await cubit.search('اللهم');

      final state = cubit.state as DuaSearchSuccess;
      expect(state.results.duas.map((d) => d.id), [2, 14]);
    });

    test('says when nothing matches', () async {
      await cubit.search('زلزلة');

      expect((cubit.state as DuaSearchEmpty).query, 'زلزلة');
    });

    test('stays idle for a query too short to search', () async {
      await cubit.search('a');

      expect(cubit.state, isA<DuaSearchIdle>());
    });

    test('explains a refused query in its own words', () async {
      repo.failure = const ServerFailure(FailureMessages.server, 400);

      await cubit.search('sleep');

      expect(
        (cubit.state as DuaSearchFailure).message,
        DuaSearchCubit.invalidQueryMessage,
      );
    });

    test('clear returns to idle', () async {
      await cubit.search('sleep');

      cubit.clear();

      expect(cubit.state, isA<DuaSearchIdle>());
    });
  });
}
