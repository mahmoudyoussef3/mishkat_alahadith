import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/usecases/get_asma_name_use_case.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/usecases/get_asma_ul_husna_use_case.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/usecases/get_daily_asma_names_use_case.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/usecases/get_random_asma_name_use_case.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/usecases/search_asma_names_use_case.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/logic/asma_daily/asma_daily_cubit.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/logic/asma_home/asma_home_cubit.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/logic/asma_name_detail/asma_name_detail_cubit.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/logic/asma_random/asma_random_cubit.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/logic/asma_search/asma_search_cubit.dart';

import '../asma_fakes.dart';

void main() {
  late FakeAsmaRepo repo;

  setUp(() => repo = FakeAsmaRepo());

  group('AsmaHomeCubit', () {
    late AsmaHomeCubit cubit;

    setUp(() => cubit = AsmaHomeCubit(GetAsmaUlHusnaUseCase(repo)));
    tearDown(() => cubit.close());

    test('shows all the names with the hadith', () async {
      await cubit.load();

      final state = cubit.state as AsmaHomeLoaded;
      expect(state.asma.names, hasLength(4));
      expect(state.asma.hadith, isNotEmpty);
    });

    test('says when no names came', () async {
      repo.names = const [];

      await cubit.load();

      expect(cubit.state, isA<AsmaHomeEmpty>());
    });

    test('says why the names could not load', () async {
      repo.failure = const NetworkFailure();

      await cubit.load();

      expect(
        (cubit.state as AsmaHomeFailure).message,
        FailureMessages.noConnection,
      );
    });
  });

  group('AsmaRandomCubit', () {
    late AsmaRandomCubit cubit;

    setUp(() => cubit = AsmaRandomCubit(GetRandomAsmaNameUseCase(repo)));
    tearDown(() => cubit.close());

    test('shows a name of the moment', () async {
      await cubit.load();

      expect((cubit.state as AsmaRandomLoaded).random.name.number, 1);
    });

    test('keeps the name shown while another loads', () async {
      await cubit.load();
      repo.randomNumber = 63;
      final states = <AsmaRandomState>[];
      final sub = cubit.stream.listen(states.add);

      await cubit.load();
      await pumpEventQueue();
      await sub.cancel();

      expect((states.first as AsmaRandomLoading).previous?.name.number, 1);
      expect((states.last as AsmaRandomLoaded).random.name.number, 63);
    });

    test('says why no name could be picked', () async {
      repo.failure = const ServerFailure();

      await cubit.load();

      expect(cubit.state, isA<AsmaRandomFailure>());
    });
  });

  group('AsmaDailyCubit', () {
    late AsmaDailyCubit cubit;

    setUp(
      () =>
          cubit = AsmaDailyCubit(
            // 2 December 2026 is a Wednesday.
            GetDailyAsmaNamesUseCase(repo, now: () => DateTime(2026, 12, 2)),
          ),
    );
    tearDown(() => cubit.close());

    test('shows the names of today', () async {
      await cubit.load();

      final state = cubit.state as AsmaDailyLoaded;
      expect(state.daily.day, 3);
      expect(state.daily.names, hasLength(2));
    });

    test('explains a refused day in its own words', () async {
      repo.failure = const ServerFailure(FailureMessages.server, 400);

      await cubit.load();

      expect(
        (cubit.state as AsmaDailyFailure).message,
        AsmaDailyCubit.invalidDayMessage,
      );
    });
  });

  group('AsmaSearchCubit', () {
    late AsmaSearchCubit cubit;

    setUp(
      () =>
          cubit = AsmaSearchCubit(
            SearchAsmaNamesUseCase(repo),
            debounce: Duration.zero,
          ),
    );
    tearDown(() => cubit.close());

    test('typing searches once, for the last query, after the pause', () async {
      cubit
        ..onQueryChanged('me')
        ..onQueryChanged('mer')
        ..onQueryChanged('mercy');
      await pumpEventQueue();

      expect(repo.searches, ['mercy']);
      expect(cubit.state, isA<AsmaSearchSuccess>());
    });

    test('finds an Arabic name typed without harakat', () async {
      await cubit.search('الملك');

      final state = cubit.state as AsmaSearchSuccess;
      expect(state.results.names.single.number, 3);
    });

    test('says when nothing matches', () async {
      await cubit.search('القهار');

      expect((cubit.state as AsmaSearchEmpty).query, 'القهار');
    });

    test('says why the search failed', () async {
      repo.failure = const NetworkFailure();

      await cubit.search('mercy');

      expect(
        (cubit.state as AsmaSearchFailure).message,
        FailureMessages.noConnection,
      );
    });

    test('clearing the query returns to the names home', () async {
      await cubit.search('mercy');

      cubit.clear();

      expect(cubit.state, isA<AsmaSearchIdle>());
    });
  });

  group('AsmaNameDetailCubit', () {
    late AsmaNameDetailCubit cubit;

    setUp(() => cubit = AsmaNameDetailCubit(GetAsmaNameUseCase(repo)));
    tearDown(() => cubit.close());

    test('shows the name asked for', () async {
      await cubit.load(42);

      expect((cubit.state as AsmaNameDetailLoaded).detail.name.number, 42);
    });

    test('steps to the next and previous name', () async {
      await cubit.load(42);

      await cubit.showNext();
      expect(repo.nameRequests.last, 43);

      await cubit.showPrevious();
      expect((cubit.state as AsmaNameDetailLoaded).detail.name.number, 42);
    });

    test('does not step before the first name', () async {
      await cubit.load(1);

      await cubit.showPrevious();

      expect(repo.nameRequests, [1]);
    });

    test('does not step past the last name', () async {
      await cubit.load(99);

      await cubit.showNext();

      expect(repo.nameRequests, [99]);
    });

    test('keeps the name shown while the next loads', () async {
      await cubit.load(5);
      final states = <AsmaNameDetailState>[];
      final sub = cubit.stream.listen(states.add);

      await cubit.showNext();
      await pumpEventQueue();
      await sub.cancel();

      final loading = states.first as AsmaNameDetailLoading;
      expect(loading.number, 6);
      expect(loading.previous?.name.number, 5);
    });

    test('explains a refused number in its own words', () async {
      repo.failure = const ServerFailure(FailureMessages.server, 400);

      await cubit.load(7);

      expect(
        (cubit.state as AsmaNameDetailFailure).message,
        AsmaNameDetailCubit.invalidNumberMessage,
      );
    });

    test('tries the same name again', () async {
      repo.failure = const NetworkFailure();
      await cubit.load(7);
      repo.failure = null;

      await cubit.retry();

      expect(repo.nameRequests, [7, 7]);
      expect(cubit.state, isA<AsmaNameDetailLoaded>());
    });

    test('shows only the latest name asked for', () async {
      repo.gate = Completer<void>();
      final first = cubit.load(10);
      final second = cubit.load(11);
      repo.gate!.complete();

      await Future.wait([first, second]);

      expect((cubit.state as AsmaNameDetailLoaded).detail.name.number, 11);
    });
  });
}
